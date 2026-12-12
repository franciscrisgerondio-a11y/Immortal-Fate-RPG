class_name StoryQuestTargets
extends RefCounted


static func room(town_id: String, service: String, label: String = "") -> Dictionary:
	return {"town": town_id, "room": service, "label": service if label.is_empty() else label}


static func site(id: String, label: String, selector: Dictionary = {}) -> Dictionary:
	return {"site": id, "label": label}.merged(selector)


static func current(profile: PlayerProfile) -> Dictionary:
	if not str(profile.campaign.get("result", "")).is_empty():
		return {}
	var count: int = ChapterProgress.completed_quests(profile)
	if count >= 5:
		return {}
	if profile.realm == 0:
		return _opening(profile, count)
	if profile.realm == 8 and count >= 3:
		return _finale(profile, count)
	var plan: Dictionary = StoryRegionalMaps.SITES[profile.realm]
	var id: String = plan["id"]
	if count == 2:
		for index: int in plan["records"].size():
			if not profile.campaign["story_flags"].get(StoryRegionalMaps.evidence_key(profile.realm, index), false):
				return site(id, plan["records"][index][1], {"action": "story_evidence", "field": "index", "value": index})
	return site(id, plan["contacts"][count][0], {"npc": id + ":" + StoryRegionalMaps.STAGES[count]})


static func _opening(profile: PlayerProfile, count: int) -> Dictionary:
	match count:
		0:
			return room(StoryWorldBindings.home(profile), "Pillar Hall", TianxuCast.instructor_name(profile.main_school)).merged({"npc": "service"})
		1:
			return site(StoryWorldBindings.ROAD, "Deng An", {"npc": "c01_deng"})
		2:
			if not profile.campaign["story_flags"].get(StoryWorldBindings.ORDER_FLAG, false):
				return site(StoryWorldBindings.SHELTER, "Evacuation Order", {"action": "story_order"})
			return site(StoryWorldBindings.SHELTER, "Ruan Qinghe", {"npc": "c01_ruan"})
		3:
			return site(StoryWorldBindings.ROAD, "Duan Jinheng", {"npc": "c01_duan"})
		4:
			return site(StoryWorldBindings.SHELTER, "Ruan Qinghe", {"npc": "c01_ruan"})
	return {}


static func _finale(profile: PlayerProfile, count: int) -> Dictionary:
	if count == 4:
		return site(StoryFinalMaps.ENDING, StoryFinalMaps.ending_fixture(profile), {"action": "story_ending"})
	for ward: Array in StoryFinalMaps.WARDS:
		if not profile.campaign["story_flags"].get(StoryFinalMaps.ward_key(ward[0]), false):
			return site(StoryFinalMaps.WARDLINE, "%s’s Witness Ward" % ward[1], {"action": "story_ward", "field": "ward", "value": ward[0]})
	if profile.stage < 2:
		return room(StoryWorldBindings.home(profile), "Meditation Hall")
	if not ChapterProgress.identity_revealed(profile):
		return site(StoryFinalMaps.THRONE, "Authenticated Record", {"action": "story_final"})
	return site(StoryFinalMaps.THRONE, "Ravak", {"npc": "c09_ravak"})
