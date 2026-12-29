extends GameTest


func test_swipe_towards_target_hits() -> void:
	await put_on_stage([FIXED])
	await swipe(Vector2(540, 1550), Vector2(540, 1100))
	await wait_seconds(0.8)
	assert_eq(actor(&"cible").hits, 1)
	assert_gt(game.score, 0)
	assert_eq(game.combo, 1)


func test_swipe_aside_misses_and_breaks_combo() -> void:
	await put_on_stage([FIXED])
	game.combo = 3
	await swipe(Vector2(540, 1550), Vector2(900, 1200))
	await wait_seconds(0.8)
	assert_eq(actor(&"cible").hits, 0)
	assert_eq(game.score, 0)
	assert_eq(game.combo, 0)


func test_finger_stopped_or_going_down_does_not_throw() -> void:
	await put_on_stage([FIXED])
	await swipe(Vector2(540, 1400), Vector2(540, 1600))
	assert_eq(game.flying.get_child_count(), 0, "vers le bas")
	_touch(Vector2(540, 1550), true)
	await wait_seconds(0.2)
	_touch(Vector2(540, 1550), false)
	assert_eq(game.flying.get_child_count(), 0, "doigt immobile")


func test_speed_chooses_height() -> void:
	var tuning := game.tuning
	var from := Vector2(540, 1450)
	var heights: Array[float] = []
	for speed: float in [600.0, 2300.0, 4200.0]:
		heights.append(Swipe.landing_point(from, Vector2(0, -speed), Swipe.power(speed, 1.0, tuning), tuning).y)
	await put_on_stage([FIXED])
	var target := actor(&"cible")
	assert_eq(target.zone_at(Vector2(540, heights[0])), &"", "geste mou : trop court")
	assert_eq(target.zone_at(Vector2(540, heights[1])), &"body")
	assert_eq(target.zone_at(Vector2(540, heights[2])), &"head")


func test_direction_is_followed() -> void:
	var left := Swipe.landing_point(Vector2(540, 1450), Vector2(-1000, -3000), 1.0, game.tuning)
	assert_almost_eq((left.x - 540.0) / (1450.0 - left.y), -1.0 / 3.0, 0.001)


func test_head_is_worth_more() -> void:
	await put_on_stage([FIXED])
	var target := actor(&"cible")
	game._hit(target, &"body", object_data(&"tomate"), Vector2(540, 900))
	var body := game.score
	game.score = 0
	game.combo = 0
	game._hit(target, &"head", object_data(&"tomate"), Vector2(540, 600))
	assert_gt(game.score, body)


func test_effects_option_disables_hit_stop_and_shake() -> void:
	await put_on_stage([FIXED])
	game.effects_enabled = false
	hit(&"cible", &"tomate")
	assert_eq(Engine.time_scale, 1.0)
	await wait_process_frames(2)
	assert_eq(game.stage.position, Vector2.ZERO)
	game.effects_enabled = true
	hit(&"cible", &"tomate")
	assert_lt(Engine.time_scale, 1.0)
	await wait_seconds(0.5)
	assert_eq(Engine.time_scale, 1.0)
	assert_eq(game.stage.position, Vector2.ZERO)


func test_object_buttons_receive_the_tap() -> void:
	var button: Button = game.object_buttons.get_child(1)
	await wait_process_frames(2)
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.position = button.get_global_rect().get_center()
	for pressed: bool in [true, false]:
		click.pressed = pressed
		get_viewport().push_input(click.duplicate(), true)
	assert_eq(game.selected, game.projectiles[1])
	assert_gte(button.size.y, 120.0)
