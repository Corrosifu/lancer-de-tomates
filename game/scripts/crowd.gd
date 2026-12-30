class_name Crowd
extends Node2D
## Public vu de dos. Il s'agite avec le combo et saute quand il est content.

## De 0 (calme) à 1 (debout sur les sièges).
var mood := 0.0

var _jump := 0.0
var _time := 0.0


func cheer(strength: float) -> void:
	_jump = maxf(_jump, strength)


func _process(delta: float) -> void:
	_time += delta
	_jump = move_toward(_jump, 0.0, delta * 0.8)
	for i in get_child_count():
		var row: Sprite2D = get_child(i)
		# Les pieds restent au sol : seule la hauteur change.
		row.scale.y = row.scale.x * (1.0 + (0.03 + 0.1 * mood + 0.3 * _jump) * absf(sin(_time * (3.0 + 5.0 * maxf(mood, _jump)) + i * PI / 2.0)))
