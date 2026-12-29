class_name SaveFile
## Meilleur score, réactions découvertes et option d'effets, en JSON local.

static var path := "user://sauvegarde.json"


static func read() -> Dictionary:
	var clean := {"best": 0, "discovered": [], "effects": true}
	if not FileAccess.file_exists(path):
		return clean
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK or json.data is not Dictionary:
		return clean  # fichier abîmé : on repart de zéro au lieu de planter
	var raw: Dictionary = json.data
	if raw.get("best") is float:
		clean.best = maxi(int(raw.best), 0)
	if raw.get("discovered") is Array:
		clean.discovered = raw.discovered.filter(func(id: Variant) -> bool: return id is String)
	if raw.get("effects") is bool:
		clean.effects = raw.effects
	return clean


static func write(content: Dictionary) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_warning("Sauvegarde impossible : %s" % error_string(FileAccess.get_open_error()))
		return
	file.store_string(JSON.stringify(content))
