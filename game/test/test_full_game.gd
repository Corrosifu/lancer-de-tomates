extends GutTest

const MAIN := preload("res://main.tscn")
const TEST_SAVE := "user://test_sauvegarde.json"

var _real_path := SaveFile.path


func before_each() -> void:
	SaveFile.path = TEST_SAVE
	DirAccess.remove_absolute(TEST_SAVE)


func after_each() -> void:
	SaveFile.path = _real_path
	Engine.time_scale = 1.0


func launch() -> Main:
	var main: Main = MAIN.instantiate()
	add_child_autofree(main)
	return main


func tap(button: Button) -> void:
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.position = button.get_global_rect().get_center()
	for pressed: bool in [true, false]:
		click.pressed = pressed
		get_viewport().push_input(click.duplicate(), true)


## Un joueur qui vise le premier personnage touchable, jusqu'à la fin de la manche.
func play_until_end(main: Main) -> void:
	var game := main.game
	while game.playing:
		var targets := game.cast.get_children().filter(func(c: Character) -> bool: return not c.leaving)
		if targets.is_empty() or not game.held.visible:
			await wait_process_frames(1)
			continue
		game.select(game.projectiles.pick_random())
		game.throw(Game.HAND, Vector2(targets[0].position.x - Game.HAND.x, -(Game.HAND.y - 850.0)).normalized() * 2600.0)
		await wait_seconds(0.12)


func test_from_title_to_end_and_replay() -> void:
	var main := launch()
	main.game.tuning = main.game.tuning.duplicate()
	main.game.tuning.round_time = 6.0
	await wait_process_frames(2)
	assert_true(main.title.visible)
	assert_false(main.game.playing)
	tap(main.play_button)
	assert_true(main.game.playing)
	assert_false(main.title.visible)
	await play_until_end(main)
	assert_true(main.end.visible)
	assert_gt(main.game.score, 0)
	assert_eq(main.end_score.text, str(main.game.score))
	assert_string_contains(main.end_discovered.text, "sur 5")
	tap(main.replay_button)
	assert_false(main.game.playing, "gestes ignorés juste après la fin")
	await wait_seconds(Main.REPLAY_GUARD + 0.2)
	tap(main.replay_button)
	assert_true(main.game.playing, "rejouer en un tap")
	assert_eq(main.game.score, 0)


func test_best_score_and_discoveries_survive_restart() -> void:
	var first := launch()
	first.game.start()
	first._on_finished(4200, ["tribun_01"] as Array[String])
	first._on_finished(100, ["sortant_01"] as Array[String])
	var second := launch()
	assert_eq(second.save.best, 4200)
	assert_string_contains(second.title_best.text, "4200")
	second.game.start()
	second._on_finished(50, [] as Array[String])
	assert_eq(second.end_discovered.text, "Réactions découvertes : 2 sur 5")


func test_effects_option_is_kept() -> void:
	var first := launch()
	await wait_process_frames(2)
	assert_true(first.game.effects_enabled)
	tap(first.effects_button)
	assert_false(first.game.effects_enabled)
	assert_false(launch().game.effects_enabled)


func test_broken_save_does_not_crash() -> void:
	for content: String in ["{pas du json", "[]", '{"best": "x", "discovered": 3, "effects": null}']:
		var file := FileAccess.open(TEST_SAVE, FileAccess.WRITE)
		file.store_string(content)
		file.close()
		assert_eq(SaveFile.read(), {"best": 0, "discovered": [], "effects": true})
	assert_eq(launch().save.best, 0)


func test_main_buttons_are_big_enough() -> void:
	var main := launch()
	main.end.show()
	await wait_process_frames(2)
	for button: Button in [main.play_button, main.effects_button, main.replay_button]:
		assert_gte(button.size.y, 120.0, button.name)
