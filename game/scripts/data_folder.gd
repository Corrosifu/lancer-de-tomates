class_name DataFolder
## Le jeu lit les fichiers présents dans un dossier : supprimer un .tres suffit à retirer son contenu.


static func load_all(path: String) -> Array[Resource]:
	var found: Array[Resource] = []
	var files := Array(ResourceLoader.list_directory(path))
	files.sort()
	for file: String in files:
		if file.get_extension() == "tres":
			found.append(load(path.path_join(file)))
	return found
