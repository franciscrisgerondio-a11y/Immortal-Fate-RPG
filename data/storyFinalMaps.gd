class_name StoryFinalMaps
extends RefCounted

const WARDLINE: String = "story_c09_wardline"
const THRONE: String = "story_c09_throne"
const ENDING: String = "story_c09_ending"
const WARDS: Array = [
	["ruan", "Ruan Qinghe", Vector2i(18, 7), Vector2i(17, 6), "Ruan confirms the relief lists and the names of the living."],
	["deng", "Deng An", Vector2i(24, 7), Vector2i(25, 7), "Deng confirms the road and the witness route back."],
	["ji", "Ji Mengyi", Vector2i(20, 14), Vector2i(19, 14), "Ji confirms the medical shelter and reserve supplies."],
	["nhalira", "Nhalira", Vector2i(26, 14), Vector2i(27, 14), "Nhalira confirms the neutral crossing and the clans’ support."],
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


static func objective(profile: PlayerProfile, count: int) -> String:
	if count >= 4:
		return "Follow the path at the far end of the Throne chamber to settle your chosen oath."
	if confirmed_wards(profile) < WARDS.size():
		return "Confirm the four witness wards at the Outer Witness Line before approaching the Throne."
	if profile.stage < 2:
		return "Reach Ascension Late. The confirmed wards will keep the Throne approach ready."
	if not ChapterProgress.identity_revealed(profile):
		return "Cross the Throne threshold and examine the authenticated record."
	if ChapterProgress.final_choice(profile).is_empty():
		return "Hear the witnesses and choose your oath in the Throne chamber."
	return "Confront Ravak under the oath you chose."


static func add_wardline(map: MapDef, grid: Array[PackedStringArray], profile: PlayerProfile) -> void:
	for ward: Array in WARDS:
		var tile: Vector2i = ward[2]
		var writer: Vector2i = ward[3]
		var secured: bool = profile.campaign["story_flags"].get(ward_key(ward[0]), false)
		var name_text: String = "%s’s Witness Ward" % ward[1]
		TianxuDistricts.fixture(map, grid, tile, "lantern_tower_lit" if secured else "lantern_tower_unlit",
			name_text, ward[4], "story_ward")
		map.interactables[tile]["ward"] = ward[0]
		var actor: Dictionary = TianxuMaps._npc(map.id + ":" + str(ward[0]), ward[1], writer, "")
		actor["dialogue"] = [ward[4] if secured else "Inspect my ward to confirm this part of the witness line."]
		map.npcs.append(actor)
	TianxuMaps._door(map, grid, Vector2i(29, 9), THRONE, "arrival")
	map.spawns["throne_return"] = Vector2i(28, 9)


static func build(id: String, profile: PlayerProfile) -> MapDef:
	return _ending(profile) if id == ENDING else _throne(profile)


static func _throne(profile: PlayerProfile) -> MapDef:
	var map: MapDef = MapDef.new()
	map.id = THRONE
	map.display_name = "Throne Threshold"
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
			"The witnesses are ready to hear the authenticated source record.", "story_final")
	map.rows = MapBuilder.to_rows(grid)
	return map


static func _ending(profile: PlayerProfile) -> MapDef:
	var path: String = ChapterProgress.final_choice(profile)
	var map: MapDef = MapDef.new()
	map.id = ENDING
	map.display_name = ChapterProgress.ending_title(path)
	map.biome = profile.main_school if path == "defy" else ("thunder" if path == "bind" else "maw_throne")
	var grid: Array[PackedStringArray] = MapBuilder.blank(Vector2i(22, 16), ".")
	MapBuilder.outline_rect(grid, Rect2i(0, 0, 22, 16), "#")
	MapBuilder.fill_rect(grid, Rect2i(9, 4, 4, 11), ":")
	map.spawns["arrival"] = Vector2i(10, 14)
	if path == "defy":
		TianxuMaps._door(map, grid, Vector2i(10, 15), StoryWorldBindings.home(profile), WARDLINE + "_return")
		TianxuDistricts.fixture(map, grid, Vector2i(6, 6), "tree_blossom")
		TianxuDistricts.fixture(map, grid, Vector2i(15, 6), "healing_spring")
		TianxuDistricts.fixture(map, grid, Vector2i(10, 5), "notice_board", "Homecoming", "The relief road leads home. Your companions are waiting in the garden.", "story_ending")
		_epilogue_guest(map, "Ruan Qinghe", Vector2i(7, 8), "The road belongs to the people who kept it open.")
		_epilogue_guest(map, "Xu Yunniang", Vector2i(14, 8), "Xiaoman kept a place for you.")
	elif path == "bind":
		TianxuMaps._door(map, grid, Vector2i(10, 15), THRONE, "ending_return")
		MapBuilder.fill_rect(grid, Rect2i(1, 3, 6, 8), "~")
		MapBuilder.fill_rect(grid, Rect2i(15, 3, 6, 8), "~")
		TianxuDistricts.fixture(map, grid, Vector2i(7, 5), "lantern_tower_lit")
		TianxuDistricts.fixture(map, grid, Vector2i(14, 5), "lantern_tower_lit")
		TianxuDistricts.fixture(map, grid, Vector2i(10, 5), "stone_stele", "Seal Watch", "Your companions have come to witness the binding.", "story_ending")
		_epilogue_guest(map, "Deng An", Vector2i(8, 9), "We will keep the road to the watch open.")
	else:
		TianxuMaps._door(map, grid, Vector2i(10, 15), THRONE, "ending_return")
		MapBuilder.fill_rect(grid, Rect2i(1, 2, 5, 12), "#")
		MapBuilder.fill_rect(grid, Rect2i(16, 2, 5, 12), "#")
		TianxuDistricts.fixture(map, grid, Vector2i(10, 5), "rift_gate_glowing", "Protected Retreat", "The last relief party has crossed. The passage is safe behind them.", "story_ending")
		_epilogue_guest(map, "Ji Mengyi", Vector2i(8, 9), "The last family is safely through.")
	map.rows = MapBuilder.to_rows(grid)
	return map


static func _epilogue_guest(map: MapDef, name_text: String, tile: Vector2i, line: String) -> void:
	var actor: Dictionary = TianxuMaps._npc(map.id + ":" + name_text, name_text, tile, "")
	actor["dialogue"] = [line]
	map.npcs.append(actor)
