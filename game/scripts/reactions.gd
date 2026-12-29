class_name Reactions
extends RefCounted
## Seul endroit qui choisit une réaction : la réplique (duo, puis objet, puis impact) et la variante de bruitage.

const LINES_PATH := "res://data/lines.json"
const NONE := -1

var _lines: Array[Dictionary] = []
var _delay: float
var _last_line := ""
var _last_line_time := -INF
var _last_sound: AudioStream


func _init(min_delay: float) -> void:
	_delay = min_delay
	_lines.assign(JSON.parse_string(FileAccess.get_file_as_string(LINES_PATH)))


## Temps restant avant de pouvoir parler de nouveau.
func wait_left(now: float) -> float:
	return maxf(_last_line_time + _delay - now, 0.0)


## Rend une réplique, ou un dictionnaire vide : dans ce cas le bruitage suffit.
func pick_line(victim: StringName, object: StringName, on_screen: Array[StringName], now: float) -> Dictionary:
	if wait_left(now) > 0.0:
		return {}
	var best: Array[Dictionary] = []
	var best_rank := NONE
	for line in _lines:
		if line.personnage != String(victim) or line.id == _last_line:
			continue
		var rank := _rank(line.declencheur, object, on_screen)
		if rank > best_rank:
			best_rank = rank
			best.clear()
		if rank == best_rank and rank != NONE:
			best.append(line)
	return _say(best, now)


func pick_combo_line(now: float) -> Dictionary:
	if wait_left(now) > 0.0:
		return {}
	return _say(_lines.filter(func(line: Dictionary) -> bool: return line.declencheur == "combo_max"), now)


## Jamais deux fois le même son à la suite.
func pick_sound(sounds: Array[AudioStream]) -> AudioStream:
	var choices := sounds.filter(func(sound: AudioStream) -> bool: return sound != _last_sound)
	if choices.is_empty():
		return null
	_last_sound = choices.pick_random()
	return _last_sound


## Groupes à réunir à l'écran pour qu'une réplique de duo puisse sortir.
func duos(available: Array[StringName]) -> Array[Array]:
	var found: Array[Array] = []
	for line in _lines:
		if line.declencheur.begins_with("duo:"):
			var group: Array[StringName] = [StringName(line.personnage)]
			group.append_array(_partners(line.declencheur))
			if group.all(func(id: StringName) -> bool: return id in available):
				found.append(group)
	return found


## Répliques que l'on peut vraiment découvrir avec ces personnages et ces objets.
func discoverable(characters: Array[StringName], objects: Array[StringName]) -> Array[String]:
	var ids: Array[String] = []
	for line in _lines:
		var reachable := StringName(line.personnage) in characters and objects.any(
			func(object: StringName) -> bool: return _rank(line.declencheur, object, characters) != NONE)
		if reachable or line.declencheur == "combo_max":
			ids.append(line.id)
	return ids


func _say(choices: Array[Dictionary], now: float) -> Dictionary:
	if choices.is_empty():
		return {}
	var line: Dictionary = choices.pick_random()
	_last_line = line.id
	_last_line_time = now
	return line


func _rank(trigger: String, object: StringName, on_screen: Array[StringName]) -> int:
	if trigger.begins_with("duo:"):
		return 2 if _partners(trigger).all(func(id: StringName) -> bool: return id in on_screen) else NONE
	if trigger == "objet:" + object:
		return 1
	return 0 if trigger == "impact" else NONE


func _partners(trigger: String) -> Array[StringName]:
	var ids: Array[StringName] = []
	for id in trigger.trim_prefix("duo:").split("+"):
		ids.append(StringName(id))
	return ids
