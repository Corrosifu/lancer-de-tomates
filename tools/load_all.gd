extends SceneTree
# Charge chaque script et chaque scène du jeu : --import ne signale pas un script cassé (constaté en 4.7.2).

func _initialize() -> void:
	var count := 0
	var failed := 0
	var stack: Array[String] = ["res://"]
	while not stack.is_empty():
		var dir: String = stack.pop_back()
		for sub in DirAccess.get_directories_at(dir):
			if sub != "addons" and not sub.begins_with("."):
				stack.append(dir.path_join(sub))
		for file in DirAccess.get_files_at(dir):
			if file.get_extension() in ["gd", "tscn", "tres"]:
				count += 1
				var res := load(dir.path_join(file))
				if res == null or (res is GDScript and not res.can_instantiate() and not res.is_abstract()):
					failed += 1
					print("LOAD_FAIL ", dir.path_join(file))
	print("LOAD_DONE count=%d failed=%d" % [count, failed])
	quit(1 if failed > 0 or count == 0 else 0)
