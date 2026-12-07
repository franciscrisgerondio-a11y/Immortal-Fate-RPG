class_name TianxuDistricts
extends RefCounted

# Capital identity comes from two public districts off the main streets.
const CAPITALS: Dictionary = {
	"blade": ["Crimson Forge", "smithy", "Redmoon Watch", "memorial"],
	"spear": ["Lance Garden", "grove", "Dragon Basin", "canal"],
	"sword": ["Silent Star Garden", "grove", "Stillwater Court", "pond"],
	"fist": ["Stone Fist Yard", "memorial", "Iron Market", "market"],
	"palm": ["Rain Court", "canal", "Lotus Walk", "grove"],
	"finger": ["Meridian Court", "memorial", "Seal Archive", "memorial"],
	"fire": ["Ember Kilns", "smithy", "Ash Market", "market"],
	"water": ["Nine Springs Quay", "canal", "Well Court", "pond"],
	"thunder": ["Tribulation Court", "memorial", "Copper Exchange", "smithy"],
	"wind": ["Skyfall Gardens", "grove", "Gale Market", "market"],
	"earth": ["Masons' Yard", "smithy", "Cairn Terrace", "memorial"],
	"wood": ["Petal Court", "grove", "Bloomwell Nursery", "orchard"],
}
const VILLAGE_TYPES: Dictionary = {
	"blade": ["pond", "smithy", "memorial"],
	"spear": ["orchard", "memorial", "canal"],
	"sword": ["pond", "grove", "orchard"],
	"fist": ["canal", "smithy", "memorial"],
	"palm": ["grove", "pond", "canal"],
	"finger": ["memorial", "pond", "grove"],
	"fire": ["smithy", "market", "orchard"],
	"water": ["canal", "orchard", "pond"],
	"thunder": ["memorial", "market", "smithy"],
	"wind": ["market", "orchard", "grove"],
	"earth": ["smithy", "orchard", "memorial"],
	"wood": ["grove", "canal", "orchard"],
}
const DISTRICT_ART: Dictionary = {
	"orchard": "herbs", "grove": "tree_blossom", "smithy": "ore_vein",
	"market": "market_stall", "memorial": "stone_stele", "pond": "well_courtyard",
	"canal": "bamboo_signpost",
}
const DISTRICT_TEXT: Dictionary = {
	"orchard": "Herb beds and trees line the paths through this garden.",
	"grove": "Flowering trees shade the garden path.",
	"smithy": "The open yard gives the smiths space to sort and work the ore.",
	"market": "The stalls face the street so caravans can unload beside them.",
	"memorial": "Travelers stop here to pay respect to the school's founders.",
	"pond": "The paved bank leads around the pool.",
	"canal": "The timber crossing connects both banks of the canal.",
}
const ROUTE_LANDMARKS: Dictionary = {
	"blade": ["Crimson Road Shrine", "building_lantern_shrine", "Caravans stop here before crossing the canyon."],
	"spear": ["Dragon Basin Well", "well_courtyard", "Water from the basin supplies the lodge and its farms."],
	"sword": ["Starwatch Cairn", "stone_stele", "The first Sword disciples kept watch here above Starcut."],
	"fist": ["Iron Road Camp", "campfire_lit", "Travelers use this sheltered camp before climbing to Titangate."],
	"palm": ["Lotus Wayside Spring", "healing_spring", "The convent keeps a spring open to travelers."],
	"finger": ["Sealkeeper's Post", "scroll_pedestal", "The old seal marks the road into Needlegate."],
	"fire": ["Ember Road Kiln", "ore_vein", "Basalt from this yard repairs the kilns at Cinderhold."],
	"water": ["Springmere Rest", "well_courtyard", "The lower well marks the road to the city."],
	"thunder": ["Copperwatch Lantern", "lantern_tower_unlit", "This lantern marks the old copper route into Stormcrown."],
	"wind": ["Gale Road Camp", "campfire_lit", "Caravans light a fire here after crossing the open plain."],
	"earth": ["Cairn Road Survey", "ore_vein", "Stonehearth's masons use this shelter to sort quarry stone."],
	"wood": ["Wayfarer's Orchard", "tree_blossom", "The nursery leaves fruit here for travelers on the Bloomwell road."],
}
const LANDMARK_OFFSET: Vector2i = Vector2i(15, -19)
const ROOM_ART: Dictionary = {
	"School Hall": ["altar", "scroll_pedestal", "lantern_tower_lit"],
	"Pillar Hall": ["scroll_pedestal", "altar", "lantern_tower_lit"],
	"Task Hall": ["notice_board", "scroll_pedestal", "chest_closed"],
	"Library": ["scroll_pedestal", "notice_board", "chest_closed"],
	"Breakthrough Altar": ["altar", "stone_stele", "scroll_pedestal"],
	"Meditation Hall": ["scroll_pedestal", "lantern_tower_lit", "altar"],
	"Sparring Ring": ["stone_stele", "lantern_tower_unlit", "notice_board"],
	"Alchemist": ["herbs", "campfire_lit", "scroll_pedestal"],
	"Alchemy House": ["campfire_lit", "herbs", "scroll_pedestal"],
	"Clinic": ["herbs", "scroll_pedestal", "chest_open"],
	"Inn": ["notice_board", "campfire_lit", "chest_open"],
	"General Shop": ["chest_closed", "chest_open", "ore_vein"],
	"Village Shop": ["chest_open", "herbs", "chest_closed"],
}


static func paint(map: MapDef, grid: Array[PackedStringArray], city: bool, village_index: int) -> void:
	var center: Vector2i = Vector2i(grid[0].size(), grid.size()) / 2
	var gate: Vector2i = center + (Vector2i(3, -3) if city else Vector2i(2, -2))
	var courtyard: Rect2i = Rect2i(gate - Vector2i(1, 1), Vector2i(4, 3))
	MapBuilder.fill_rect(grid, courtyard, ":")
	MapBuilder.fill_rect(grid, Rect2i(center.x, gate.y + 1, gate.x - center.x + 2, 1), ":")
	map.terrain_underlays[gate] = ":"
	MapBuilder.set_tile(grid, gate, "R")
	if city:
		var features: Array = CAPITALS[map.biome]
		_district(map, grid, Rect2i(16, 23, 13, 8), features[0], features[1], true)
		_district(map, grid, Rect2i(37, 34, 13, 6), features[2], features[3], false)
		MapBuilder.fill_rect(grid, Rect2i(29, 28, 3, 1), ":")
		MapBuilder.fill_rect(grid, Rect2i(29, 27, 1, 1), ":")
		MapBuilder.fill_rect(grid, Rect2i(33, 34, 4, 1), ":")
		MapBuilder.fill_rect(grid, Rect2i(26, 33, 5, 5), ":")
		fixture(map, grid, Vector2i(28, 35), "healing_spring")
		fixture(map, grid, Vector2i(29, 27), "notice_board", "Notice Board", "", "notice")
		fixture(map, grid, Vector2i(37, 28), "lantern_tower_lit", "Lantern Network", "", "network")
		fixture(map, grid, Vector2i(30, 38), "bamboo_signpost", map.display_name,
			"North to the school buildings. West to the upper district. East to %s. South to shops and the mainland." % features[2])
	else:
		var theme: String = VILLAGE_TYPES[map.biome][village_index - 1]
		var area: Rect2i = Rect2i(5, 10, 8, 5) if village_index != 2 else Rect2i(20, 10, 8, 5)
		_district(map, grid, area, "%s Common" % map.display_name, theme, true)
		MapBuilder.fill_rect(grid, Rect2i(12, 17, 4, 1), ":")
		fixture(map, grid, Vector2i(11, 17), "bamboo_signpost", map.display_name,
			"Task Hall and shop to the north. The Rift Gate is just east of the main street.")
		fixture(map, grid, Vector2i(21, 17), "well_courtyard")


static func furnish(map: MapDef, grid: Array[PackedStringArray], room: String, door: Vector2i) -> void:
	var art: Array = ROOM_ART.get(room, ["chest_closed", "herbs", "scroll_pedestal"])
	fixture(map, grid, Vector2i(door.x - 3, 2), art[0])
	fixture(map, grid, Vector2i(door.x + 3, 2), art[1])
	fixture(map, grid, Vector2i(door.x + 3, door.y - 2), art[2])


static func _district(map: MapDef, grid: Array[PackedStringArray], area: Rect2i, label: String, theme: String, connects_south: bool) -> void:
	var center: Vector2i = area.get_center()
	var street_y: int = area.end.y - 1 if connects_south else area.position.y
	var entrance: Vector2i = Vector2i(center.x, street_y)
	MapBuilder.fill_rect(grid, Rect2i(area.position.x, street_y, area.size.x, 1), ":")
	var bed: Rect2i = area.grow(-1)
	var sign: Vector2i = entrance + Vector2i(2, -1 if connects_south else 1)
	match theme:
		"canal", "pond":
			MapBuilder.fill_rect(grid, bed, "s")
			MapBuilder.fill_rect(grid, bed.grow(-1), "~")
			if theme == "canal":
				MapBuilder.fill_rect(grid, Rect2i(center.x, bed.position.y, 2, bed.size.y), "=")
				MapBuilder.fill_rect(grid, Rect2i(center.x, area.position.y, 2, 1), ":")
				MapBuilder.fill_rect(grid, Rect2i(center.x, area.end.y - 1, 2, 1), ":")
			sign.x = area.end.x - 1
			fixture(map, grid, Vector2i(area.position.x, center.y), "well_courtyard")
		"grove", "orchard":
			MapBuilder.fill_rect(grid, bed, "g")
			MapBuilder.fill_rect(grid, Rect2i(center.x, bed.position.y, 1, bed.size.y), ":")
			fixture(map, grid, Vector2i(bed.position.x + 1, center.y), "tree_blossom")
			fixture(map, grid, Vector2i(bed.end.x - 2, center.y), "tree_pine" if theme == "grove" else "herbs")
		"memorial", "market", "smithy":
			MapBuilder.fill_rect(grid, bed, ":")
			var art: String = DISTRICT_ART[theme]
			fixture(map, grid, center + Vector2i.LEFT * 2, art)
			fixture(map, grid, center + Vector2i.RIGHT * 2, art if theme != "smithy" else "campfire_lit")
	fixture(map, grid, sign, "bamboo_signpost", label, DISTRICT_TEXT[theme])


static func fixture(
	map: MapDef, grid: Array[PackedStringArray], tile: Vector2i, asset: String,
	label: String = "", line: String = "", action: String = "read"
) -> void:
	var ground: String = grid[tile.y][tile.x]
	if ground not in [".", ":", "g", "F"]:
		return
	map.terrain_underlays[tile] = ground
	MapBuilder.set_tile(grid, tile, "O")
	map.props.append({"asset": asset, "tile": tile})
	if not label.is_empty():
		map.interactables[tile] = {"name": label, "line": line, "action": action}
