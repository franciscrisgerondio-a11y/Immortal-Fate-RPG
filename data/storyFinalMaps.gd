class_name StoryFinalMaps
extends RefCounted

const WARDLINE: String = "story_c09_wardline"
const OUTER_SEAL := Vector2i(8, 7)
const THRONE: String = "story_c09_throne"
const THRONE_NAME: String = "Throne Threshold"
const ENDING: String = "story_c09_ending"
const ENDING_FIXTURES: Dictionary = {"defy": "Homecoming", "bind": "Seal Watch", "obey": "Protected Retreat"}
const WARDS: Array = [
	["ruan", "Ruan Qinghe", Vector2i(18, 7), Vector2i(17, 6), "I left four beds clear at the shelter. Tell me if I need to make up another.", "This one's mine. Check the mark by the relief list."],
	["deng", "Deng An", Vector2i(24, 7), Vector2i(25, 7), "I walked the covered way. The rope's fixed across to the far bank.", "Check this tower against the retreat route. I've put a mark where the rope ends."],
	["ji", "Ji Mengyi", Vector2i(20, 14), Vector2i(19, 14), "Water and clean cloth are at the last shelter. Anyone who can't hold the rope goes in the first cart.", "My mark's beside the shelter inventory. Check it before you go."],
	["nhalira", "Nhalira", Vector2i(26, 14), Vector2i(27, 14), "The clans hold the far bank. Tell the last bearer to call before coming off the rope.", "Find my seal where the covered way meets the crossing. This tower has the same one."],
]


static func ward_key(id: String) -> String:
	return "c09_ward_" + id


static func confirmed_wards(profile: PlayerProfile) -> int:
	var confirmed: int = 0
	for ward: Array in WARDS:
		if profile.campaign["story_flags"].get(ward_key(ward[0]), false):
			confirmed += 1
	return confirmed


static func can_confirm(profile: PlayerProfile, id: String) -> bool:
	if profile.realm != 8 or ChapterProgress.completed_quests(profile) not in [3, 4]:
		return false
	for ward: Array in WARDS:
		if ward[0] == id:
			return true
	return false


static func can_enter(profile: PlayerProfile, id: String) -> bool:
	if id == ENDING:
		return profile.realm == 8 and ChapterProgress.completed_quests(profile) >= 4 and not ChapterProgress.final_choice(profile).is_empty()
	if id == THRONE:
		return ChapterProgress.final_prerequisites(profile) and confirmed_wards(profile) == WARDS.size()
	return false


static func ending_fixture(profile: PlayerProfile) -> String:
	return ENDING_FIXTURES.get(ChapterProgress.final_choice(profile), "oath marker")


static func objective(profile: PlayerProfile, count: int) -> String:
	if count >= 4:
		return "Take the north passage from the Throne Threshold and interact with %s." % ending_fixture(profile)
	var confirmed: int = confirmed_wards(profile)
	if confirmed < WARDS.size():
		return "Inspect the four Witness Ward towers beyond the checkpoint at the Outer Witness Line (%d/%d confirmed)." % [confirmed, WARDS.size()]
	if profile.stage < 2:
		return "Reach Ascension Late through the Meditation Hall. Your ward confirmations are saved."
	if not ChapterProgress.identity_revealed(profile):
		return "Take the east passage from the Outer Witness Line. Examine the Authenticated Record at the Throne Threshold."
	if ChapterProgress.final_choice(profile).is_empty():
		return "Speak to Ravak at the Throne Threshold and choose your oath after hearing the witnesses."
	return "Confront Ravak at the Throne Threshold."


static func add_wardline(map: MapDef, grid: Array[PackedStringArray], profile: PlayerProfile) -> void:
	var withdrawn := ChapterProgress.completed_quests(profile, 8) >= 4
	for ward: Array in WARDS:
		var tile: Vector2i = ward[2]
		var writer: Vector2i = ward[3]
		var secured: bool = profile.campaign["story_flags"].get(ward_key(ward[0]), false)
		var name_text: String = "%s’s Witness Ward" % ward[1]
		if withdrawn:
			TianxuDistricts.fixture(map, grid, tile, "lantern_tower_lit", name_text,
				"The bearer has crossed to safety. The ward remains anchored here.")
			continue
		TianxuDistricts.fixture(map, grid, tile, "lantern_tower_lit" if secured else "lantern_tower_unlit",
			name_text, ward[4], "story_ward")
		map.interactables[tile]["ward"] = ward[0]
		var actor: Dictionary = TianxuMaps._npc(map.id + ":" + str(ward[0]), ward[1], writer, "")
		actor["dialogue"] = [ward[4] if secured else ward[5]]
		map.npcs.append(actor)
	TianxuMaps._door(map, grid, Vector2i(29, 9), THRONE, "arrival")
	map.spawns["throne_return"] = Vector2i(28, 9)


static func build(id: String, profile: PlayerProfile, host_room: String) -> MapDef:
	return _ending(profile, host_room) if id == ENDING else _throne(profile)


static func _throne(profile: PlayerProfile) -> MapDef:
	var map: MapDef = MapDef.new()
	map.id = THRONE
	map.display_name = THRONE_NAME
	map.biome = "maw_throne"
	var grid: Array[PackedStringArray] = MapBuilder.blank(Vector2i(25, 18), "#")
	MapBuilder.fill_rect(grid, Rect2i(7, 2, 11, 15), ".")
	MapBuilder.fill_rect(grid, Rect2i(3, 3, 19, 8), ".")
	MapBuilder.fill_rect(grid, Rect2i(10, 2, 5, 15), ":")
	TianxuMaps._door(map, grid, Vector2i(12, 17), WARDLINE, "throne_return")
	map.spawns["arrival"] = Vector2i(12, 16)
	TianxuDistricts.fixture(map, grid, Vector2i(8, 12), "lantern_tower_lit")
	TianxuDistricts.fixture(map, grid, Vector2i(16, 12), "lantern_tower_lit")
	TianxuDistricts.fixture(map, grid, Vector2i(5, 6), "stone_stele")
	TianxuDistricts.fixture(map, grid, Vector2i(19, 6), "stone_stele")
	var count: int = ChapterProgress.completed_quests(profile, 8)
	if count >= 4:
		TianxuMaps._door(map, grid, Vector2i(12, 1), ENDING, "arrival")
		map.spawns["ending_return"] = Vector2i(12, 2)
		TianxuDistricts.fixture(map, grid, Vector2i(10, 3), "altar", "Oath Passage", "The confrontation is over. Follow the passage to the oath’s witnesses.")
	elif ChapterProgress.identity_revealed(profile):
		var ravak: Dictionary = TianxuMaps._npc("c09_ravak", ChapterStory.boss_name(8), Vector2i(12, 5), "story_final")
		ravak["asset_id"] = "ravak"
		map.npcs.append(ravak)
	else:
		TianxuDistricts.fixture(map, grid, Vector2i(12, 6), "scroll_pedestal", "Authenticated Record",
			"The twelve marks agree. Examine the record to see what happened when the Seal was made.", "story_final")
	map.rows = MapBuilder.to_rows(grid)
	return map


static func _ending(profile: PlayerProfile, host_room: String) -> MapDef:
	var path: String = ChapterProgress.final_choice(profile)
	var fixture := ending_fixture(profile)
	var map: MapDef = MapDef.new()
	map.id = ENDING
	map.display_name = ChapterProgress.ending_title(path)
	map.biome = profile.main_school if path == "defy" else ("thunder" if path == "bind" else "maw_throne")
	var grid: Array[PackedStringArray] = MapBuilder.blank(Vector2i(22, 16), ".")
	MapBuilder.outline_rect(grid, Rect2i(0, 0, 22, 16), "#")
	MapBuilder.fill_rect(grid, Rect2i(9, 4, 4, 11), ":")
	map.spawns["arrival"] = Vector2i(10, 14)
	if path == "defy":
		TianxuMaps._door(map, grid, Vector2i(10, 15), host_room, WARDLINE + "_return", "Back to Pillar Hall")
		TianxuDistricts.fixture(map, grid, Vector2i(6, 6), "tree_blossom")
		TianxuDistricts.fixture(map, grid, Vector2i(15, 6), "healing_spring")
		if ChapterProgress.chapter_completed(profile, 8):
			TianxuDistricts.fixture(map, grid, Vector2i(10, 5), "notice_board", fixture,
				"The crossing is open. Every emergency order needs two signatures, even one signed by a Sovereign.")
		else:
			TianxuDistricts.fixture(map, grid, Vector2i(10, 5), "notice_board", fixture, "The relief road leads home. Your companions are waiting in the garden.", "story_ending")
		_epilogue_guest(map, "Ruan Qinghe", Vector2i(7, 8), "The road belongs to the people who kept it open.")
		_epilogue_guest(map, "Xu Yunniang", Vector2i(14, 8), "Xiaoman kept a place for you.")
	elif path == "bind":
		TianxuMaps._door(map, grid, Vector2i(10, 15), THRONE, "ending_return")
		MapBuilder.fill_rect(grid, Rect2i(1, 3, 6, 8), "~")
		MapBuilder.fill_rect(grid, Rect2i(15, 3, 6, 8), "~")
		TianxuDistricts.fixture(map, grid, Vector2i(7, 5), "lantern_tower_lit")
		TianxuDistricts.fixture(map, grid, Vector2i(14, 5), "lantern_tower_lit")
		TianxuDistricts.fixture(map, grid, Vector2i(10, 5), "stone_stele", fixture, "Your companions have come to witness the binding.", "story_ending")
		_epilogue_guest(map, "Deng An", Vector2i(8, 9), "We will keep the road to the watch open.")
	else:
		TianxuMaps._door(map, grid, Vector2i(10, 15), THRONE, "ending_return")
		MapBuilder.fill_rect(grid, Rect2i(1, 2, 5, 12), "#")
		MapBuilder.fill_rect(grid, Rect2i(16, 2, 5, 12), "#")
		TianxuDistricts.fixture(map, grid, Vector2i(10, 5), "rift_gate_glowing", fixture, "The last relief party has crossed. The passage is safe behind them.", "story_ending")
		_epilogue_guest(map, "Ji Mengyi", Vector2i(8, 9), "The last family is safely through.")
	map.rows = MapBuilder.to_rows(grid)
	return map


static func _epilogue_guest(map: MapDef, name_text: String, tile: Vector2i, line: String) -> void:
	var actor: Dictionary = TianxuMaps._npc(map.id + ":" + name_text, name_text, tile, "")
	actor["dialogue"] = [line]
	map.npcs.append(actor)
