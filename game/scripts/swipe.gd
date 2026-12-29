class_name Swipe
extends RefCounted
## Transforme le geste du doigt en vitesse, puis en point d'arrivée.

## Un tir faible arrive aux pieds, un tir maximal arrive à la tête.
const SHORT_Y := 1290.0
const LONG_Y := 575.0

var _points: Array[Vector2] = []
var _times: Array[float] = []


func add(point: Vector2, now: float) -> void:
	_points.append(point)
	_times.append(now)


## Vitesse sur les dernières fractions de seconde : un doigt arrêté avant de lâcher donne zéro.
func velocity(now: float, window: float) -> Vector2:
	var last := _points.size() - 1
	var first := last
	while first > 0 and now - _times[first - 1] <= window:
		first -= 1
	if last < 0 or first == last:
		return Vector2.ZERO
	return (_points[last] - _points[first]) / maxf(now - _times[first], 0.008)


static func power(speed: float, mass: float, tuning: Tuning) -> float:
	return pow(clampf(inverse_lerp(tuning.swipe_min_speed, tuning.swipe_max_speed, speed), 0.0, 1.0), mass)


static func landing_point(from: Vector2, direction: Vector2, strength: float, tuning: Tuning) -> Vector2:
	var y := minf(lerpf(SHORT_Y, LONG_Y, strength), from.y - 40.0)
	var slope := clampf(direction.x / maxf(-direction.y, 0.001), -tan(deg_to_rad(tuning.max_angle)), tan(deg_to_rad(tuning.max_angle)))
	return Vector2(from.x + slope * (from.y - y), y)
