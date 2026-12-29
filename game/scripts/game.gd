class_name Game
extends Node2D
## Une manche : lancer, impacts, combo, relais des personnages. Ne connaît aucun personnage.

signal finished(score: int, discovered: Array[String])

const DESIGN_SIZE := Vector2(1080, 1920)
const HAND := Vector2(540, 1475)
## Au-dessus de cette ligne, l'objet part tout seul : le doigt ne peut pas le poser sur la cible.
const THROW_LINE_Y := 1330.0
const FEET_Y := 1180.0
const MAX_SOLOS := 3
## Rotation de la roue du décor (radians par seconde).
const WHEEL_SPEED := 0.12
const CHARACTER := preload("res://scenes/character.tscn")
const PUFF := preload("res://scenes/puff.tscn")

@export var tuning: Tuning
@export_dir var characters_dir := "res://data/characters"
@export_dir var projectiles_dir := "res://data/projectiles"
@export var hitmarker: Texture2D
@export var bomb_texture: Texture2D
@export var throw_sound: AudioStream
@export var combo_sound: AudioStream
@export var explosion_sound: AudioStream

var playing := false
var effects_enabled := true
var score := 0
var combo := 0
var elapsed := 0.0
var characters: Array[Resource] = []
var projectiles: Array[Resource] = []
var selected: ProjectileData
var reactions: Reactions
var discovered: Array[String] = []

var _segments: Array[Array] = []
var _segment := -1
var _swipe: Swipe
var _ready_at := 0.0
var _bomb: Sprite2D
var _shake: Tween

@onready var world: Node2D = $World
@onready var stage: Node2D = $World/Stage
@onready var wheel: Sprite2D = $World/Stage/Wheel
@onready var cast: Node2D = $World/Stage/Cast
@onready var flying: Node2D = $World/Stage/Flying
@onready var effects: Node2D = $World/Stage/Effects
@onready var held: Sprite2D = $World/Stage/Held
@onready var bubble: Bubble = $World/Bubble
@onready var hud: CanvasLayer = $Hud
@onready var score_label: Label = %Score
@onready var time_label: Label = %Time
@onready var combo_label: Label = %Combo
@onready var combo_bar: ProgressBar = %ComboBar
@onready var object_buttons: HBoxContainer = %Objects
@onready var impact_player: AudioStreamPlayer = $ImpactPlayer
@onready var fx_player: AudioStreamPlayer = $FxPlayer


func _ready() -> void:
	characters = DataFolder.load_all(characters_dir)
	projectiles = DataFolder.load_all(projectiles_dir)
	_build_object_buttons()
	get_viewport().size_changed.connect(_center_world)
	_center_world()
	hud.hide()
	held.hide()


func _exit_tree() -> void:
	Engine.time_scale = 1.0


func start() -> void:
	reactions = Reactions.new(tuning.line_delay)
	score = 0
	combo = 0
	elapsed = 0.0
	discovered.clear()
	_swipe = null
	_ready_at = 0.0
	held.position = HAND
	for child in cast.get_children() + flying.get_children() + effects.get_children():
		child.queue_free()
	_bomb = null
	_segments = _plan_round()
	_segment = -1
	playing = true
	hud.show()
	held.show()
	bubble.hide()
	_refresh_hud()


## Identifiants présents et touchables.
func on_screen() -> Array[StringName]:
	var ids: Array[StringName] = []
	for character: Character in cast.get_children():
		if not character.leaving:
			ids.append(character.data.id)
	return ids


func discoverable() -> Array[String]:
	var character_ids: Array[StringName] = []
	var object_ids: Array[StringName] = []
	character_ids.assign(characters.map(func(c: CharacterData) -> StringName: return c.id))
	object_ids.assign(projectiles.map(func(p: ProjectileData) -> StringName: return p.id))
	return reactions.discoverable(character_ids, object_ids)


func bring_on(group: Array) -> void:
	for character: Character in cast.get_children():
		character.leave()
	var width := DESIGN_SIZE.x / maxi(group.size(), 1)
	for i in group.size():
		var middle := width * (i + 0.5)
		var reach := maxf(width / 2.0 - 230.0, 20.0)
		var character: Character = CHARACTER.instantiate()
		character.setup(group[i], tuning, Vector2(middle - reach, middle + reach), i < group.size() / 2.0)
		character.position.y = FEET_Y
		character.vanished.connect(func(at: Vector2) -> void: _puff(at + Vector2(0, -380), Color.WHITE, 26, 1.3))
		cast.add_child(character)


func select(object: ProjectileData) -> void:
	selected = object
	held.texture = object.texture


## Trois passages en solo au plus, et un duo au milieu dès qu'il est possible.
func _plan_round() -> Array[Array]:
	var by_id: Dictionary[StringName, CharacterData] = {}
	for character: CharacterData in characters:
		by_id[character.id] = character
	var plan: Array[Array] = []
	var solos := characters.duplicate()
	solos.shuffle()
	for character: CharacterData in solos.slice(0, MAX_SOLOS):
		plan.append([character])
	var duos := reactions.duos(by_id.keys() as Array[StringName])
	if not duos.is_empty():
		var group: Array = duos.pick_random().map(func(id: StringName) -> CharacterData: return by_id[id])
		plan.insert(ceili(plan.size() / 2.0), group)
	return plan


func _process(delta: float) -> void:
	wheel.rotation += WHEEL_SPEED * delta
	if not playing:
		return
	elapsed += delta
	var step := mini(int(elapsed / tuning.round_time * _segments.size()), _segments.size() - 1)
	if step != _segment:
		_segment = step
		bring_on(_segments[step])
	if _swipe == null:
		held.position = held.position.lerp(HAND, 1.0 - exp(-18.0 * delta))
	held.visible = elapsed >= _ready_at
	for character: Character in cast.get_children():
		character.watch(held.position.x)
	time_label.text = str(ceili(maxf(tuning.round_time - elapsed, 0.0)))
	if elapsed >= tuning.round_time:
		_finish()


func _finish() -> void:
	playing = false
	hud.hide()
	bubble.hide()
	held.hide()
	finished.emit(score, discovered)


# --- Lancer ---

func _unhandled_input(event: InputEvent) -> void:
	if not playing:
		return
	if event is InputEventScreenTouch and event.index == 0:
		if event.pressed:
			if held.visible:
				_swipe = Swipe.new()
				_drag_to(event.position)
		elif _swipe != null:
			_release()
	elif event is InputEventScreenDrag and event.index == 0 and _swipe != null:
		_drag_to(event.position)
		if held.position.y < THROW_LINE_Y:
			_release()


func _drag_to(screen_point: Vector2) -> void:
	var point := world.get_global_transform_with_canvas().affine_inverse() * screen_point
	_swipe.add(point, _clock())
	held.position = point


func _release() -> void:
	var velocity := _swipe.velocity(_clock(), tuning.swipe_window)
	_swipe = null
	if velocity.y >= 0.0 or velocity.length() < tuning.swipe_min_speed:
		return
	throw(held.position, velocity)


func throw(from: Vector2, velocity: Vector2) -> void:
	var strength := Swipe.power(velocity.length(), selected.mass, tuning)
	var start_point := Vector2(clampf(from.x, 40.0, 1040.0), from.y)
	var projectile := Projectile.new()
	projectile.launch(selected, start_point, Swipe.landing_point(start_point, velocity, strength, tuning),
		lerpf(tuning.flight_time_slow, tuning.flight_time_fast, strength), tuning.arc_height)
	projectile.landed.connect(_on_landed)
	flying.add_child(projectile)
	_play(fx_player, throw_sound)
	held.position = HAND + Vector2(0, 160)
	_ready_at = elapsed + tuning.reload_time


func _clock() -> float:
	return Time.get_ticks_usec() / 1_000_000.0


# --- Impact ---

func _on_landed(projectile: Projectile) -> void:
	projectile.queue_free()
	if not playing:
		return
	var point := projectile.position
	for character: Character in cast.get_children():
		var zone := character.zone_at(point)
		if zone != &"":
			_hit(character, zone, projectile.data, point)
			return
	_miss(projectile.data, point)


func _miss(object: ProjectileData, point: Vector2) -> void:
	if _bomb == null:
		combo = 0
	_refresh_hud()
	_puff(point, object.color, 6, 0.6)
	_popup("Raté", point, 52)


func _hit(character: Character, zone: StringName, object: ProjectileData, point: Vector2) -> void:
	var points := tuning.head_points if zone == &"head" else tuning.body_points
	combo = mini(combo + 1, tuning.combo_max)
	score += points * combo
	character.take_hit(object, point)
	_play(impact_player, reactions.pick_sound(object.sounds))
	_puff(point, object.color, 14, 1.0)
	_show_hitmarker(point)
	# Sous le point d'impact : les points ne doivent pas cacher la grimace.
	_popup(("TÊTE ! +%d" if zone == &"head" else "+%d") % (points * combo), point + Vector2(0, 190), 72 if zone == &"head" else 60)
	_refresh_hud()
	if _bomb == null:  # la foule a la parole pendant que la bombe tombe
		if combo >= tuning.combo_max:
			_drop_bomb()
		else:
			_speak(reactions.pick_line(character.data.id, object.id, on_screen(), elapsed), character.data.display_name, character.position.x)
	_impact_feedback()


func _speak(line: Dictionary, speaker: String, x: float) -> void:
	if line.is_empty():
		return
	bubble.show_line(line, speaker, x, tuning.bubble_time)
	if line.id not in discovered:
		discovered.append(line.id)


func _impact_feedback() -> void:
	if not effects_enabled:
		return
	shake(tuning.shake_strength, tuning.shake_time)
	if tuning.hit_stop > 0.0:
		Engine.time_scale = 0.02
		await get_tree().create_timer(tuning.hit_stop, true, false, true).timeout
		Engine.time_scale = 1.0


func shake(strength: float, seconds: float) -> void:
	if _shake:
		_shake.kill()
	_shake = create_tween()
	_shake.tween_method(func(left: float) -> void:
		stage.position = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * strength * left, 1.0, 0.0, seconds)
	_shake.tween_callback(func() -> void: stage.position = Vector2.ZERO)


# --- Bombe de farine ---

func _drop_bomb() -> void:
	_play(fx_player, combo_sound)
	_bomb = Sprite2D.new()
	_bomb.texture = bomb_texture
	_bomb.position = Vector2(540, -500)
	effects.add_child(_bomb)
	# La bombe attend que la réplique précédente soit finie : le délai entre répliques vaut aussi pour la foule.
	var tween := _bomb.create_tween()
	tween.tween_interval(maxf(reactions.wait_left(elapsed) - 0.6, 0.0) + 0.1)
	tween.tween_property(_bomb, ^"position:y", 760.0, 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(_bomb, ^"rotation", TAU, 0.6)
	tween.tween_callback(_explode)


func _explode() -> void:
	_bomb.queue_free()
	_bomb = null
	if not playing:
		return
	combo = 0
	score += tuning.bomb_points
	for character: Character in cast.get_children():
		character.whiten()
	for x: float in [160.0, 540.0, 920.0]:
		_puff(Vector2(x, 760), Color.WHITE, 34, 2.2)
	_play(fx_player, explosion_sound)
	_popup("+%d" % tuning.bomb_points, Vector2(540, 640), 96)
	_refresh_hud()
	_speak(reactions.pick_combo_line(elapsed), "", 540.0)
	if effects_enabled:
		shake(tuning.shake_strength * 2.0, tuning.shake_time * 2.0)


# --- Affichage ---

func _puff(point: Vector2, color: Color, amount: int, size: float) -> void:
	var puff: CPUParticles2D = PUFF.instantiate()
	puff.position = point
	puff.modulate = color
	puff.amount = amount
	puff.scale_amount_min *= size
	puff.scale_amount_max *= size
	puff.finished.connect(puff.queue_free)
	effects.add_child(puff)
	puff.emitting = true


func _show_hitmarker(point: Vector2) -> void:
	var marker := Sprite2D.new()
	marker.texture = hitmarker
	marker.position = point
	marker.scale = Vector2.ONE * 1.5
	effects.add_child(marker)
	var tween := marker.create_tween()
	tween.tween_property(marker, ^"scale", Vector2.ONE * 0.8, 0.09)
	tween.tween_interval(0.1)
	tween.tween_property(marker, ^"modulate:a", 0.0, 0.1)
	tween.tween_callback(marker.queue_free)


func _popup(text: String, point: Vector2, font_size: int) -> void:
	var label := Label.new()
	label.text = text
	label.theme_type_variation = &"Outlined"
	label.add_theme_font_size_override(&"font_size", font_size)
	effects.add_child(label)
	label.position = (point - label.get_minimum_size() / 2.0).clamp(Vector2(30, 480), Vector2(1050 - label.get_minimum_size().x, 1300))
	var tween := label.create_tween()
	tween.tween_property(label, ^"position:y", -90.0, 0.7).as_relative().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.parallel().tween_property(label, ^"modulate:a", 0.0, 0.3).set_delay(0.45)
	tween.tween_callback(label.queue_free)


func _refresh_hud() -> void:
	score_label.text = str(score)
	combo_label.text = "Combo x%d" % maxi(combo, 1)
	combo_bar.max_value = tuning.combo_max
	combo_bar.value = combo


func _play(player: AudioStreamPlayer, sound: AudioStream) -> void:
	if sound != null:
		player.stream = sound
		player.play()


func _build_object_buttons() -> void:
	var group := ButtonGroup.new()
	for object: ProjectileData in projectiles:
		var button := Button.new()
		button.toggle_mode = true
		button.button_group = group
		button.text = object.display_name
		button.icon = object.texture
		button.theme_type_variation = &"ObjectButton"
		button.custom_minimum_size.y = 210
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		button.focus_mode = Control.FOCUS_NONE
		button.pressed.connect(select.bind(object))
		object_buttons.add_child(button)
	if not projectiles.is_empty():
		(object_buttons.get_child(0) as Button).button_pressed = true
		select(projectiles[0])


func _center_world() -> void:
	world.position = (get_viewport_rect().size - DESIGN_SIZE) / 2.0
