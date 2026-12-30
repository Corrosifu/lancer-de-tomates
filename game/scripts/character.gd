class_name Character
extends Node2D
## Affiche et anime un personnage d'après ses données. Ne connaît aucun identifiant.

const ENTER_SPEED := 1500.0
const ARMS_Y := -342.0
const MAX_SPLATS := 10
## Milieu du visage, dans le repère du nœud Face.
const FACE_CENTER := Vector2(0, -72)

signal vanished(at: Vector2)
signal special_started(character: Character)

var data: CharacterData
var tuning: Tuning
var leaving := false
var hidden_by_gag := false
var hits := 0

var _lane := Vector2(230, 850)
var _goal := 0.0
var _wait := 0.0
var _time := 0.0
var _entered := false
var _recoil: Tween
var _face_tween: Tween
var _gag_tween: Tween
var _splats: Array[Sprite2D] = []
var _stun_left := 0.0
var _special_wait := 0.0
var _repel_left := 0.0
var _spin: Tween

@onready var visual: Node2D = $Visual
@onready var arms: Sprite2D = $Visual/Arms
@onready var body: Sprite2D = $Visual/Body
@onready var face: Sprite2D = $Visual/Face
@onready var accessory: Sprite2D = $Visual/Accessory
@onready var sign_label: Label = $Sign


func setup(character: CharacterData, settings: Tuning, lane: Vector2, from_left: bool) -> void:
	data = character
	tuning = settings
	_lane = lane
	_goal = lane.y if from_left else lane.x
	position.x = -300.0 if from_left else 1380.0


func _ready() -> void:
	arms.texture = data.arms
	body.texture = data.body
	face.texture = data.face_neutral
	accessory.texture = data.accessory
	_special_wait = tuning.special_first
	sign_label.text = data.sign_text
	sign_label.visible = data.sign_text != ""


func _draw() -> void:
	if is_repelling():  # ondes de la harangue
		for i in 3:
			var radius := 170.0 + fmod(_time * 420.0 + i * 110.0, 330.0)
			for style: Array in [[Color("0d0b10"), 30.0], [Color("ffd21f"), 14.0]]:
				draw_arc(Vector2(0, -500), radius, 0.0, TAU, 48, style[0], style[1])
	if data.body == null:  # cible grise de secours
		draw_rect(data.zone_body, Color.GRAY)
		draw_rect(data.zone_head, Color.DARK_GRAY)


func _process(delta: float) -> void:
	_time += delta
	_update_special(delta)
	_stun_left = maxf(_stun_left - delta, 0.0)
	if leaving:
		position.x = move_toward(position.x, _goal, ENTER_SPEED * delta)
		if is_equal_approx(position.x, _goal):
			queue_free()
	elif not _entered:
		var inside := clampf(position.x, _lane.x, _lane.y)
		position.x = move_toward(position.x, inside, ENTER_SPEED * delta)
		_entered = is_equal_approx(position.x, inside)
	elif _stun_left > 0.0:
		pass
	elif _wait > 0.0:
		_wait -= delta
	else:
		position.x = move_toward(position.x, _goal, data.speed * delta)
		if is_equal_approx(position.x, _goal):
			_wait = data.pause
			_goal = _next_goal()
	var walking := _wait <= 0.0 and _stun_left <= 0.0 and (data.speed > 0.0 or not _entered)
	visual.position.y = -absf(sin(_time * 9.0)) * data.bounce if walking else 0.0
	var rage := 2.0 if is_angry() else 1.0
	face.rotation = sin(_time * 3.1) * 0.035 * rage
	arms.position.y = ARMS_Y + sin(_time * 7.0 * rage) * 7.0


func _next_goal() -> float:
	if data.move == CharacterData.Move.RANDOM:
		return randf_range(_lane.x, _lane.y)
	return _lane.x if is_equal_approx(_goal, _lane.y) else _lane.y


func leave() -> void:
	leaving = true
	_goal = -320.0 if position.x < 540.0 else 1400.0


## Rend &"head", &"body" ou &"" pour un point donné dans le repère du parent.
func zone_at(point: Vector2) -> StringName:
	if leaving or hidden_by_gag:
		return &""
	var local := point - position
	if data.zone_head.grow(tuning.hit_tolerance).has_point(local):
		return &"head"
	if data.zone_body.grow(tuning.hit_tolerance).has_point(local) or data.zone_arms.has_point(local):
		return &"body"
	return &""


func take_hit(object: ProjectileData, point: Vector2, zone := &"body") -> void:
	hits += 1
	_show_hit_face()
	if object.effect == ProjectileData.Effect.STUN and zone == &"head":
		_stick_on_face(object)
	else:
		_add_splat(object.splat, point, object.effect != ProjectileData.Effect.WASH)
	if object.effect == ProjectileData.Effect.SLAP:
		_spin_around()
	_knock(object.mass, point)
	if data.gag != CharacterData.Gag.NONE and object.id == data.gag_object:
		_play_gag()


## Salissure venue d'ailleurs que du joueur.
func soil(splat: Texture2D, point: Vector2) -> void:
	_show_hit_face()
	_add_splat(splat, point)


## Enlève les taches et calme le personnage. Rend le nombre de taches enlevées.
func wash() -> int:
	var cleaned := 0
	for splat in _splats:
		if is_instance_valid(splat) and not splat.is_queued_for_deletion():
			splat.queue_free()
			cleaned += 1
	_splats.clear()
	hits = 0
	_special_wait = tuning.special_first
	return cleaned


func is_angry() -> bool:
	return hits >= tuning.hits_to_anger


func is_repelling() -> bool:
	return _repel_left > 0.0 and not leaving


func lane_width() -> float:
	return _lane.y - _lane.x


## Passe de l'autre côté de sa zone.
func jump_aside() -> void:
	position.x = _lane.x if position.x > (_lane.x + _lane.y) / 2.0 else _lane.y


func _update_special(delta: float) -> void:
	if _repel_left > 0.0:
		_repel_left -= delta
		queue_redraw()
	if data.special == CharacterData.Special.NONE or leaving or hidden_by_gag or not _entered or _stun_left > 0.0 or not is_angry():
		return
	_special_wait -= delta
	if _special_wait > 0.0:
		return
	_special_wait = tuning.special_every
	if data.special == CharacterData.Special.REPEL:
		_repel_left = tuning.repel_time
	special_started.emit(self)


## Bombe de farine : tout blanc pendant un moment.
func whiten() -> void:
	_show_hit_face()
	var tween := create_tween()
	tween.tween_property(visual.material, ^"shader_parameter/flour", 0.0, 2.5).from(1.0).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)


func watch(threat_x: float) -> void:
	if data.looks_away and not leaving and not (_spin and _spin.is_running()):
		visual.scale.x = -1.0 if threat_x > position.x else 1.0


func _show_hit_face() -> void:
	face.texture = data.face_hit
	if _face_tween:
		_face_tween.kill()
	_face_tween = create_tween()
	_face_tween.tween_interval(maxf(0.55, _stun_left))
	_face_tween.tween_callback(func() -> void:
		face.texture = data.face_angry if is_angry() else data.face_neutral)


## lasting : reste jusqu'à l'éponge. Sinon (mousse), disparaît vite et ne compte pas comme une tache.
func _add_splat(texture: Texture2D, point: Vector2, lasting := true) -> void:
	var splat := Sprite2D.new()
	splat.texture = texture
	splat.position = visual.to_local(get_parent().to_global(point))
	splat.rotation = randf() * TAU
	splat.scale = Vector2.ONE * 0.3
	visual.add_child(splat)
	if lasting:
		_splats = _splats.filter(func(old: Variant) -> bool: return is_instance_valid(old))
		_splats.append(splat)
	if _splats.size() > MAX_SPLATS:
		_splats.pop_front().queue_free()
	var tween := splat.create_tween()
	tween.tween_property(splat, ^"scale", Vector2.ONE * 0.85, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_interval(0.5)
	if not lasting:
		tween.tween_property(splat, ^"modulate:a", 0.0, 0.3)
		tween.tween_callback(splat.queue_free)
		return
	# La tache coule et rapetisse : elle reste à nettoyer sans cacher le visage.
	tween.tween_property(splat, ^"scale", Vector2.ONE * 0.42, 0.5)
	tween.parallel().tween_property(splat, ^"position:y", 34.0, 0.5).as_relative()
	tween.tween_interval(tuning.splat_time)
	tween.tween_property(splat, ^"modulate:a", 0.0, 0.5)
	tween.tween_callback(splat.queue_free)


## Tarte : collée au visage, le personnage ne voit plus rien. Puis elle glisse.
func _stick_on_face(object: ProjectileData) -> void:
	_stun_left = tuning.stun_time
	_show_hit_face()
	var pie := Sprite2D.new()
	pie.texture = object.splat
	pie.position = FACE_CENTER
	pie.scale = Vector2.ONE * 0.5
	face.add_child(pie)
	var tween := pie.create_tween()
	tween.tween_property(pie, ^"scale", Vector2.ONE * 1.25, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_interval(tuning.stun_time * 0.6)
	tween.tween_property(pie, ^"position:y", 330.0, tuning.stun_time * 0.4).as_relative().set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tween.parallel().tween_property(pie, ^"modulate:a", 0.0, 0.15).set_delay(tuning.stun_time * 0.3)
	tween.tween_callback(pie.queue_free)


## Trois tours sur lui-même.
func _spin_around() -> void:
	if _spin and _spin.is_running():
		return
	_spin = create_tween()
	_spin.tween_method(func(angle: float) -> void:
		var width := cos(angle)
		visual.scale.x = width if absf(width) > 0.08 else 0.08, 0.0, 3.0 * TAU, 0.7).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)


func _knock(mass: float, point: Vector2) -> void:
	var side := -1.0 if point.x > position.x else 1.0
	if _recoil:
		_recoil.kill()
	_recoil = create_tween()
	visual.position.x = side * tuning.knockback * mass
	visual.rotation = side * 0.12 * mass
	visual.scale.y = 0.9
	_recoil.set_parallel().set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	_recoil.tween_property(visual, ^"position:x", 0.0, 0.5)
	_recoil.tween_property(visual, ^"rotation", 0.0, 0.5)
	_recoil.tween_property(visual, ^"scale:y", 1.0, 0.5)


func _play_gag() -> void:
	if _gag_tween and _gag_tween.is_running():
		return
	_gag_tween = create_tween()
	match data.gag:
		CharacterData.Gag.DROP_ACCESSORY:
			_gag_tween.tween_property(accessory, ^"position:y", 690.0, 0.75).as_relative().set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
			_gag_tween.parallel().tween_property(accessory, ^"position:x", 150.0, 0.75).as_relative()
			_gag_tween.tween_interval(1.6)
			_gag_tween.tween_property(accessory, ^"position", accessory.position, 0.35).set_trans(Tween.TRANS_BACK)
		CharacterData.Gag.VANISH_IN_CLOUD:
			hidden_by_gag = true
			vanished.emit(position)
			_gag_tween.tween_property(visual, ^"modulate:a", 0.0, 0.25)
			_gag_tween.tween_interval(0.9)
			_gag_tween.tween_callback(_reappear)
			_gag_tween.tween_property(visual, ^"modulate:a", 1.0, 0.25)


func _reappear() -> void:
	hidden_by_gag = false
	if not leaving:
		jump_aside()
		vanished.emit(position)
