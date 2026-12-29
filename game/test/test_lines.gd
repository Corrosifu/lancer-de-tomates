extends GutTest


func test_lines_have_text_and_trigger() -> void:
	var lines: Array = JSON.parse_string(FileAccess.get_file_as_string("res://data/lines.json"))
	assert_gt(lines.size(), 0)
	for line: Dictionary in lines:
		assert_ne(line.texte, "", line.id)
		assert_ne(line.declencheur, "", line.id)
