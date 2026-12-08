class_name StoryWorldBindings
extends RefCounted

const SHELTER: String = "story_c01_shelter"
const ROAD: String = "story_c01_road"
const ORDER_FLAG: String = "c01_evacuation_order_read"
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


static func destination(profile: PlayerProfile) -> String:
	if StoryRegionalMaps.SITES.has(profile.realm):
		return StoryRegionalMaps.objective(profile)
	if profile.realm != 0:
		return ""
	var capital: String = TianxuWorld.settlements()[home(profile)]["name"]
	match ChapterProgress.completed_quests(profile):
		0: return "Speak to %s in %s’s Pillar Hall." % [TianxuCast.instructor_name(profile.main_school), capital]
		1: return "Use the Relief Shelter sign by the Inn in %s. Take the east exit and speak to Deng An at the barricade." % capital
		2:
			if profile.campaign["story_flags"].get(ORDER_FLAG, false):
				return "Speak to Ruan Qinghe at the Relief Shelter to hear the cart survivors."
			return "Read the Evacuation Order at the Relief Shelter’s west record stand, then speak to Ruan Qinghe."
		3: return "Cross the mill bridge and challenge Duan Jinheng at the damaged gate."
		4: return "Return to Ruan Qinghe at the Relief Shelter to hear Duan’s statement."
	return ""


static func add_town_entrances(map: MapDef, profile: PlayerProfile) -> void:
	if map.id == home(profile):
		_add_town_passage(map, "Inn", "Relief Shelter", SHELTER, "story_c01_return")
	for plan: Dictionary in StoryRegionalMaps.SITES.values():
		if map.id == StoryRegionalMaps.town_for(profile, plan):
			_add_town_passage(map, plan["service"], plan["name"], plan["id"], plan["id"] + "_return")


static func _add_town_passage(map: MapDef, service: String, label: String, destination_id: String, return_id: String) -> void:
	var outside := Vector2i(-1, -1)
	for location: Dictionary in map.locations.values():
		if location["name"] == service:
			outside = location["outside"]
			break
	if outside.x < 0:
		return
	var grid: Array[PackedStringArray] = []
	for row: String in map.rows:
		grid.append(row.split(""))
	var reserved: Dictionary = {}
	for spawn: Vector2i in map.spawns.values():
		reserved[spawn] = true
	for npc: Dictionary in map.npcs:
		reserved[npc["pos"]] = true
	for building: Dictionary in map.locations.values():
		reserved[building["outside"]] = true
	for tile: Vector2i in map.interactables:
		reserved[tile] = true
	var access: Vector2i = FixedMapAdapter.nearest(grid, outside + Vector2i(3, 2), reserved, ".gF", Vector2i.DOWN)
	TianxuDistricts.fixture(map, grid, access, "bamboo_signpost", label, "", "story_entry")
	map.interactables[access]["destination"] = destination_id
	map.spawns[return_id] = outside
	map.rows = MapBuilder.to_rows(grid)


static func build(id: String, profile: PlayerProfile) -> MapDef:
	match id:
		SHELTER: return _shelter(profile)
		ROAD: return _road(profile)
		StoryFinalMaps.THRONE, StoryFinalMaps.ENDING: return StoryFinalMaps.build(id, profile)
	return StoryRegionalMaps.build(site_realm(id), profile)


static func _shelter(profile: PlayerProfile) -> MapDef:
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
	TianxuMaps._door(map, grid, Vector2i(11, 16), home(profile), "story_c01_return")
	TianxuMaps._door(map, grid, Vector2i(23, 8), ROAD, "arrival")
	map.spawns = {"arrival": Vector2i(11, 15), "road_return": Vector2i(22, 8)}
	_fixture(map, grid, Vector2i(4, 3), "market_stall")
	_fixture(map, grid, Vector2i(18, 3), "market_stall")
	_fixture(map, grid, Vector2i(5, 12), "campfire_lit")
	_fixture(map, grid, Vector2i(20, 12), "well_courtyard")
	_fixture(map, grid, Vector2i(8, 14), "bamboo_signpost", "Town Road", "South to the capital. East to the mill and the damaged gate.")
	var count: int = ChapterProgress.completed_quests(profile, 0)
	var ruan_line: String = "Deng is waiting at the barricade. Take the east road to reach him."
	if count >= 5:
		ruan_line = "All the carts made it. The original debt order is in the Needlegate registry."
	elif count >= 2:
		ruan_line = "The carts are here. The testimony and Duan’s signed order are both in our keeping."
	_npc(map, "c01_ruan", "Ruan Qinghe", Vector2i(8, 8), ruan_line, "story_contact")
	_npc(map, "c01_ji", "Ji Mengyi", Vector2i(15, 5), "Put your spare blankets in the bay by the entrance. I need to keep this aisle clear.")
	if count >= 2:
		_fixture(map, grid, Vector2i(6, 6), "scroll_pedestal", "Evacuation Order", "Hold everyone on the east road until Captain Duan signs their release. A second sheet in the fold promises to cancel his family’s debt.", "story_order")
		_fixture(map, grid, Vector2i(7, 12), "crate_open")
		_npc(map, "c01_xu_shelter", "Xu Yunniang", Vector2i(5, 5), "Xiaoman is asleep. She kept asking whether the rope was still there.")
		_npc(map, "c01_survivor_shelter", "Rescued Cart Driver", Vector2i(17, 11), "I knew Deng’s voice from the mill. I got the ox to stand when I heard him call.", "", "farmer")
		var deng_line: String = "The order we recovered is inside the shelter. Ruan has been keeping it for the witnesses."
		if count >= 4:
			deng_line = "Duan surrendered his ward key and gave us a sealed order for the registry."
		_npc(map, "c01_deng_shelter", "Deng An", Vector2i(12, 10), deng_line)
	if count == 4:
		_npc(map, "c01_duan_custody", "Duan Jinheng", Vector2i(18, 6), "I'll give my statement when Deng calls me.", "", "echo_hollow_disciple")
		_npc(map, "c01_instructor_shelter", TianxuCast.instructor_name(profile.main_school), Vector2i(7, 9),
			"Ruan has called the witnesses together. When you are ready, speak with her.", "", TianxuCast.instructor_asset(profile.main_school))
	map.rows = MapBuilder.to_rows(grid)
	return map


static func _road(profile: PlayerProfile) -> MapDef:
	var map: MapDef = MapDef.new()
	map.id = ROAD
	map.display_name = "Evacuation Road"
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
	TianxuMaps._door(map, grid, Vector2i(0, 10), SHELTER, "road_return")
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
		_npc(map, "c01_xu_road", "Xu Yunniang", Vector2i(20, 10), "My daughter is in the cart. Please tell us where it is safe to go.")
		_fixture(map, grid, Vector2i(20, 8), "crate_intact")
	else:
		_npc(map, "c01_road_watch", "Relief Watch", Vector2i(13, 9), "The bridge is clear. The rescued families are at the shelter.", "", "city_guard")
	if count >= 2 and count < 4:
		_npc(map, "c01_duan", "Duan Jinheng", Vector2i(24, 5), "The ward key is with me.", "story_contact", "echo_hollow_disciple")
	if count >= 4:
		_fixture(map, grid, Vector2i(24, 5), "stone_stele", "Repaired Ward", "The relief watch has secured the gate. Deng has taken Duan to the shelter to give his statement.")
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
