extends GameTest


func test_tomato_on_tribun() -> void:
	await put_on_stage([character_data(&"tribun")])
	var target := actor(&"tribun")
	var halo_y := target.accessory.position.y
	hit(&"tribun", &"tomate")
	assert_eq(game.bubble.text.text, "Ma personne est sacrée")
	assert_false(game.bubble.banner.visible)
	assert_eq(target.face.texture, target.data.face_hit)
	await wait_seconds(1.0)
	assert_gt(target.accessory.position.y, halo_y + 400.0, "l'auréole est par terre")
	await wait_seconds(2.2)
	assert_almost_eq(target.accessory.position.y, halo_y, 1.0, "elle revient")


func test_flour_on_sortant() -> void:
	await put_on_stage([character_data(&"sortant")])
	var target := actor(&"sortant")
	var middle := target.position + Vector2(0, -250)
	hit(&"sortant", &"farine")
	assert_eq(game.bubble.text.text, "C'est de la poudre de perlimpinpin")
	assert_eq(target.zone_at(middle), &"", "intouchable dans son nuage")
	await wait_seconds(1.8)
	assert_false(target.hidden_by_gag)
	assert_almost_eq(target.visual.modulate.a, 1.0, 0.01)


func test_duo() -> void:
	await put_on_stage([character_data(&"tribun"), character_data(&"guetteuse")])
	hit(&"tribun", &"farine")
	assert_eq(game.bubble.text.text, "Moi, moi, moi... Mais qui elle est celle-là ?")
	assert_has(game.discovered, "tribun_02")


func test_duo_is_planned_in_every_round() -> void:
	for i in 20:
		var plan := game._plan_round()
		assert_eq(plan.filter(func(group: Array) -> bool: return group.size() == 2).size(), 1)
		assert_eq(plan.size(), 4)


func test_guetteuse_looks_away() -> void:
	await put_on_stage([character_data(&"guetteuse")])
	var target := actor(&"guetteuse")
	target.watch(target.position.x + 200.0)
	assert_lt(target.visual.scale.x, 0.0)
	target.watch(target.position.x - 200.0)
	assert_gt(target.visual.scale.x, 0.0)


func test_anger_after_several_hits() -> void:
	await put_on_stage([character_data(&"sortant")])
	var target := actor(&"sortant")
	for i in game.tuning.hits_to_anger:
		hit(&"sortant", &"tomate")
	await wait_seconds(0.9)
	assert_eq(target.face.texture, target.data.face_angry)


## Vrais dossiers de données, chacun privé d'un personnage : le jeu doit tourner sans code à changer.
func test_removing_any_character_keeps_the_game_running() -> void:
	var files := Array(ResourceLoader.list_directory("res://data/characters")).filter(
		func(file: String) -> bool: return file.ends_with(".tres"))
	assert_eq(files.size(), 3)
	for removed: String in files:
		var folder := "user://sans_%s" % removed.get_basename()
		DirAccess.make_dir_recursive_absolute(folder)
		for file: String in files:
			if file != removed:
				DirAccess.copy_absolute("res://data/characters/" + file, folder.path_join(file))
		game = new_game(folder)
		assert_eq(game.characters.size(), 2, removed)
		await wait_process_frames(3)
		assert_gt(game.on_screen().size(), 0)
		for data: CharacterData in game.characters:
			await put_on_stage([data])
			hit(data.id, &"farine")
