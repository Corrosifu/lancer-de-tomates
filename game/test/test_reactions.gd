extends GameTest

var reactions: Reactions


func before_each() -> void:
	super()
	reactions = Reactions.new(2.0)


func test_priority_is_duo_then_object_then_impact() -> void:
	assert_eq(reactions.pick_line(&"tribun", &"tomate", [&"tribun", &"guetteuse"], 0.0).id, "tribun_02")
	reactions = Reactions.new(2.0)
	assert_eq(reactions.pick_line(&"tribun", &"tomate", [&"tribun"], 0.0).id, "tribun_01")
	assert_eq(reactions.pick_line(&"guetteuse", &"tomate", [&"guetteuse"], 10.0).id, "guetteuse_01")
	assert_eq(reactions.pick_line(&"sortant", &"tomate", [&"sortant"], 20.0), {}, "bruitage seul")


func test_delay_between_lines() -> void:
	assert_false(reactions.pick_line(&"tribun", &"tomate", [&"tribun"], 5.0).is_empty())
	assert_true(reactions.pick_line(&"sortant", &"farine", [&"sortant"], 6.9).is_empty(), "trop tôt")
	assert_true(reactions.pick_combo_line(6.9).is_empty(), "la foule attend aussi")
	assert_false(reactions.pick_line(&"sortant", &"farine", [&"sortant"], 7.0).is_empty())


func test_same_line_never_twice_in_a_row() -> void:
	assert_false(reactions.pick_line(&"tribun", &"tomate", [&"tribun"], 0.0).is_empty())
	assert_true(reactions.pick_line(&"tribun", &"tomate", [&"tribun"], 50.0).is_empty())


func test_same_sound_never_twice_in_a_row() -> void:
	for object: ProjectileData in game.projectiles:
		assert_gt(object.sounds.size(), 1)
		var last: AudioStream = null
		for i in 60:
			var sound := reactions.pick_sound(object.sounds)
			assert_not_null(sound)
			if sound == last:
				fail_test("son répété : %s" % object.id)
			last = sound


func test_out_of_scope_triggers_never_come_out() -> void:
	for i in 200:
		var line := reactions.pick_line(&"javel", &"farine", [&"javel"], i * 10.0)
		if not line.is_empty():
			assert_eq(line.declencheur, "impact")


func test_invented_line_shows_banner() -> void:
	game._speak({"id": "x", "texte": "Test", "inventee": true}, "", 540.0)
	assert_true(game.bubble.is_visible_in_tree())
	assert_true(game.bubble.banner.is_visible_in_tree())
	assert_eq(game.bubble.banner.text, "RÉPLIQUE INVENTÉE")
	game._speak({"id": "y", "texte": "Test", "inventee": false}, "", 540.0)
	assert_false(game.bubble.banner.visible)


func test_bubble_stays_on_screen_with_longest_line() -> void:
	await put_on_stage([character_data(&"tribun"), character_data(&"guetteuse")])
	hit(&"tribun", &"tomate")
	await wait_seconds(0.4)
	var rect := Rect2(game.bubble.position, game.bubble.size)
	assert_true(Rect2(30, 240, 1020, 1000).encloses(rect), str(rect))


func test_max_combo_drops_flour_bomb() -> void:
	game.tuning.line_delay = 0.0
	game.reactions = Reactions.new(0.0)
	await put_on_stage([character_data(&"sortant")])
	for i in game.tuning.combo_max:
		hit(&"sortant", &"tomate")
	var before := game.score
	assert_not_null(game._bomb)
	await wait_seconds(1.1)
	assert_eq(game.score, before + game.tuning.bomb_points)
	assert_eq(game.combo, 0)
	assert_true(game.bubble.visible)
	assert_eq(game.bubble.text.text, "Explosion !")
	assert_true(game.bubble.banner.visible)
	var material: ShaderMaterial = actor(&"sortant").visual.material
	assert_gt(float(material.get_shader_parameter(&"flour")), 0.9, "tout le monde est blanc")
