extends Node

const BOSS_UNLOCKS_PATH: String = "user://boss_unlocks.cfg"


func has_boss_unlock(id: String) -> bool:
	var unlocks: ConfigFile = ConfigFile.new()
	return unlocks.load(BOSS_UNLOCKS_PATH) == OK and bool(unlocks.get_value("victories", id, false))


func record_boss_unlock(id: String) -> void:
	var unlocks: ConfigFile = ConfigFile.new()
	var load_result: Error = unlocks.load(BOSS_UNLOCKS_PATH)
	if load_result != OK and load_result != ERR_FILE_NOT_FOUND:
		push_warning("Could not read boss unlocks.")
		return
	unlocks.set_value("victories", id, true)
	if unlocks.save(BOSS_UNLOCKS_PATH) != OK:
		push_warning("Could not save boss unlocks.")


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
