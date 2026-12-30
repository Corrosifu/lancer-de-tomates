class_name Decoy
extends Node2D
## Double en carton d'un personnage, posé sur un pied en bois.

const CARDBOARD := preload("res://art/carton.gdshader")

var data: CharacterData
var down := false


func setup(character: CharacterData, seconds: float) -> void:
	data = character
	var print_material := ShaderMaterial.new()
	print_material.shader = CARDBOARD
	for texture: Texture2D in [data.arms, data.body, data.face_neutral, data.accessory]:
		var layer := Sprite2D.new()
		layer.texture = texture
		layer.position.y = Character.ARMS_Y
		layer.material = print_material
		add_child(layer)
	var tween := create_tween()
	tween.tween_interval(seconds)
	tween.tween_callback(topple)


func _draw() -> void:
	draw_line(Vector2(-90, 0), Vector2(90, 0), Color("0d0b10"), 40.0)
	draw_line(Vector2(-78, 0), Vector2(78, 0), Color("b57f27"), 20.0)


func contains(point: Vector2, margin: float) -> bool:
	var local := point - position
	return not down and (data.zone_head.grow(margin).has_point(local) or data.zone_body.grow(margin).has_point(local))


func topple() -> void:
	if down:
		return
	down = true
	var tween := create_tween()
	tween.tween_property(self, ^"rotation", PI / 2.0, 0.55).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, ^"modulate:a", 0.0, 0.25)
	tween.tween_callback(queue_free)
