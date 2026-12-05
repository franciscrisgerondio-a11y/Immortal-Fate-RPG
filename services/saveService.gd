extends Node


func has_save() -> bool:
	return FileAccess.file_exists(Config.SAVE_PATH)


func save_game(profile: PlayerProfile) -> bool:
	var file: FileAccess = FileAccess.open(Config.SAVE_PATH, FileAccess.WRITE)
	if file == null:
		return false
	var payload: String = JSON.stringify(profile.to_dict(), "	")
	file.store_string(payload)
	file.close()
	return true


func load_game(profile: PlayerProfile) -> bool:
	if not has_save():
		return false
	var file: FileAccess = FileAccess.open(Config.SAVE_PATH, FileAccess.READ)
	if file == null:
		return false
	var text: String = file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(text)
	if not (parsed is Dictionary):
		return false
	var data: Dictionary = parsed
	if int(data.get("version", 0)) != Config.SAVE_VERSION:
		return false
	profile.from_dict(data)
	return true
