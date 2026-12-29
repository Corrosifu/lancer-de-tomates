extends Node

@onready var game: Game = $Game


func _ready() -> void:
	print("BOOT_OK")  # exigé par tools/verify.sh
	game.start()
