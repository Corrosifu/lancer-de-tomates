extends Node
## Met en scène un moment du jeu pour une capture :
## bash tools/shot.sh .cache/x.png 1.2 res://test/capture.tscn impact|duo|bombe|nuage|harangue|carton|fumee|tarte|poisson|pigeon|fin|partie


func _ready() -> void:
	SaveFile.path = "user://capture.json"
	DirAccess.remove_absolute(SaveFile.path)
	seed(4)
	var main: Main = preload("res://main.tscn").instantiate()
	add_child(main)
	var args := OS.get_cmdline_user_args()
	var moment := args[3] if args.size() > 3 else "impact"
	var game := main.game
	main._start()
	if moment == "partie":
		_play(game)
		return
	game.elapsed = 0.01
	game._segment = 0
	game._segments = [[]]
	var ids: Array = {"impact": ["tribun"], "duo": ["tribun", "guetteuse"], "bombe": ["sortant"], "nuage": ["sortant"], "harangue": ["tribun"], "carton": ["guetteuse"],
		"fumee": ["sortant"], "tarte": ["tribun"], "poisson": ["guetteuse"], "pigeon": ["sortant"], "fin": ["guetteuse"]}[moment]
	game.bring_on(game.characters.filter(func(c: CharacterData) -> bool: return String(c.id) in ids))
	await get_tree().create_timer(0.75).timeout
	var target: Character = game.cast.get_children().filter(func(c: Character) -> bool: return not c.leaving and String(c.data.id) == ids[0])[0]
	if moment in ["harangue", "carton", "fumee"]:
		target.hits = game.tuning.hits_to_anger
		target._special_wait = 0.0
		target.face.texture = target.data.face_angry
		return
	if moment == "pigeon":
		game.release_pigeon()
		game._pigeon.position.x = 420.0 if game._pigeon._side > 0.0 else 660.0
		return
	var object: ProjectileData = game.projectiles[{"nuage": 1, "tarte": 3, "poisson": 4}.get(moment, 0)]
	if moment == "fin":
		game.score = 41800
		game.finished.connect(func(_score: int, _found: Array[String]) -> void: print("FIN"))
		get_tree().create_timer(0.6).timeout.connect(func() -> void: game._finish())
	if moment == "bombe":
		game.combo = game.tuning.combo_max - 1
	game._hit(target, &"head", object, target.position + Vector2(20, -430))


## Joue une manche entière au rythme normal ; le journal dit ce qui s'est passé.
func _play(game: Game) -> void:
	game.finished.connect(func(score: int, found: Array[String]) -> void: print("PARTIE_FINIE score=%d repliques=%s" % [score, found]))
	while game.playing:
		var targets := game.cast.get_children().filter(func(c: Character) -> bool: return not c.leaving)
		if not targets.is_empty() and game.held.visible:
			game.select(game.projectiles.pick_random())
			var aim := Vector2(targets.pick_random().position.x, 850.0) - Game.HAND
			game.throw(Game.HAND, aim.normalized() * randf_range(1500, 4500))
		await get_tree().create_timer(0.55).timeout
