class_name ChapterProgress
extends RefCounted

const VERSION: int = 1
const COUNT: int = 9
const FINAL_PATHS: Dictionary = {"defy": "Defy", "bind": "Bind", "obey": "Obey"}
const ENDING_TITLES: Dictionary = {
	"defy": "A Heaven Unowned", "bind": "The Last Watch",
	"obey": "The Sovereign's Vessel", "breach": "The Broken Sky",
}
const LEGACY_ENDINGS: Dictionary = {
	"The Sovereign": "defy", "The Last Lantern": "bind", "The Beast Throne": "obey", "Harvested": "breach",
}


static func chapter_id(realm: int) -> String:
	return "c%02d" % (realm + 1)


static func quest_id(realm: int, number: int) -> String:
	return "%s_q%02d" % [chapter_id(realm), number]


static func ending_id(value: String) -> String:
	if ENDING_TITLES.has(value):
		return value
	if LEGACY_ENDINGS.has(value):
		return LEGACY_ENDINGS[value]
	for id: String in ENDING_TITLES:
		if ENDING_TITLES[id] == value:
			return id
	return ""


static func ending_title(value: String) -> String:
	return ENDING_TITLES.get(ending_id(value), value)


static func _new_chapter() -> Dictionary:
	return {"quests": {}, "mission_won": false, "boss_won": false, "complete": false,
		"ascended": false, "legacy_import": false, "identity_revealed": false,
		"choice_scene_done": false, "choice": ""}


# Keep the version-2 save envelope. Only old campaigns without chapter state are
# grandfathered; a realm entry never completes that realm's current chapter.
static func normalize(profile) -> void:
	if not profile.is_campaign():
		return
	for key: String in ["reputation", "visited", "tasks", "clears", "quests", "story_flags", "unlock_cards"]:
		if not profile.campaign.get(key) is Dictionary:
			profile.campaign[key] = {}
	profile.campaign.get_or_add("result", "")
	profile.campaign.get_or_add("path", "")
	var raw: Variant = profile.campaign.get("chapter_state")
	var migrate: bool = not raw is Dictionary or int(raw.get("version", 0)) != VERSION
	var state: Dictionary = {"version": VERSION, "chapters": {}, "scenes": {}, "pending_scene": {},
		"active_attempt": {}, "next_attempt": 1} if migrate else raw
	for key: String in ["chapters", "scenes", "pending_scene", "active_attempt"]:
		if not state.get(key) is Dictionary:
			state[key] = {}
	state["next_attempt"] = maxi(1, int(state.get("next_attempt", 1)))
	profile.campaign["chapter_state"] = state
	var result: String = ending_id(str(profile.campaign.get("result", profile.ending)))
	if result.is_empty():
		result = ending_id(str(profile.ending))
	for realm: int in range(COUNT):
		var id: String = chapter_id(realm)
		var stored: Variant = state["chapters"].get(id)
		var entry: Dictionary = stored if stored is Dictionary else _new_chapter()
		for key: String in _new_chapter():
			entry.get_or_add(key, _new_chapter()[key])
		if not entry["quests"] is Dictionary:
			entry["quests"] = {}
		state["chapters"][id] = entry
		if migrate and realm < profile.realm:
			for number: int in range(1, 6):
				entry["quests"][quest_id(realm, number)] = true
			entry["mission_won"] = true
			entry["boss_won"] = true
			entry["complete"] = true
			entry["ascended"] = realm < 8
			entry["legacy_import"] = true
	if migrate:
		# An old early path selection is not an informed choice in the new finale.
		profile.campaign["path"] = ""
		if result in FINAL_PATHS:
			state["legacy_ending"] = true

	if not result.is_empty():
		profile.campaign["result"] = result
		profile.ending = result
		if result == "defy":
			profile.campaign["sovereign"] = true
		# Old failure text disclosed the identity; do not replay it on load.
		if migrate:
			profile.campaign["ending_text"] = str(ChapterStory.ending(result).get("text", ending_title(result))) if result == "breach" else "Earlier ending preserved · " + ending_title(result)
	var pending: Dictionary = state["pending_scene"]
	if not pending.is_empty() and (int(pending.get("realm", -1)) != profile.realm
		or not _scene_allowed(profile, str(pending.get("id", "")), str(pending.get("purpose", "")))):
		state["pending_scene"] = {}


static func state(profile) -> Dictionary:
	return profile.campaign.get("chapter_state", {})


static func chapter_state(profile, realm: int = -1) -> Dictionary:
	return state(profile).get("chapters", {}).get(chapter_id(profile.realm if realm < 0 else realm), {})


static func completed_quests(profile, realm: int = -1) -> int:
	var index: int = profile.realm if realm < 0 else realm
	var entry: Dictionary = chapter_state(profile, index)
	var completed: Dictionary = entry.get("quests", {})
	var count: int = 0
	for number: int in range(1, 6):
		if completed.get(quest_id(index, number), false) != true:
			break
		count += 1
	return count


static func chapter_completed(profile, realm: int) -> bool:
	var entry: Dictionary = chapter_state(profile, realm)
	return bool(entry.get("complete", false)) and bool(entry.get("boss_won", false)) and completed_quests(profile, realm) == 5


static func identity_revealed(profile) -> bool:
	return bool(chapter_state(profile, 8).get("identity_revealed", false))


static func final_choice(profile) -> String:
	var choice: String = str(chapter_state(profile, 8).get("choice", ""))
	return choice if FINAL_PATHS.has(choice) else ""


static func final_prerequisites(profile) -> bool:
	return profile.realm == 8 and profile.stage == 2 and completed_quests(profile, 8) >= 3


static func pending_scene(profile) -> String:
	return str(state(profile).get("pending_scene", {}).get("id", ""))


static func scene_seen(profile, id: String) -> bool:
	return bool(state(profile).get("scenes", {}).get(id, false))


static func _scene_allowed(profile, id: String, purpose: String) -> bool:
	if ChapterStory.scene(id).is_empty():
		return false
	var realm: int = profile.realm
	if realm < 0 or realm >= COUNT or not str(profile.campaign.get("result", "")).is_empty():
		return purpose == "replay" and scene_seen(profile, id)
	var prefix: String = chapter_id(realm)
	var count: int = completed_quests(profile)
	var entry: Dictionary = chapter_state(profile)
	match purpose:
		"briefing": return id == prefix + "_briefing" and count == 0
		"expedition": return id == prefix + "_expedition" and count == 1 and not bool(entry.get("mission_won", false))
		"testimony": return id == prefix + "_testimony" and count == 2 and bool(entry.get("mission_won", false))
		"challenge": return realm < 8 and id == prefix + "_challenge" and count == 3 and not bool(entry.get("boss_won", false))
		"revelation": return id == "c09_revelation" and final_prerequisites(profile) and count == 3 and not identity_revealed(profile)
		"choice": return id == "c09_choice" and final_prerequisites(profile) and count == 3 and identity_revealed(profile) and not bool(entry.get("choice_scene_done", false))
		"resolution":
			if count != 4 or not bool(entry.get("boss_won", false)):
				return false
			return id == prefix + "_resolution" if realm < 8 else id == str(ChapterStory.ending(final_choice(profile)).get("scene", "c09_resolution"))
		"replay": return scene_seen(profile, id) and (not id.begins_with("c09_") or identity_revealed(profile) or id in ["c09_briefing", "c09_expedition", "c09_testimony"])
	return false


static func request_scene(profile, id: String, purpose: String) -> bool:
	if not pending_scene(profile).is_empty() or not _scene_allowed(profile, id, purpose):
		return false
	state(profile)["pending_scene"] = {"id": id, "realm": profile.realm, "purpose": purpose}
	return true


# Only a matching pending scene can award a quest. Replayed/completed callbacks
# cannot advance the next scene, chapter, or ending.
static func finish_scene(profile, id: String) -> String:
	var pending: Dictionary = state(profile).get("pending_scene", {})
	var purpose: String = str(pending.get("purpose", ""))
	if id != str(pending.get("id", "")) or int(pending.get("realm", -1)) != profile.realm or not _scene_allowed(profile, id, purpose):
		return ""
	var entry: Dictionary = chapter_state(profile)
	state(profile)["pending_scene"] = {}
	state(profile)["scenes"][id] = true
	match purpose:
		"briefing": entry["quests"][quest_id(profile.realm, 1)] = true
		"testimony": entry["quests"][quest_id(profile.realm, 3)] = true
		"revelation": entry["identity_revealed"] = true
		"choice": entry["choice_scene_done"] = true
		"resolution":
			entry["quests"][quest_id(profile.realm, 5)] = true
			entry["complete"] = true
	return purpose


static func choose_final(profile, path: String) -> bool:
	var choice: String = path.to_lower()
	var entry: Dictionary = chapter_state(profile, 8)
	if not FINAL_PATHS.has(choice) or not final_prerequisites(profile) or completed_quests(profile) != 3:
		return false
	if not identity_revealed(profile) or not bool(entry.get("choice_scene_done", false)) or not pending_scene(profile).is_empty():
		return false
	if not final_choice(profile).is_empty() or not str(profile.campaign.get("result", "")).is_empty():
		return false
	entry["choice"] = choice
	profile.campaign["path"] = FINAL_PATHS[choice]
	return true


static func clear_interrupted_attempt(profile) -> void:
	state(profile)["active_attempt"] = {}


static func begin_attempt(profile, kind: String, enemy_id: String) -> Dictionary:
	if not pending_scene(profile).is_empty() or not str(profile.campaign.get("result", "")).is_empty():
		return {}
	if not state(profile).get("active_attempt", {}).is_empty():
		return {}
	var realm: int = profile.realm
	var prefix: String = chapter_id(realm)
	var count: int = completed_quests(profile)
	var valid: bool = false
	match kind:
		"story_mission": valid = count == 1 and scene_seen(profile, prefix + "_expedition") and enemy_id == "story_mission_" + prefix
		"echo": valid = realm < 8 and count == 3 and scene_seen(profile, prefix + "_challenge") and enemy_id == "tribulation_%d" % (realm + 1)
		"final": valid = final_prerequisites(profile) and count == 3 and identity_revealed(profile) and not final_choice(profile).is_empty() and enemy_id == "final_ravak_" + final_choice(profile)
	if not valid:
		return {}
	var serial: int = int(state(profile)["next_attempt"])
	state(profile)["next_attempt"] = serial + 1
	var attempt: Dictionary = {"serial": serial, "realm": realm, "kind": kind, "enemy_id": enemy_id}
	state(profile)["active_attempt"] = attempt.duplicate(true)
	return attempt


static func attempt_matches(profile, attempt: Dictionary, enemy_id: String) -> bool:
	var active: Dictionary = state(profile).get("active_attempt", {})
	if active.is_empty() or attempt.is_empty() or int(active.get("realm", -1)) != profile.realm:
		return false
	for key: String in ["serial", "realm", "kind", "enemy_id"]:
		if active.get(key) != attempt.get(key):
			return false
	return enemy_id == str(active.get("enemy_id", ""))


static func advance_final_phase(profile, attempt: Dictionary) -> Dictionary:
	if not attempt_matches(profile, attempt, "final_ravak_defy") or final_choice(profile) != "defy":
		return {}
	var next: Dictionary = attempt.duplicate(true)
	next["enemy_id"] = "final_ravak_defy_phase_2"
	state(profile)["active_attempt"] = next.duplicate(true)
	return next


static func finish_attempt(profile, attempt: Dictionary, enemy_id: String, won: bool) -> bool:
	if not attempt_matches(profile, attempt, enemy_id):
		return false
	var kind: String = str(attempt["kind"])
	if won and kind == "final" and final_choice(profile) == "defy" and enemy_id != "final_ravak_defy_phase_2":
		return false
	state(profile)["active_attempt"] = {}
	if not won:
		return true
	var entry: Dictionary = chapter_state(profile)
	if kind == "story_mission":
		entry["mission_won"] = true
		entry["quests"][quest_id(profile.realm, 2)] = true
	elif kind in ["echo", "final"]:
		entry["boss_won"] = true
		entry["quests"][quest_id(profile.realm, 4)] = true
	return true


static func can_ascend(profile) -> bool:
	return profile.realm >= 0 and profile.realm < 8 and chapter_completed(profile, profile.realm) and not bool(chapter_state(profile).get("ascended", false))


static func mark_ascended(profile) -> bool:
	if not can_ascend(profile):
		return false
	chapter_state(profile)["ascended"] = true
	return true
