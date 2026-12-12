class_name StoryWorldBindings
extends RefCounted

const SHELTER: String = "story_c01_shelter"
const ROAD: String = "story_c01_road"
const ROAD_NAME: String = "Mill Road"
const ORDER_FLAG: String = "c01_evacuation_order_read"
const ROAD_CAPTAIN: String = "Debt Collector's Captain"
const CHAPTER_SITES: Dictionary = {0: [SHELTER, ROAD]}


static func integrated(realm: int) -> bool:
	return CHAPTER_SITES.has(realm) or StoryRegionalMaps.SITES.has(realm)


static func site_realm(id: String) -> int:
	for realm: int in CHAPTER_SITES:
		if id in CHAPTER_SITES[realm]:
			return realm
	if id in [StoryFinalMaps.THRONE, StoryFinalMaps.ENDING]:
		return 8
	return StoryRegionalMaps.realm_for(id)


static func can_enter(profile: PlayerProfile, id: String) -> bool:
	if id in [StoryFinalMaps.THRONE, StoryFinalMaps.ENDING]:
		return StoryFinalMaps.can_enter(profile, id)
	var realm: int = site_realm(id)
	if realm == 0:
		return ChapterProgress.completed_quests(profile, 0) >= 1
	return realm > 0 and profile.realm >= realm


static func home(profile: PlayerProfile) -> String:
	return profile.main_school + "_city"


static func evidence_read(profile: PlayerProfile) -> bool:
	if profile.realm == 0:
		return bool(profile.campaign["story_flags"].get(ORDER_FLAG, false))
	return StoryRegionalMaps.records_read(profile, profile.realm)


# Ask for directions at the host settlement. Resolve from the current chapter
# on every conversation so that a cached town cannot give yesterday's lead.
static func local_news(profile: PlayerProfile, town: String) -> String:
	if not str(profile.campaign.get("result", "")).is_empty():
		return "The crossing is open. Two signatures go on every emergency order now." if profile.campaign.get("sovereign", false) else ""
	if profile.realm == 0 and town == home(profile):
		match ChapterProgress.completed_quests(profile):
			0: return "%s is keeping the Pillar Hall open. Bring the evacuation tally there." % TianxuCast.instructor_name(profile.main_school)
			1: return "Three carts are missing. Take the back door of the Inn to the Relief Shelter, then follow the east road to the mill."
			_: return "The families are safe in the Relief Shelter behind the Inn. The mill crossing is open again."
	if StoryRegionalMaps.SITES.has(profile.realm):
		var site: Dictionary = StoryRegionalMaps.SITES[profile.realm]
		if town == StoryRegionalMaps.town_for(profile, site):
			return "The way to the %s is through the %s." % [site["name"], site["service"]]
	if town == home(profile):
		return "The relief watch keeps the mill crossing open. The shelter is through the Inn."
	return ""


static func battle_location(realm: int, confrontation: bool) -> String:
	if realm == 0:
		return ROAD_NAME + (" · Damaged Gate" if confrontation else " · Barricade")
	if realm == 8 and confrontation:
		return StoryFinalMaps.THRONE_NAME
	var plan: Dictionary = StoryRegionalMaps.SITES[realm]
	return plan["name"] + " · " + str(plan["boss" if confrontation else "mission"]).trim_prefix("the ").capitalize()


static func destination(profile: PlayerProfile) -> String:
	if StoryRegionalMaps.SITES.has(profile.realm):
		return StoryRegionalMaps.objective(profile)
	if profile.realm != 0:
		return ""
	var capital: String = TianxuWorld.settlements()[home(profile)]["name"]
	match ChapterProgress.completed_quests(profile):
		0: return "Speak to %s in %s’s Pillar Hall." % [TianxuCast.instructor_name(profile.main_school), capital]
		1: return "Enter the Inn in %s and use its Relief Shelter door. Follow the Mill Road to Deng An at the barricade." % capital
		2:
			if profile.campaign["story_flags"].get(ORDER_FLAG, false):
				return "Speak to Ruan Qinghe at the Relief Shelter to hear the cart survivors."
			return "Read the Evacuation Order at the Relief Shelter’s west record stand, then speak to Ruan Qinghe."
		3: return "Cross the mill bridge and challenge Duan Jinheng at the damaged gate."
		4: return "Return to Ruan Qinghe at the Relief Shelter to hear Duan’s statement."
	return ""


static func host_site(id: String, profile: PlayerProfile) -> Dictionary:
	if id in [SHELTER, ROAD]:
		return {"id": SHELTER, "town": home(profile), "service": "Inn", "name": "Relief Shelter"}
	if id in [StoryFinalMaps.THRONE, StoryFinalMaps.ENDING]:
		id = StoryFinalMaps.WARDLINE
	var realm: int = StoryRegionalMaps.realm_for(id)
	if realm < 0:
		return {}
	var plan: Dictionary = StoryRegionalMaps.SITES[realm]
	return {"id": id, "town": StoryRegionalMaps.town_for(profile, plan), "service": plan["service"], "name": plan["name"]}


static func add_room_passages(map: MapDef, town: String, grid: Array[PackedStringArray], profile: PlayerProfile) -> void:
	if profile == null:
		return
	var sites: Array[String] = [SHELTER]
	for plan: Dictionary in StoryRegionalMaps.SITES.values():
		sites.append(plan["id"])
	var doorway_index: int = 0
	for id: String in sites:
		var host: Dictionary = host_site(id, profile)
		if host["town"] != town or host["service"] != map.display_name:
			continue
		var door := Vector2i(floori(grid[0].size() * 0.5) + (-4 if doorway_index == 0 else 4), 1)
		doorway_index += 1
		TianxuMaps._door(map, grid, door, id, "arrival", host["name"])
		map.props.append({"asset": "paifang_frontal", "tile": door, "width": 22.0})
		map.spawns[id + "_return"] = door + Vector2i.DOWN


static func build(id: String, profile: PlayerProfile, host_room: String) -> MapDef:
	match id:
		SHELTER: return _shelter(profile, host_room)
		ROAD: return _road(profile)
		StoryFinalMaps.THRONE, StoryFinalMaps.ENDING: return StoryFinalMaps.build(id, profile, host_room)
	return StoryRegionalMaps.build(site_realm(id), profile, host_room)


static func _shelter(profile: PlayerProfile, host_room: String) -> MapDef:
	var map: MapDef = MapDef.new()
	map.id = SHELTER
	map.display_name = "Relief Shelter"
	map.biome = profile.main_school
	map.fixed_geography = true
	var size := Vector2i(24, 17)
	var grid: Array[PackedStringArray] = MapBuilder.blank(size, ".")
	MapBuilder.outline_rect(grid, Rect2i(Vector2i.ZERO, size), "#")
	MapBuilder.fill_rect(grid, Rect2i(10, 2, 3, 14), ":")
	MapBuilder.fill_rect(grid, Rect2i(3, 7, 20, 3), ":")
	MapBuilder.fill_rect(grid, Rect2i(3, 3, 5, 4), "=")
	MapBuilder.fill_rect(grid, Rect2i(15, 3, 6, 4), "=")
	TianxuMaps._door(map, grid, Vector2i(11, 16), host_room, SHELTER + "_return", "Back to the Inn")
	TianxuMaps._door(map, grid, Vector2i(23, 8), ROAD, "arrival", ROAD_NAME)
	map.spawns = {"arrival": Vector2i(11, 15), "road_return": Vector2i(22, 8)}
	_fixture(map, grid, Vector2i(4, 3), "market_stall")
	_fixture(map, grid, Vector2i(18, 3), "market_stall")
	_fixture(map, grid, Vector2i(5, 12), "campfire_lit")
	_fixture(map, grid, Vector2i(20, 12), "well_courtyard")
	_fixture(map, grid, Vector2i(8, 14), "bamboo_signpost", "Shelter Directions", "South to the Inn. East to the mill and the damaged gate.")
	var count: int = ChapterProgress.completed_quests(profile, 0)
	if count >= 5:
		_npc(map, "c01_steward", "Shelter Steward", Vector2i(8, 8),
			"All three carts made it. We keep Duan’s signed order here so every family can read it.", "", "inn_keeper")
	else:
		var ruan_line: String = "Deng is waiting at the barricade. Take the east road to reach him."
		if count >= 2:
			ruan_line = "The carts are here. The testimony and Duan’s signed order are both in our keeping."
		_npc(map, "c01_ruan", "Ruan Qinghe", Vector2i(8, 8), ruan_line, "story_contact")
		_npc(map, "c01_ji", "Ji Mengyi", Vector2i(15, 5), "Put your spare blankets in the bay by the entrance. I need to keep this aisle clear.")
	if count >= 2:
		_fixture(map, grid, Vector2i(6, 6), "scroll_pedestal", "Evacuation Order", "Hold everyone on the east road until Captain Duan signs their release. A second sheet in the fold promises to cancel his family’s debt.", "story_order")
		_fixture(map, grid, Vector2i(7, 12), "crate_open")
		_npc(map, "c01_survivor_shelter", "Rescued Cart Driver", Vector2i(17, 11), "I knew Deng’s voice from the mill. I got the ox to stand when I heard him call.", "", "farmer")
	if count >= 2 and count < 5:
		_npc(map, "c01_xu_shelter", "Xu Yunniang", Vector2i(5, 5), "Xiaoman is asleep. She kept asking whether the rope was still there.")
		var deng_line: String = "The order we recovered is inside the shelter. Ruan has been keeping it for the witnesses."
		if count >= 4:
			deng_line = "Duan surrendered his ward key and gave us a sealed order for the registry."
		_npc(map, "c01_deng_shelter", "Deng An", Vector2i(12, 10), deng_line)
	if count == 4:
		_npc(map, "c01_duan_custody", "Duan Jinheng", Vector2i(18, 6), "I'll give my statement when Deng calls me.", "", "echo_hollow_disciple")
	map.rows = MapBuilder.to_rows(grid)
	return map


static func _road(profile: PlayerProfile) -> MapDef:
	var map: MapDef = MapDef.new()
	map.id = ROAD
	map.display_name = ROAD_NAME
	map.biome = profile.main_school
	map.fixed_geography = true
	var size := Vector2i(28, 19)
	var grid: Array[PackedStringArray] = MapBuilder.blank(size, ".")
	MapBuilder.outline_rect(grid, Rect2i(Vector2i.ZERO, size), "#")
	MapBuilder.fill_rect(grid, Rect2i(1, 2, 7, 5), "F")
	MapBuilder.fill_rect(grid, Rect2i(1, 13, 11, 4), "F")
	MapBuilder.fill_rect(grid, Rect2i(15, 1, 2, 17), "~")
	MapBuilder.fill_rect(grid, Rect2i(1, 9, 14, 3), ":")
	MapBuilder.fill_rect(grid, Rect2i(15, 9, 2, 3), "=")
	MapBuilder.fill_rect(grid, Rect2i(17, 9, 9, 3), ":")
	MapBuilder.fill_rect(grid, Rect2i(23, 4, 3, 6), ":")
	TianxuMaps._door(map, grid, Vector2i(0, 10), SHELTER, "road_return", "Relief Shelter")
	map.spawns["arrival"] = Vector2i(1, 10)
	_fixture(map, grid, Vector2i(5, 7), "bamboo_signpost", "Mill Road", "West to the Relief Shelter. The damaged ward gate is past the mill crossing.")
	_fixture(map, grid, Vector2i(3, 4), "tree_pine")
	_fixture(map, grid, Vector2i(9, 15), "tree_pine")
	_fixture(map, grid, Vector2i(24, 2), "paifang_frontal")
	var count: int = ChapterProgress.completed_quests(profile, 0)
	if count < 2:
		for y: int in range(9, 12):
			_fixture(map, grid, Vector2i(14, y), "world_vault_fence")
		_npc(map, "c01_deng", "Deng An", Vector2i(12, 9), "The carts are trapped on the far side.", "story_contact")
		_npc(map, "c01_captain", ROAD_CAPTAIN, Vector2i(18, 9), "Nobody leaves until Captain Duan signs their release.", "", "city_guard")
		_npc(map, "c01_xu_road", "Xu Yunniang", Vector2i(20, 10), "My daughter is in the cart. Please tell us where it is safe to go.")
		_fixture(map, grid, Vector2i(20, 8), "crate_intact")
	else:
		_npc(map, "c01_road_watch", "Relief Watch", Vector2i(13, 9), "The bridge is clear. The rescued families are at the shelter.", "", "city_guard")
	if count >= 2 and count < 4:
		_npc(map, "c01_duan", "Duan Jinheng", Vector2i(24, 5), "The ward key is with me.", "story_contact", "echo_hollow_disciple")
	if count >= 4:
		var record := "Deng has taken Duan to the shelter to give his statement." if count == 4 else "Duan’s statement is on file. The mill crossing remains open to all."
		_fixture(map, grid, Vector2i(24, 5), "stone_stele", "Repaired Ward", "The relief watch has secured the gate. " + record)
	map.rows = MapBuilder.to_rows(grid)
	return map


static func _fixture(map: MapDef, grid: Array[PackedStringArray], tile: Vector2i, art: String, label: String = "", line: String = "", action: String = "read") -> void:
	if grid[tile.y][tile.x] == "=":
		map.terrain_underlays[tile] = "="
		MapBuilder.set_tile(grid, tile, ":")
	TianxuDistricts.fixture(map, grid, tile, art, label, line, action)


static func _npc(map: MapDef, id: String, label: String, tile: Vector2i, line: String, role: String = "", asset: String = "") -> void:
	var actor: Dictionary = TianxuMaps._npc(id, label, tile, role)
	actor["dialogue"] = [line]
	if not asset.is_empty():
		actor["asset_id"] = asset
	map.npcs.append(actor)
