extends Node


func has_save() -> bool:
	return not _read_current_save().is_empty()


func save_game(profile: PlayerProfile) -> bool:
	var file: FileAccess = FileAccess.open(Config.SAVE_PATH, FileAccess.WRITE)
	if file == null:
		return false
	var payload: String = JSON.stringify(profile.to_dict(), "	")
	file.store_string(payload)
	file.close()
	return true


func load_game(profile: PlayerProfile) -> bool:
	var data: Dictionary = _read_current_save()
	if data.is_empty():
		return false
	profile.from_dict(data)
	return true


func _read_current_save() -> Dictionary:
	if not FileAccess.file_exists(Config.SAVE_PATH):
		return {}
	var file: FileAccess = FileAccess.open(Config.SAVE_PATH, FileAccess.READ)
	if file == null:
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not (parsed is Dictionary):
		return {}
	var data: Dictionary = parsed
	var version: Variant = data.get("version")
	if (version is int or version is float) and version == Config.SAVE_VERSION:
		return data
	return {}
