extends GameTest
## Objets à effet, attaques spéciales, pigeon, défi, fin de manche doublée et une du journal.


func angry(id: StringName) -> Character:
	await put_on_stage([character_data(id)])
	var target := actor(id)
	target._entered = true
	target.hits = game.tuning.hits_to_anger
	target._special_wait = 0.0
	await wait_process_frames(3)
	return target


## Fait atterrir un objet à un endroit précis.
func land(object: StringName, point: Vector2) -> Projectile:
	var projectile := Projectile.new()
	projectile.launch(object_data(object), point, point, 100.0, 0.0)
	game.flying.add_child(projectile)
	game._on_landed(projectile)
	return projectile


func test_every_object_has_noises() -> void:
	assert_eq(game.projectiles.size(), 6)
	for object: ProjectileData in game.projectiles:
		assert_gt(object.noises.size(), 1, object.id)


func test_pie_on_head_stuns() -> void:
	await put_on_stage([character_data(&"tribun")])
	var target := actor(&"tribun")
	game._hit(target, &"body", object_data(&"tarte"), target.position + Vector2(0, -250))
	assert_eq(target._stun_left, 0.0, "au corps : simple tache")
	game._hit(target, &"head", object_data(&"tarte"), target.position + Vector2(0, -500))
	assert_gt(target._stun_left, 0.0)
	assert_eq(target.face.get_child_count(), 1, "tarte collée au visage")
	await wait_seconds(game.tuning.stun_time + 0.6)
	assert_eq(target._stun_left, 0.0)
	assert_eq(target.face.get_child_count(), 0)


func test_fish_spins_then_comes_back_straight() -> void:
	await put_on_stage([character_data(&"sortant")])
	hit(&"sortant", &"poisson")
	await wait_seconds(0.1)
	assert_true(actor(&"sortant")._spin.is_running())
	await wait_seconds(1.0)
	assert_almost_eq(actor(&"sortant").visual.scale.x, 1.0, 0.001)


func test_sponge_cleans_scores_and_calms() -> void:
	await put_on_stage([character_data(&"sortant")])
	for i in 3:
		hit(&"sortant", &"tomate")
	assert_true(actor(&"sortant").is_angry())
	var before := game.score
	hit(&"sortant", &"eponge")
	assert_eq(game.stats.cleaned, 3)
	assert_eq(game.score - before, 4 * game.tuning.body_points + 3 * game.tuning.clean_points)
	assert_false(actor(&"sortant").is_angry())
	hit(&"sortant", &"eponge")
	assert_eq(game.stats.cleaned, 3, "la mousse n'est pas une tache")


func test_no_special_before_anger() -> void:
	await put_on_stage([character_data(&"tribun")])
	var target := actor(&"tribun")
	target._special_wait = 0.0
	await wait_seconds(0.2)
	assert_false(target.is_repelling())


func test_harangue_repels_without_breaking_combo() -> void:
	var target: Character = await angry(&"tribun")
	assert_true(target.is_repelling())
	game.combo = 4
	land(&"tomate", target.position + Vector2(0, -250))
	assert_eq(game.score, 0)
	assert_eq(game.combo, 4)
	assert_eq(game.stats.repelled, 1)
	target._repel_left = 0.0
	land(&"tomate", target.position + Vector2(0, -250))
	assert_gt(game.score, 0, "touchable de nouveau")


func test_decoy_takes_the_hit() -> void:
	var target: Character = await angry(&"guetteuse")
	assert_eq(game.props.get_child_count(), 1)
	var decoy: Decoy = game.props.get_child(0)
	assert_gt(absf(decoy.position.x - target.position.x), 250.0, "le vrai est ailleurs")
	game.combo = 3
	land(&"tomate", decoy.position + Vector2(0, -250))
	assert_eq(game.score, 0)
	assert_eq(game.combo, 0)
	assert_eq(game.stats.decoys, 1)
	assert_true(decoy.down)


func test_no_decoy_in_duo() -> void:
	await put_on_stage([character_data(&"tribun"), character_data(&"guetteuse")])
	game._on_special(actor(&"guetteuse"))
	assert_eq(game.props.get_child_count(), 0)


func test_smoke_covers_then_clears() -> void:
	game.tuning.smoke_time = 0.4
	await angry(&"sortant")
	var clouds := func() -> int: return game.effects.get_children().filter(
		func(node: Node) -> bool: return node is Sprite2D and node.texture == game.smoke_texture).size()
	assert_gt(clouds.call(), 4)
	await wait_seconds(1.6)
	assert_eq(clouds.call(), 0)


func test_pigeon_gives_time_once() -> void:
	await put_on_stage([])
	game.release_pigeon()
	game._pigeon.position = Vector2(540, 600)
	var before := game.time_left()
	land(&"tomate", Vector2(540, 620))
	assert_almost_eq(game.time_left(), before + game.tuning.pigeon_bonus, 0.01)
	land(&"tomate", Vector2(540, 620))
	assert_eq(game.stats.pigeons, 1)


func test_pigeon_drops_on_character() -> void:
	await put_on_stage([character_data(&"sortant")])
	game.release_pigeon()
	game._pigeon.position.x = actor(&"sortant").position.x
	await wait_seconds(0.6)
	assert_eq(game.score, game.tuning.body_points)
	assert_eq(actor(&"sortant").hits, 0, "le pigeon n'énerve pas à la place du joueur")


func test_bonus_time_never_brings_back_previous_character() -> void:
	game.tuning.round_time = 40.0
	game.elapsed = 21.0
	await wait_process_frames(2)
	var segment := game._segment
	game.bonus_time = 10.0
	await wait_process_frames(2)
	assert_eq(game._segment, segment)


func test_goal_pays_once() -> void:
	game.stats.goal = {"text": "test", "stat": &"hits", "target": 2}
	await put_on_stage([character_data(&"sortant")])
	hit(&"sortant", &"tomate")
	assert_false(game.stats.goal_reached)
	hit(&"sortant", &"tomate")
	assert_true(game.stats.goal_reached)
	assert_eq(game.score, 3 * game.tuning.body_points + game.tuning.goal_points)
	hit(&"sortant", &"tomate")
	assert_eq(game.score, 6 * game.tuning.body_points + game.tuning.goal_points)


func test_every_goal_can_be_measured() -> void:
	for goal in RoundStats.GOALS:
		var stats := RoundStats.new()
		stats.goal = goal
		assert_eq(stats.goal_progress(), 0, goal.text)


func test_last_seconds_are_doubled() -> void:
	await put_on_stage([character_data(&"sortant")])
	game.elapsed = game.tuning.round_time - 5.0
	await wait_process_frames(2)
	assert_true(game.rush)
	game._segments = [[]]
	assert_eq(game._add_points(100), 100 * game.tuning.rush_factor)


func test_newspaper_always_has_a_headline() -> void:
	var stats := RoundStats.new()
	assert_ne(stats.headline(), "")
	stats.count_hit("Le Tribun", "Tomate", true)
	assert_string_contains(stats.headlines()[0], "LE TRIBUN")
	stats.misses = 9
	assert_has(stats.headlines(), "LE DÉCOR PORTE PLAINTE")
	assert_eq(RoundStats.rank(0), "Main molle")
	assert_eq(RoundStats.rank(999999), "Légende de la tomate")
