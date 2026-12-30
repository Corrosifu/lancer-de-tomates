class_name RoundStats
extends RefCounted
## Compte ce qui se passe dans une manche. Sert au défi et à la une du journal.

const GOALS: Array[Dictionary] = [
	{"text": "8 coups à la tête", "stat": &"heads", "target": 8},
	{"text": "éponge 6 taches", "stat": &"cleaned", "target": 6},
	{"text": "touche avec 5 objets différents", "stat": &"variety", "target": 5},
	{"text": "décroche le réveil du pigeon", "stat": &"pigeons", "target": 1},
	{"text": "2 bombes de farine", "stat": &"bombs", "target": 2},
	{"text": "25 touches", "stat": &"hits", "target": 25},
]
## Score minimal et titre, du plus fort au plus faible.
const RANKS: Array[Array] = [
	[120000, "Légende de la tomate"], [70000, "Terreur du marché"], [35000, "Bras d'or du potager"],
	[12000, "Espoir du compost"], [0, "Main molle"],
]

var hits := 0
var misses := 0
var heads := 0
var cleaned := 0
var pigeons := 0
var bombs := 0
var repelled := 0
var decoys := 0
## Nom affiché -> nombre de touches.
var objects: Dictionary[String, int] = {}
var victims: Dictionary[String, int] = {}
var goal: Dictionary = {}
var goal_reached := false
var variety: int:
	get:
		return objects.size()


func count_hit(victim: String, object: String, head: bool) -> void:
	hits += 1
	heads += int(head)
	objects[object] = objects.get(object, 0) + 1
	victims[victim] = victims.get(victim, 0) + 1


func goal_progress() -> int:
	return 0 if goal.is_empty() else mini(get(goal.stat), goal.target)


## Vrai une seule fois : au moment où le défi est rempli.
func check_goal() -> bool:
	if goal_reached or goal.is_empty() or goal_progress() < goal.target:
		return false
	goal_reached = true
	return true


static func rank(score: int) -> String:
	for step in RANKS:
		if score >= step[0]:
			return step[1]
	return ""


func headline() -> String:
	return headlines().pick_random()


## Titres possibles pour cette manche. Ils parlent des objets et du décor, jamais d'une opinion.
func headlines() -> Array[String]:
	if hits == 0:
		return ["SOIRÉE CALME : LES TOMATES RENTRENT CHEZ ELLES"]
	var victim: String = _most(victims)
	var found: Array[String] = [
		"%s : LE PRESSING AFFICHE COMPLET" % victim.to_upper(),
		"PÉNURIE EN RAYON : « %s » INTROUVABLE" % _most(objects).to_upper(),
	]
	if misses > hits:
		found = ["LE DÉCOR PORTE PLAINTE", "LE PREMIER RANG RÉCLAME DES PARAPLUIES"]
	if heads >= 10:
		found.append("VISER JUSTE : LA TOMATE A UNE IDÉE EN TÊTE")
	if bombs > 0:
		found.append("BROUILLARD DE FARINE : LA MÉTÉO DÉCLINE TOUTE RESPONSABILITÉ")
	if pigeons > 0:
		found.append("UN PIGEON PERD SON RÉVEIL ET RATE SA CORRESPONDANCE")
	if cleaned >= 5:
		found.append("L'ÉPONGE, DÉBORDÉE, DEMANDE DU RENFORT")
	if decoys > 0:
		found.append("UN CARTON BLESSÉ DANS SON AMOUR-PROPRE")
	if repelled >= 3:
		found.append("LES TOMATES REFOULÉES À L'ENTRÉE")
	return found


func _most(counts: Dictionary[String, int]) -> String:
	var best := ""
	for key in counts:
		if best == "" or counts[key] > counts[best]:
			best = key
	return best
