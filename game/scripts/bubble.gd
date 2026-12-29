class_name Bubble
extends PanelContainer
## Bulle de réplique, avec le bandeau obligatoire quand la réplique est inventée.

## Sous le score et le chrono, au-dessus des têtes si la bulle est assez courte.
const TOP := 250.0
const BOTTOM := 480.0
const MARGIN := 40.0

var _tween: Tween

@onready var banner: Label = %Banner
@onready var speaker: Label = %Speaker
@onready var text: Label = %Text


func show_line(line: Dictionary, speaker_name: String, center_x: float, seconds: float) -> void:
	banner.visible = line.inventee
	speaker.text = speaker_name
	speaker.visible = speaker_name != ""
	text.text = line.texte
	show()
	reset_size()
	_place(center_x)
	pivot_offset = Vector2(size.x / 2.0, size.y)
	scale = Vector2.ONE * 0.5
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, ^"scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.tween_interval(seconds)
	_tween.tween_callback(hide)


func _place(center_x: float) -> void:
	position = Vector2(clampf(center_x - size.x / 2.0, MARGIN, 1080.0 - MARGIN - size.x), maxf(BOTTOM - size.y, TOP))
