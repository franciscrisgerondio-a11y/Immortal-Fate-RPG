extends SceneTree

const Tournament = preload("res://ai/tournament.gd")


func _init() -> void:
	var panel: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(OS.get_cmdline_user_args()[0]))
	var results := {}
	for key: String in panel:
		var row: Dictionary = panel[key]
		for entry: Dictionary in row.validation:
			entry.score = Tournament.fitness(entry, false)
		var baseline: Dictionary = row.validation[0]
		var index := Tournament.select_finalist(row.validation.slice(1), baseline, false)
		row.selected = row.names[index + 1]
		for entry: Dictionary in row.get("test", []):
			entry.score = Tournament.fitness(entry, false)
		results[key] = row
	print("PLAYTEST ", JSON.stringify(results, "", true, true))
	quit()
