class_name Main
extends Node
## Enchaîne titre, manche et fin. Seul endroit qui lit et écrit la sauvegarde.

## Le joueur est encore en train de lancer quand la manche finit : on ignore ses gestes un instant.
const REPLAY_GUARD := 0.6

var save: Dictionary

@onready var game: Game = $Game
@onready var title: Control = %Title
@onready var end: Control = %End
@onready var play_button: Button = %Play
@onready var replay_button: Button = %Replay
@onready var effects_button: Button = %Effects
@onready var title_best: Label = %TitleBest
@onready var end_score: Label = %EndScore
@onready var end_best: Label = %EndBest
@onready var paper: PanelContainer = %Panel
@onready var headline: Label = %Headline
@onready var photo: TextureRect = %Photo
@onready var end_rank: Label = %EndRank
@onready var end_goal: Label = %EndGoal
@onready var end_discovered: Label = %EndDiscovered


func _ready() -> void:
	save = SaveFile.read()
	play_button.pressed.connect(_start)
	replay_button.pressed.connect(_start)
	effects_button.toggled.connect(_on_effects_toggled)
	game.finished.connect(_on_finished)
	effects_button.set_pressed_no_signal(save.effects)
	_show_effects()
	title_best.text = "Meilleur score : %d" % save.best
	title_best.visible = save.best > 0
	end.hide()
	_pose(0.74)
	game.bring_on(game.characters.slice(0, 3))
	print("BOOT_OK")  # exigé par tools/verify.sh


func _start() -> void:
	title.hide()
	end.hide()
	_pose(1.0)
	game.start()


## Écran titre : la troupe est réduite pour tenir à trois sous le titre.
func _pose(size: float) -> void:
	game.cast.scale = Vector2.ONE * size
	game.cast.position = Vector2(Game.DESIGN_SIZE.x / 2.0, Game.FEET_Y) * (1.0 - size)


func _on_effects_toggled(enabled: bool) -> void:
	save.effects = enabled
	SaveFile.write(save)
	_show_effects()


func _show_effects() -> void:
	game.effects_enabled = save.effects
	effects_button.text = "Secousses : %s" % ("oui" if save.effects else "non")


func _on_finished(score: int, discovered: Array[String]) -> void:
	var record: bool = score > save.best
	save.best = maxi(score, save.best)
	for id in discovered:
		if id not in save.discovered:
			save.discovered.append(id)
	SaveFile.write(save)

	var possible := game.discoverable()
	var found := possible.filter(func(id: String) -> bool: return id in save.discovered).size()
	end_score.text = str(score)
	end_best.text = "Nouveau record !" if record else "Meilleur score : %d" % save.best
	end_discovered.text = "Réactions découvertes : %d sur %d" % [found, possible.size()]
	headline.text = game.stats.headline()
	end_rank.text = RoundStats.rank(score)
	var reached := game.stats.goal_reached
	end_goal.visible = not game.stats.goal.is_empty()
	if end_goal.visible:
		end_goal.text = "Défi %s : %s" % ["réussi" if reached else "manqué", game.stats.goal.text]
	photo.visible = game.photo != null
	if photo.visible:
		photo.texture = ImageTexture.create_from_image(game.photo)
	end.show()
	_spin_paper()
	replay_button.disabled = true
	await get_tree().create_timer(REPLAY_GUARD).timeout
	replay_button.disabled = false


## La une arrive en tournant, comme dans les vieux films.
func _spin_paper() -> void:
	paper.pivot_offset = paper.size / 2.0
	paper.scale = Vector2.ONE * 0.1
	paper.rotation = -2.0 * TAU
	var tween := create_tween().set_parallel().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(paper, ^"scale", Vector2.ONE, 0.55)
	tween.tween_property(paper, ^"rotation", -0.02, 0.55)
