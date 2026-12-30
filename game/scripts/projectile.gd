class_name Projectile
extends Sprite2D
## Objet en vol. Il « arrive » dans le plan des personnages à la fin de sa trajectoire.

signal landed(projectile: Projectile)

var data: ProjectileData

var _from: Vector2
var _to: Vector2
var _duration := 0.4
var _arc := 0.0
var _progress := 0.0


func launch(object: ProjectileData, from: Vector2, to: Vector2, duration: float, arc: float) -> void:
	data = object
	texture = object.texture
	_from = from
	_to = to
	_duration = duration
	_arc = arc
	position = from


## Renvoyé vers le haut par une harangue.
func bounce(side: float) -> void:
	var tween := create_tween().set_parallel()
	tween.tween_property(self, ^"position", position + Vector2(side * 900.0, -500.0), 0.5)
	tween.tween_property(self, ^"rotation", rotation + side * 3.0 * TAU, 0.5)
	tween.chain().tween_callback(queue_free)


func _process(delta: float) -> void:
	_progress = minf(_progress + delta / _duration, 1.0)
	position = _from.lerp(_to, _progress) + Vector2.UP * _arc * 4.0 * _progress * (1.0 - _progress)
	scale = Vector2.ONE * lerpf(1.25, 0.75, _progress)
	rotation += data.spin * TAU * delta
	if _progress >= 1.0:
		set_process(false)
		landed.emit(self)
