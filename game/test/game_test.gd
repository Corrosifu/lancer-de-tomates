class_name GameTest
extends GutTest
## Outils communs : une manche isolée, une cible fixe, un doigt simulé.

const GAME := preload("res://scenes/game.tscn")
const FIXED := preload("res://test/fixtures/cible_fixe.tres")

var game: Game


func before_each() -> void:
	game = new_game()


func after_each() -> void:
	Engine.time_scale = 1.0


func new_game(characters_dir := "res://data/characters") -> Game:
	var made: Game = GAME.instantiate()
	made.characters_dir = characters_dir
	made.tuning = made.tuning.duplicate()
	made.tuning.round_time = 100000.0  # pas de relais pendant un test
	add_child_autofree(made)
	made.start()
	return made


## Remplace les personnages à l'écran et attend qu'ils soient en place, immobiles.
func put_on_stage(group: Array) -> void:
	game.bring_on([])
	for old in game.cast.get_children():
		old.free()
	game._segment = 0
	game.bring_on(group.map(func(data: CharacterData) -> CharacterData:
		var still: CharacterData = data.duplicate()
		still.speed = 0.0
		return still))
	for character: Character in game.cast.get_children():
		character.position.x = (character._lane.x + character._lane.y) / 2.0
	await wait_process_frames(2)


func character_data(id: StringName) -> CharacterData:
	return game.characters.filter(func(c: CharacterData) -> bool: return c.id == id)[0]


func object_data(id: StringName) -> ProjectileData:
	return game.projectiles.filter(func(p: ProjectileData) -> bool: return p.id == id)[0]


func actor(id: StringName) -> Character:
	return game.cast.get_children().filter(func(c: Character) -> bool: return c.data.id == id)[0]


## Touche directement, sans passer par le geste.
func hit(id: StringName, object: StringName) -> void:
	var target := actor(id)
	game._hit(target, &"body", object_data(object), target.position + Vector2(0, -250))


## Vrai geste : appui, glissé puis relâcher, envoyés à la fenêtre comme sur un téléphone.
func swipe(from: Vector2, to: Vector2, steps := 6) -> void:
	_touch(from, true)
	for i in range(1, steps + 1):
		await wait_process_frames(1)
		var drag := InputEventScreenDrag.new()
		drag.position = game.world.position + from.lerp(to, float(i) / steps)
		get_viewport().push_input(drag, true)
	_touch(to, false)


func _touch(point: Vector2, pressed: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.pressed = pressed
	event.position = game.world.position + point
	get_viewport().push_input(event, true)
