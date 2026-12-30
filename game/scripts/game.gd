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
@export var special_sound: AudioStream
@export var clock_sound: AudioStream
@export var applause_sound: AudioStream
@export var tick_sound: AudioStream
@export var smoke_texture: Texture2D
@export var pigeon_texture: Texture2D
@export var wing_texture: Texture2D
@export var dropping_texture: Texture2D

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
var stats := RoundStats.new()
## Meilleur coup à la tête de la manche, en noir et blanc. Null s'il n'y en a pas.
var photo: Image
var bonus_time := 0.0
var rush := false

var _segments: Array[Array] = []
var _segment := -1
var _swipe: Swipe
var _ready_at := 0.0
var _bomb: Sprite2D
var _shake: Tween
var _pigeon: Pigeon
var _pigeon_times: Array[float] = []
var _photo_combo := 0
var _last_goal: Dictionary = {}
var _last_second := 0

@onready var world: Node2D = $World
@onready var stage: Node2D = $World/Stage
@onready var wheel: Sprite2D = $World/Stage/Wheel
@onready var props: Node2D = $World/Stage/Props
@onready var cast: Node2D = $World/Stage/Cast
@onready var crowd: Crowd = $World/Stage/Crowd
@onready var flying: Node2D = $World/Stage/Flying
@onready var effects: Node2D = $World/Stage/Effects
@onready var held: Sprite2D = $World/Stage/Held
@onready var bubble: Bubble = $World/Bubble
@onready var hud: CanvasLayer = $Hud
@onready var score_label: Label = %Score
@onready var time_label: Label = %Time
@onready var goal_label: Label = %Goal
@onready var combo_label: Label = %Combo
@onready var combo_bar: ProgressBar = %ComboBar
@onready var object_buttons: HBoxContainer = %Objects
@onready var impact_player: AudioStreamPlayer = $ImpactPlayer
@onready var fx_player: AudioStreamPlayer = $FxPlayer
@onready var event_player: AudioStreamPlayer = $EventPlayer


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
	stats = RoundStats.new()
	stats.goal = _pick_goal()
	photo = null
	_photo_combo = 0
	bonus_time = 0.0
	rush = false
	_last_second = 0
	_pigeon = null
	_pigeon_times = [randf_range(8.0, 14.0), randf_range(24.0, 32.0)]
	time_label.modulate = Color.WHITE
	for child in props.get_children() + cast.get_children() + flying.get_children() + effects.get_children():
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
		character.special_started.connect(_on_special)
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


func _pick_goal() -> Dictionary:
	var can_wash := projectiles.any(func(p: ProjectileData) -> bool: return p.effect == ProjectileData.Effect.WASH)
	var choices := RoundStats.GOALS.filter(func(goal: Dictionary) -> bool:
		return goal != _last_goal and (can_wash or goal.stat != &"cleaned") and (goal.stat != &"variety" or projectiles.size() >= goal.target))
	_last_goal = choices.pick_random()
	return _last_goal


func time_left() -> float:
	return maxf(tuning.round_time + bonus_time - elapsed, 0.0)


func _process(delta: float) -> void:
	wheel.rotation += WHEEL_SPEED * delta
	if not playing:
		return
	elapsed += delta
	var step := mini(int(elapsed / (tuning.round_time + bonus_time) * _segments.size()), _segments.size() - 1)
	if step > _segment:  # du temps gagné ne fait pas revenir le personnage précédent
		_segment = step
		bring_on(_segments[step])
	if _swipe == null:
		held.position = held.position.lerp(HAND, 1.0 - exp(-18.0 * delta))
	held.visible = elapsed >= _ready_at
	for character: Character in cast.get_children():
		character.watch(held.position.x)
	_update_clock()
	_update_pigeon()
	if time_left() <= 0.0:
		_finish()


func _update_clock() -> void:
	var second := ceili(time_left())
	time_label.text = str(second)
	if not rush and time_left() <= tuning.rush_time:
		rush = true
		_popup("POINTS X%d !" % tuning.rush_factor, Vector2(540, 620), 110, 1.0)
		_play(event_player, clock_sound)
		crowd.cheer(1.0)
	if second != _last_second:
		_last_second = second
		if rush:
			time_label.modulate = Color(1.0, 0.45, 0.4) if second % 2 == 0 else Color.WHITE
			if second <= 5 and second > 0:
				_play(event_player, tick_sound)


# --- Pigeon ---

func _update_pigeon() -> void:
	if not is_instance_valid(_pigeon):
		_pigeon = null
		if not _pigeon_times.is_empty() and elapsed >= _pigeon_times[0]:
			_pigeon_times.pop_front()
			release_pigeon()
		return
	if _pigeon.relieved or not _pigeon.has_clock:
		return
	for character: Character in cast.get_children():
		if not character.leaving and not character.hidden_by_gag and absf(character.position.x - _pigeon.position.x) < 25.0:
			_pigeon.relieved = true
			_drop_on(character)
			return


func release_pigeon() -> void:
	_pigeon = Pigeon.new()
	_pigeon.setup(pigeon_texture, wing_texture, randf() < 0.5)
	effects.add_child(_pigeon)


func _drop_on(character: Character) -> void:
	var dropping := Sprite2D.new()
	dropping.texture = dropping_texture
	dropping.scale = Vector2.ONE * 0.22
	dropping.position = _pigeon.position + Vector2(0, 60)
	effects.add_child(dropping)
	var tween := dropping.create_tween()
	tween.tween_property(dropping, ^"position:y", character.position.y - 610.0, 0.22).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tween.tween_callback(func() -> void:
		dropping.queue_free()
		if playing and is_instance_valid(character) and not character.leaving:
			character.soil(dropping_texture, dropping.position)
			_popup("MERCI LE PIGEON ! +%d" % _add_points(tuning.body_points), dropping.position + Vector2(0, 240), 56)
			crowd.cheer(0.6)
			_refresh_hud())


func _catch_clock(point: Vector2) -> void:
	_pigeon.startle()
	stats.pigeons += 1
	bonus_time += tuning.pigeon_bonus
	_play(event_player, clock_sound)
	_puff(point, Color(0.6, 0.66, 0.78), 12, 0.8)
	_show_noise(["COUIC !", "FLAP FLAP !"], point, Color(0.6, 0.66, 0.78))
	_popup("+%d SECONDES !" % int(tuning.pigeon_bonus), point + Vector2(0, 190), 84)
	crowd.cheer(0.8)
	_after_scoring()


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
	var point := projectile.position
	if playing and not (is_instance_valid(_pigeon) and _pigeon.is_hit(point)):
		for character: Character in cast.get_children():
			if character.is_repelling() and character.zone_at(point) != &"":
				_repel(projectile, character)
				return
	projectile.queue_free()
	if not playing:
		return
	if is_instance_valid(_pigeon) and _pigeon.is_hit(point):
		_catch_clock(point)
		return
	for character: Character in cast.get_children():
		var zone := character.zone_at(point)
		if zone != &"":
			_hit(character, zone, projectile.data, point)
			return
	for decoy: Decoy in props.get_children():
		if decoy.contains(point, tuning.hit_tolerance):
			decoy.topple()
			stats.decoys += 1
			_miss(projectile.data, point, "C'ÉTAIT DU CARTON !")
			return
	_miss(projectile.data, point, "Dans le public !" if point.y > 1200.0 else "Raté")


func _repel(projectile: Projectile, character: Character) -> void:
	stats.repelled += 1
	projectile.bounce(1.0 if projectile.position.x > character.position.x else -1.0)
	_show_noise(["BOÏNG !", "DZOING !"], projectile.position, Color("ffd21f"))
	_popup("Repoussé", projectile.position + Vector2(0, 190), 52)


func _miss(object: ProjectileData, point: Vector2, text := "Raté") -> void:
	stats.misses += 1
	if _bomb == null:
		combo = 0
	_refresh_hud()
	_puff(point, object.color, 6, 0.6)
	_popup(text, point, 52)
	if point.y > 1200.0:
		crowd.cheer(0.5)


func _hit(character: Character, zone: StringName, object: ProjectileData, point: Vector2) -> void:
	var points := tuning.head_points if zone == &"head" else tuning.body_points
	combo = mini(combo + 1, tuning.combo_max)
	stats.count_hit(character.data.display_name, object.display_name, zone == &"head")
	points = _add_points(points * combo)
	character.take_hit(object, point, zone)
	if object.effect == ProjectileData.Effect.WASH:
		_wash(character, point)
	impact_player.pitch_scale = 1.0 + 0.04 * (combo - 1)
	_play(impact_player, reactions.pick_sound(object.sounds))
	_puff(point, object.color, 14, 1.0)
	_show_hitmarker(point)
	# Sous le point d'impact : les points ne doivent pas cacher la grimace.
	_show_noise(object.noises, point, object.color)
	_popup(("TÊTE ! +%d" if zone == &"head" else "+%d") % points, point + Vector2(0, 190), 72 if zone == &"head" else 60)
	if zone == &"head" and combo > _photo_combo:
		_take_photo(character)
	_after_scoring()
	if _bomb == null:  # la foule a la parole pendant que la bombe tombe
		if combo >= tuning.combo_max:
			_drop_bomb()
		else:
			_speak(reactions.pick_line(character.data.id, object.id, on_screen(), elapsed), character.data.display_name, character.position.x)
	_impact_feedback()


func _add_points(points: int) -> int:
	points *= tuning.rush_factor if rush else 1
	score += points
	return points


func _after_scoring() -> void:
	if stats.check_goal():
		_popup("DÉFI RÉUSSI ! +%d" % _add_points(tuning.goal_points), Vector2(540, 560), 84, 1.0)
		_play(event_player, applause_sound)
		crowd.cheer(1.0)
	_refresh_hud()


func _wash(character: Character, point: Vector2) -> void:
	var cleaned := character.wash()
	stats.cleaned += cleaned
	if cleaned > 0:
		_popup("%d TACHE%s ! +%d" % [cleaned, "S" if cleaned > 1 else "", _add_points(cleaned * tuning.clean_points)], point + Vector2(0, 280), 56)


## Photo de presse pour la une. Trois au plus par manche, car lire l'écran coûte cher sur un téléphone.
func _take_photo(character: Character) -> void:
	if DisplayServer.get_name() == "headless" or combo < _photo_combo + 2 and _photo_combo > 0:
		return
	_photo_combo = combo
	var center := character.position + Vector2(0, -530)
	await get_tree().create_timer(0.09, true, false, true).timeout
	await RenderingServer.frame_post_draw
	var to_pixels := get_viewport().get_final_transform() * world.get_global_transform_with_canvas()
	var image := get_viewport().get_texture().get_image()
	var area := Rect2i(to_pixels * Rect2(center - Vector2(400, 230), Vector2(800, 460))).intersection(Rect2i(Vector2i.ZERO, image.get_size()))
	if area.has_area():
		photo = image.get_region(area)
		photo.convert(Image.FORMAT_L8)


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


# --- Attaques spéciales ---

func _on_special(character: Character) -> void:
	if not playing:
		return
	match character.data.special:
		CharacterData.Special.DECOY:
			if character.lane_width() < 300.0:  # pas la place à deux
				return
			_place_decoy(character)
		CharacterData.Special.SMOKE:
			_spread_smoke()
	_play(event_player, special_sound)
	_popup(character.data.special_name, Vector2(character.position.x, 520), 72, 0.9)


func _place_decoy(character: Character) -> void:
	for old: Decoy in props.get_children():
		old.topple()
	var decoy := Decoy.new()
	decoy.setup(character.data, tuning.decoy_time)
	decoy.position = character.position
	props.add_child(decoy)
	_puff(character.position + Vector2(0, -380), Color.WHITE, 20, 1.2)
	character.jump_aside()
	_puff(character.position + Vector2(0, -380), Color.WHITE, 20, 1.2)


func _spread_smoke() -> void:
	for i in 9:
		var cloud := Sprite2D.new()
		cloud.texture = smoke_texture
		cloud.position = Vector2(540.0 + (i - 4) * 115.0, 640.0 + (i * 2 % 3) * 170.0)
		cloud.rotation = randf() * TAU
		cloud.scale = Vector2.ZERO
		effects.add_child(cloud)
		var tween := cloud.create_tween()
		tween.tween_property(cloud, ^"scale", Vector2.ONE * randf_range(1.35, 1.75), 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.tween_property(cloud, ^"position:x", randf_range(-60.0, 60.0), tuning.smoke_time).as_relative()
		tween.tween_property(cloud, ^"scale", Vector2.ZERO, 0.3)
		tween.tween_callback(cloud.queue_free)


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
	stats.bombs += 1
	var points := _add_points(tuning.bomb_points)
	crowd.cheer(1.0)
	for character: Character in cast.get_children():
		character.whiten()
	for x: float in [160.0, 540.0, 920.0]:
		_puff(Vector2(x, 760), Color.WHITE, 34, 2.2)
	_play(fx_player, explosion_sound)
	_popup("+%d" % points, Vector2(540, 640), 96)
	_after_scoring()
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


## Bruit de BD, penché, à côté du point d'impact.
func _show_noise(noises: Array, point: Vector2, color: Color) -> void:
	if noises.is_empty():
		return
	var label := Label.new()
	label.text = noises.pick_random()
	label.theme_type_variation = &"Outlined"
	label.add_theme_font_size_override(&"font_size", 92)
	label.add_theme_color_override(&"font_color", color.lightened(0.15))
	label.add_theme_constant_override(&"outline_size", 30)
	effects.add_child(label)
	var size := label.get_minimum_size()
	var side := -1.0 if point.x > 540.0 else 1.0
	label.position = (point + Vector2(side * 270.0, -110.0) - size / 2.0).clamp(Vector2(30, 500), Vector2(1050 - size.x, 1100))
	label.pivot_offset = size / 2.0
	label.rotation = side * randf_range(0.1, 0.22)
	label.scale = Vector2.ONE * 0.2
	var tween := label.create_tween()
	tween.tween_property(label, ^"scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_interval(0.3)
	tween.tween_property(label, ^"modulate:a", 0.0, 0.15)
	tween.tween_callback(label.queue_free)


func _popup(text: String, point: Vector2, font_size: int, seconds := 0.45) -> void:
	var label := Label.new()
	label.text = text
	label.theme_type_variation = &"Outlined"
	label.add_theme_font_size_override(&"font_size", font_size)
	effects.add_child(label)
	label.position = (point - label.get_minimum_size() / 2.0).clamp(Vector2(30, 480), Vector2(1050 - label.get_minimum_size().x, 1300))
	var tween := label.create_tween()
	tween.tween_property(label, ^"position:y", -90.0, seconds + 0.25).as_relative().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.parallel().tween_property(label, ^"modulate:a", 0.0, 0.3).set_delay(seconds)
	tween.tween_callback(label.queue_free)


func _refresh_hud() -> void:
	score_label.text = str(score)
	combo_label.text = "Combo x%d" % maxi(combo, 1)
	combo_bar.max_value = tuning.combo_max
	combo_bar.value = combo
	crowd.mood = float(combo) / tuning.combo_max
	if stats.goal_reached:
		goal_label.text = "Défi réussi !"
	else:
		goal_label.text = "Défi : %s (%d/%d)" % [stats.goal.text, stats.goal_progress(), stats.goal.target]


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
