class_name Pigeon
extends Node2D
## Traverse la scène avec un réveil. Le toucher fait tomber le réveil et donne du temps.

const SPEED := 250.0
const RADIUS := 125.0
const FLY_Y := 600.0

var has_clock := true
## Il ne s'oublie qu'une fois par passage.
var relieved := false

var _side := 1.0
var _time := 0.0
var _wing := Sprite2D.new()


func setup(body: Texture2D, wing: Texture2D, from_left: bool) -> void:
	_side = 1.0 if from_left else -1.0
	position = Vector2(-160.0 if from_left else 1240.0, FLY_Y)
	scale = Vector2(_side, 1.0) * 0.85
	var sprite := Sprite2D.new()
	sprite.texture = body
	add_child(sprite)
	_wing.texture = wing
	_wing.offset = Vector2(-20, -60)
	_wing.position = Vector2(-10, -10)
	add_child(_wing)


func _process(delta: float) -> void:
	_time += delta
	_wing.scale.y = 0.2 + 0.8 * absf(sin(_time * 11.0))
	position.x += _side * SPEED * delta * (1.0 if has_clock else 3.0)
	position.y = FLY_Y + sin(_time * 4.0) * 26.0 if has_clock else position.y - 520.0 * delta
	if position.x < -300.0 or position.x > 1380.0 or position.y < -300.0:
		queue_free()


func is_hit(point: Vector2) -> bool:
	return has_clock and position.distance_to(point) < RADIUS


func startle() -> void:
	has_clock = false
	rotation = -0.4 * _side
