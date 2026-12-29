class_name Character
extends Node2D
## Affiche et anime un personnage d'après ses données. Ne connaît aucun identifiant.

const ENTER_SPEED := 1500.0
const ARMS_Y := -342.0

signal vanished(at: Vector2)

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
	sign_label.text = data.sign_text
	sign_label.visible = data.sign_text != ""


func _draw() -> void:
	if data.body == null:  # cible grise de secours
		draw_rect(data.zone_body, Color.GRAY)
		draw_rect(data.zone_head, Color.DARK_GRAY)


func _process(delta: float) -> void:
	_time += delta
	if leaving:
		position.x = move_toward(position.x, _goal, ENTER_SPEED * delta)
		if is_equal_approx(position.x, _goal):
			queue_free()
	elif not _entered:
		var inside := clampf(position.x, _lane.x, _lane.y)
		position.x = move_toward(position.x, inside, ENTER_SPEED * delta)
		_entered = is_equal_approx(position.x, inside)
	elif _wait > 0.0:
		_wait -= delta
	else:
		position.x = move_toward(position.x, _goal, data.speed * delta)
		if is_equal_approx(position.x, _goal):
			_wait = data.pause
			_goal = _next_goal()
	var walking := _wait <= 0.0 and (data.speed > 0.0 or not _entered)
	visual.position.y = -absf(sin(_time * 9.0)) * data.bounce if walking else 0.0
	var rage := 2.0 if hits >= tuning.hits_to_anger else 1.0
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


func take_hit(object: ProjectileData, point: Vector2) -> void:
	hits += 1
	_show_hit_face()
	_add_splat(object, point)
	_knock(object.mass, point)
	if data.gag != CharacterData.Gag.NONE and object.id == data.gag_object:
		_play_gag()


## Bombe de farine : tout blanc pendant un moment.
func whiten() -> void:
	_show_hit_face()
	var tween := create_tween()
	tween.tween_property(visual.material, ^"shader_parameter/flour", 0.0, 2.5).from(1.0).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)


func watch(threat_x: float) -> void:
	if data.looks_away and not leaving:
		visual.scale.x = -1.0 if threat_x > position.x else 1.0


func _show_hit_face() -> void:
	face.texture = data.face_hit
	if _face_tween:
		_face_tween.kill()
	_face_tween = create_tween()
	_face_tween.tween_interval(0.55)
	_face_tween.tween_callback(func() -> void:
		face.texture = data.face_angry if hits >= tuning.hits_to_anger else data.face_neutral)


func _add_splat(object: ProjectileData, point: Vector2) -> void:
	var splat := Sprite2D.new()
	splat.texture = object.splat
	splat.position = visual.to_local(get_parent().to_global(point))
	splat.rotation = randf() * TAU
	splat.scale = Vector2.ONE * 0.3
	visual.add_child(splat)
	var tween := splat.create_tween()
	tween.tween_property(splat, ^"scale", Vector2.ONE * 0.85, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_interval(1.0)
	tween.tween_property(splat, ^"modulate:a", 0.0, 0.5)
	tween.tween_callback(splat.queue_free)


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
		position.x = _lane.x if position.x > (_lane.x + _lane.y) / 2.0 else _lane.y
		vanished.emit(position)
