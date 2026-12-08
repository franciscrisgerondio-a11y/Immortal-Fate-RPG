extends Node

const BOSS_UNLOCKS_PATH: String = "user://boss_unlocks.cfg"


func has_boss_unlock(id: String) -> bool:
	var unlocks: ConfigFile = ConfigFile.new()
	if unlocks.load(BOSS_UNLOCKS_PATH) != OK:
		return false
	for key: String in _boss_unlock_keys(id):
		if bool(unlocks.get_value("victories", key, false)):
			return true
	return false


func record_boss_unlock(id: String) -> void:
	var canonical: String = ChapterProgress.ending_id(id)
	if canonical not in ChapterProgress.FINAL_PATHS:
		return
	var unlocks: ConfigFile = ConfigFile.new()
	var load_result: Error = unlocks.load(BOSS_UNLOCKS_PATH)
	if load_result != OK and load_result != ERR_FILE_NOT_FOUND:
		push_warning("Could not read boss unlocks.")
		return
	unlocks.set_value("victories", canonical, true)
	if unlocks.save(BOSS_UNLOCKS_PATH) != OK:
		push_warning("Could not save boss unlocks.")


func _boss_unlock_keys(id: String) -> Array[String]:
	var canonical: String = ChapterProgress.ending_id(id)
	var keys: Array[String] = [id]
	if not canonical.is_empty():
		keys.append(canonical)
		keys.append(ChapterProgress.ending_title(canonical))
		for legacy: String in ChapterProgress.LEGACY_ENDINGS:
			if ChapterProgress.LEGACY_ENDINGS[legacy] == canonical:
				keys.append(legacy)
	return keys


func has_save() -> bool:
	return not _read_current_save().is_empty()


func save_game(profile: PlayerProfile) -> bool:
	ChapterProgress.normalize(profile)
	var temporary: String = Config.SAVE_PATH + ".tmp"
	var file: FileAccess = FileAccess.open(temporary, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(profile.to_dict(), "\t"))
	file.flush()
	var write_error: Error = file.get_error()
	file.close()
	var source: String = ProjectSettings.globalize_path(temporary)
	if write_error != OK:
		DirAccess.remove_absolute(source)
		return false
	# Replace only a completely written checkpoint; an interrupted write leaves
	# the previous story save available for Continue / Load Last Save.
	var result: Error = DirAccess.rename_absolute(source, ProjectSettings.globalize_path(Config.SAVE_PATH))
	if result != OK:
		DirAccess.remove_absolute(source)
	return result == OK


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
