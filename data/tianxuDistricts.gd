class_name TianxuDistricts
extends RefCounted

# Capital landmark names and terrain themes are separate from their street plans.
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
	"Restaurant": ["herbs", "campfire_lit", "chest_open"],
}
const CITY_BUILDINGS: Array[String] = [
	"School Hall", "Pillar Hall", "Dormitory East", "Dormitory West", "Library", "Alchemy House",
	"Alchemist", "Meditation Hall", "Breakthrough Altar", "Clinic", "Inn", "General Shop",
	"Sparring Ring", "House 1", "House 2", "House 3", "House 4", "House 5", "House 6",
	"House 7", "House 8", "House 9", "Restaurant",
]
const VILLAGE_BUILDINGS: Array[String] = [
	"Task Hall", "Village Shop", "House 1", "House 2", "House 3", "House 4", "House 5",
	"School Hall", "Inn", "Restaurant",
]
const FACADES: Dictionary = {
	"Clinic": "building_clinic", "Alchemy House": "facade_clinic", "Alchemist": "building_alchemy_shop",
	"Library": "building_academy",
	"Inn": "facade_inn", "Restaurant": "facade_inn", "General Shop": "facade_house",
	"Village Shop": "facade_house", "Dormitory East": "facade_house", "Dormitory West": "facade_house",
}
const FACADE_COLORS: Dictionary = {
	"Restaurant": Color(1.0, 0.84, 0.71), "Inn": Color(0.88, 0.91, 1.0),
	"General Shop": Color(1.0, 0.94, 0.76), "Village Shop": Color(1.0, 0.94, 0.76),
	"Pillar Hall": Color(0.94, 0.86, 1.0), "Breakthrough Altar": Color(1.0, 0.9, 0.75),
}
const HOUSE_COLORS: Array[Color] = [Color.WHITE, Color(0.91, 0.98, 1.0), Color(1.0, 0.90, 0.80)]
const LOCAL_DISHES: Dictionary = {
	"blade": "ginger dumplings", "spear": "sesame noodles", "sword": "scallion cakes",
	"fist": "stone-pot rice", "palm": "lotus-root soup", "finger": "black sesame buns",
	"fire": "smoked pepper noodles", "water": "river fish soup", "thunder": "copper-pot tofu",
	"wind": "wind-dried mushroom broth", "earth": "roasted millet cakes", "wood": "plum blossom tea",
}

var _map: MapDef
var _grid: Array[PackedStringArray]
var _city: bool
var _village: int
var _posts: Dictionary[Vector2i, bool] = {}


func _init(map: MapDef, grid: Array[PackedStringArray], village: int) -> void:
	_map = map
	_grid = grid
	_city = village == 0
	_village = village


func paint() -> void:
	var plan: Array = TianxuSettlementPlans.for_place(_map.biome, _village)
	var layout: String = plan[0]
	var x_streets: Vector2i = plan[1]
	var y_streets: Vector2i = plan[2]
	var size := Vector2i(_grid[0].size(), _grid.size())
	var x_segments: Array[Vector2i] = _street_segments(x_streets, size.x - 2)
	for segment: Vector2i in x_segments.slice(0, -1):
		MapBuilder.fill_rect(_grid, Rect2i(segment.y, 1, 2, size.y - 2), ":")
	var columns: int = x_segments.size()
	for column: int in columns:
		var x: Vector2i = x_segments[column]
		var cross: Vector2i = TianxuSettlementPlans.cross_streets(_map.biome, _village, y_streets, column)
		var y_segments: Array[Vector2i] = _street_segments(cross, size.y - 3)
		var left: int = 1 if column == 0 else x.x - 2
		var right: int = size.x - 1 if column == columns - 1 else x.y + 2
		for segment: Vector2i in y_segments.slice(0, -1):
			MapBuilder.fill_rect(_grid, Rect2i(left, segment.y, right - left, 2), ":")
		for row: int in y_segments.size():
			var y: Vector2i = y_segments[row]
			var sector := Rect2i(x.x, y.x, x.y - x.x, y.y - y.x)
			var flip: bool = posmod(x_streets.x + y_streets.x + column + row, 2) == 0
			_sector(sector, layout[row * columns + column], flip)
	var west: Vector2i = TianxuSettlementPlans.cross_streets(_map.biome, _village, y_streets, 0)
	var east: Vector2i = TianxuSettlementPlans.cross_streets(_map.biome, _village, y_streets, columns - 1)
	_pave_gate_links(x_streets, west, east)
	_map.landmarks.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["index"] < b["index"])
	var directory: Vector2i = _map.spawns["directory"] - Vector2i.DOWN
	_map.interactables[directory]["line"] = _directions(directory)
	for side: String in TianxuMaps.TOWN_GATES:
		var sign: Vector2i = _gate_shoulder(side, 1)
		fixture(_map, _grid, sign, "bamboo_signpost", "%s Gate" % side.capitalize(),
			"This gate leads to the %s road outside %s." % [side, _map.display_name])
	if _city:
		_gate_guard("north" if x_streets.x % 2 == 0 else "south")
		_gate_guard("west" if y_streets.x % 2 == 0 else "east")
	else:
		_gate_guard(plan[3])


func _street_segments(cuts: Vector2i, limit: int) -> Array[Vector2i]:
	if _city:
		return [Vector2i(2, cuts.x), Vector2i(cuts.x + 2, cuts.y), Vector2i(cuts.y + 2, limit)]
	return [Vector2i(2, cuts.x), Vector2i(cuts.x + 2, limit)]


func _pave_gate_links(x_streets: Vector2i, west: Vector2i, east: Vector2i) -> void:
	for side: String in TianxuMaps.TOWN_GATES:
		var step: Vector2i = _map.spawns[side]
		var vertical: bool = side in ["north", "south"]
		if vertical:
			var lane: int = _near_street(x_streets, step.x)
			_street(Vector2i(lane, step.y), step)
		else:
			var lane: int = _near_street(east if side == "east" else west, step.y)
			_street(Vector2i(step.x, lane), step)


func _near_street(cuts: Vector2i, tile: int) -> int:
	return cuts.y if _city and absi(cuts.y - tile) < absi(cuts.x - tile) else cuts.x


func _street(a: Vector2i, b: Vector2i) -> void:
	var corner: Vector2i = a.min(b)
	MapBuilder.fill_rect(_grid, Rect2i(corner, (a - b).abs() + Vector2i.ONE), ":")


func _sector(area: Rect2i, district: String, flip: bool) -> void:
	var aisle: int = area.end.x - 1 if flip else area.position.x
	var center: int = area.get_center().x
	var north: int = area.position.y + (5 if _city else 3)
	var south: int = area.end.y - (4 if _city else 3)
	_street(Vector2i(aisle, area.position.y), Vector2i(aisle, area.end.y))
	if _city:
		match district:
			"S":
				_forecourt(center, north + 1, south + 1, 5)
				_lots(area, [0, 1], north, aisle)
				_commons(area, south, aisle, TianxuWorld.DOMINIONS[_map.biome][0],
					"The School Hall and Pillar Hall share this court.", ["lantern_tower_lit", "stone_stele"])
				for offset: int in [-5, 3]:
					_garden(Rect2i(center + offset, north + 3, 3, mini(5, south - north - 4)), "tree_blossom")
				_post("sect", "Sect Disciple", "mentor", Vector2i(center, south - 2),
					"The instructor is inside the School Hall. The Pillar Hall is across the same courtyard.")
			"A":
				_lots(area, [4, 5], north, aisle)
				_lots(area, [2, 3], south, aisle)
				_garden(Rect2i(center - 2, north + 3, 5, 2), "bamboo_clump")
			"W":
				_lots(area, [9, 10], north, aisle)
				_lots(area, [6], south, aisle)
				_planting_beds(Rect2i(center - 4, north + 3, 9, mini(4, south - north - 3)))
				_post("herbalist", "Apothecary’s Assistant", "alchemist", Vector2i(center - 3, south + 2),
					"Fresh herbs go to the clinic first. The alchemist keeps the rest.")
			"M":
				_forecourt(center, north + 1, south + 1, 9)
				_lots(area, [11, 22], north, aisle)
				_commons(area, south, aisle, CAPITALS[_map.biome][2], "The Market Hall and restaurant face this terrace.",
					["market_stall", "market_stall"])
				var accent: String = DISTRICT_ART[CAPITALS[_map.biome][3]]
				fixture(_map, _grid, Vector2i(center - 4, north + 3), accent)
				fixture(_map, _grid, Vector2i(center + 4, north + 3), "market_stall")
				_post("merchant", "Market Steward", "general_shop_merchant", Vector2i(center, south),
					"The Market Hall sells supplies. The restaurant is next door.")
			"T":
				_lots(area, [7, 12], north, aisle)
				_training(area, north, south, aisle)
			"R", "H":
				_homes(area, district, north, south, aisle)
			"Q":
				_forecourt(center, north + 1, south + 1, 3)
				_lots(area, [8], north, aisle)
				_civic(area, south, aisle)
				_garden(Rect2i(center - 4, north + 3, 9, mini(3, south - north - 5)), "tree_pine")
			"X":
				var features: Array = CAPITALS[_map.biome]
				var ground := Rect2i(area.position + Vector2i(3, 4), area.size - Vector2i(6, 7))
				_district(_map, _grid, ground, features[0], features[1], true)
				_street(Vector2i(aisle, ground.end.y - 1), Vector2i(ground.position.x if aisle < center else ground.end.x, ground.end.y - 1))
				_post("visitor", "Wayfarer", "fisherman", Vector2i(center - 1, ground.end.y),
					"From here you can join the main street without going through the school grounds.")
	else:
		match district:
			"S":
				_lots(area, [0, 7], north, aisle)
				_training(area, north, south, aisle)
			"M":
				_lots(area, [1, 9], north, aisle)
				_lots(area, [8], south, aisle)
				fixture(_map, _grid, Vector2i(center, north + 3), "market_stall")
				_post("merchant", "Market Steward", "general_shop_merchant", Vector2i(center + 2, north + 3),
					"The shop and restaurant are just up these steps.")
			"H":
				_homes(area, district, north, south, aisle)
			"Q":
				var theme: String = VILLAGE_TYPES[_map.biome][_village - 1]
				var ground := Rect2i(area.position + Vector2i(2, 1), Vector2i(area.size.x - 4, 5))
				_district(_map, _grid, ground, "%s Common" % _map.display_name, theme, true)
				_street(Vector2i(aisle, ground.end.y - 1), Vector2i(ground.position.x if aisle < center else ground.end.x, ground.end.y - 1))
				_civic(area, south, aisle)


func _lots(area: Rect2i, ids: Array, y: int, aisle: int) -> void:
	var near: int = area.position.x + (4 if _city else 3)
	var far: int = area.end.x - (5 if _city else 4)
	var ground: int = y + 1
	_street(Vector2i(aisle, ground), Vector2i(far if aisle < near else near, ground))
	for index: int in ids.size():
		var ratio: float = 0.5 if ids.size() == 1 else float(index) / (ids.size() - 1)
		if aisle > far:
			ratio = 1.0 - ratio
		_lot(Vector2i(roundi(lerpf(near, far, ratio)), y), ids[index])


func _lot(tile: Vector2i, index: int) -> void:
	var building: String = (CITY_BUILDINGS if _city else VILLAGE_BUILDINGS)[index]
	var interior_id: String = "%s@%d" % [_map.id, index]
	var house: bool = building.begins_with("House")
	var asset: String = FACADES.get(building, "facade_house" if house else "facade_hall")
	if building == "School Hall":
		asset = "building_" + _map.biome
	var width: int = 5 if _city and not house else 3
	var depth: int = 3 if _city and not house else 2
	var footprint := Rect2i(tile - Vector2i(width / 2, depth - 1), Vector2i(width, depth))
	MapBuilder.fill_rect(_grid, footprint, "#")
	for y: int in range(footprint.position.y, footprint.end.y):
		for x: int in range(footprint.position.x, footprint.end.x):
			_map.terrain_underlays[Vector2i(x, y)] = ":"
	_street(tile + Vector2i(-width / 2, 1), tile + Vector2i(width / 2, 1))
	var tint: Color = HOUSE_COLORS[index % HOUSE_COLORS.size()] if house else FACADE_COLORS.get(building, Color.WHITE)
	_map.landmarks.append({
		"asset": asset, "tile": tile, "lot": footprint, "width": width, "threshold": Vector2(0.5, 1.0),
		"tint": tint, "index": index,
	})
	_map.locations[interior_id] = {"name": building, "door": tile, "outside": tile + Vector2i.DOWN}
	MapBuilder.set_tile(_grid, tile, "D")
	_map.warps[_map.pos_key(tile)] = {"target_map": interior_id, "target_spawn": "arrival"}


func _homes(area: Rect2i, district: String, north: int, south: int, aisle: int) -> void:
	var center: int = area.get_center().x
	if _city:
		_lots(area, [13, 14, 15] if district == "R" else [18, 19], north, aisle)
		_lots(area, [16, 17] if district == "R" else [20, 21], south, aisle)
		var garden := Rect2i(center - 4, north + 3, 9, mini(4, south - north - 3))
		if district == "R":
			_garden(garden, "tree_blossom")
		else:
			_planting_beds(garden)
		_post("home_" + district, "Resident Gardener", "farmer", Vector2i(center - 2, south + 2),
			"We keep a garden between the houses. The lane around it leads back to the main street.")
	else:
		var other_aisle: int = area.end.x - 1 if aisle == area.position.x else area.position.x
		_street(Vector2i(other_aisle, area.position.y), Vector2i(other_aisle, area.end.y))
		_street(Vector2i(aisle, north + 1), Vector2i(other_aisle, north + 1))
		_street(Vector2i(aisle, south + 1), Vector2i(other_aisle, south + 1))
		_lots(area, [2, 3], north, aisle)
		_lot(Vector2i(center, north + 2), 6)
		_lots(area, [4, 5], south, aisle)
		# The two side alleys keep the upper doors connected around the middle house.
		_street(Vector2i(center, north + 3), Vector2i(center, south + 1))
		_planting_beds(Rect2i(center - 1, south + 2, 3, 1))
		_post("home", "Kitchen Gardener", "farmer", Vector2i(center + 2, south + 2),
			"I grow greens for the restaurant. There’s space to walk between the back gardens.")


func _garden(area: Rect2i, asset: String) -> void:
	if not area.has_area():
		return
	for y: int in range(area.position.y, area.end.y):
		for x: int in range(area.position.x, area.end.x):
			if _grid[y][x] == ".":
				MapBuilder.set_tile(_grid, Vector2i(x, y), "g")
	fixture(_map, _grid, area.position, asset)
	if area.size.x > 4:
		fixture(_map, _grid, Vector2i(area.end.x - 1, area.position.y), asset)


func _planting_beds(area: Rect2i) -> void:
	for y: int in range(area.position.y, area.end.y, 2):
		for x: int in range(area.position.x, area.end.x):
			if _grid[y][x] == ".":
				var plot := Vector2i(x, y)
				MapBuilder.set_tile(_grid, plot, "g")
				_map.terrain_underlays[plot] = "farm_soil"
		for x: int in range(area.position.x + 1, area.end.x, 4):
			var herb := Vector2i(x, y)
			if _grid[y][x] == "g":
				fixture(_map, _grid, herb, "herbs")


func _commons(area: Rect2i, y: int, aisle: int, label: String, line: String, art: Array[String]) -> void:
	var center: int = area.get_center().x
	MapBuilder.fill_rect(_grid, Rect2i(center - 4, y - 1, 9, 4), ":")
	_street(Vector2i(aisle, y + 1), Vector2i(center, y + 1))
	fixture(_map, _grid, Vector2i(center - 3, y), art[0])
	fixture(_map, _grid, Vector2i(center + 3, y), art[1])
	if not label.is_empty():
		fixture(_map, _grid, Vector2i(center + 3, y + 2), "bamboo_signpost", label, line)


func _forecourt(x: int, first: int, last: int, width: int) -> void:
	MapBuilder.fill_rect(_grid, Rect2i(x - width / 2, first, width, last - first + 1), ":")


func _training(area: Rect2i, north: int, y: int, aisle: int) -> void:
	var center: int = area.get_center().x
	var width: int = 11 if _city else 7
	var top: int = maxi(north + 2, y - (5 if _city else 2))
	var yard := Rect2i(center - width / 2, top, width, y + 2 - top)
	MapBuilder.fill_rect(_grid, yard, ":")
	MapBuilder.fill_rect(_grid, yard.grow(-1), "g")
	for y_coord: int in range(yard.position.y + 1, yard.end.y - 1):
		for x_coord: int in range(yard.position.x + 1, yard.end.x - 1):
			_map.terrain_underlays[Vector2i(x_coord, y_coord)] = "yard_sand"
	_street(Vector2i(aisle, y + 1), Vector2i(center, y + 1))
	fixture(_map, _grid, yard.position, "stone_stele")
	fixture(_map, _grid, Vector2i(yard.end.x - 1, yard.position.y), "stone_stele")
	fixture(_map, _grid, Vector2i(yard.position.x, y), "bamboo_signpost", "Training Ground",
		"Keep the center clear while disciples practice their forms.")
	_post("trainer", "Training Instructor", "mentor", Vector2i(center + 2, y),
		"Start with footwork. Leave enough room for your partner to move.", "campaign_sparring")


func _civic(area: Rect2i, y: int, aisle: int) -> void:
	var center: int = area.get_center().x
	var gate := Vector2i(center, y - 1)
	MapBuilder.fill_rect(_grid, Rect2i(center - 3, y - 2, 7, 5), ":")
	_street(Vector2i(aisle, y + 1), Vector2i(center, y + 1))
	MapBuilder.set_tile(_grid, gate, "R")
	_map.spawns["rift"] = gate + Vector2i.DOWN
	_map.spawns["start"] = Vector2i(center - 1, y + 2)
	fixture(_map, _grid, Vector2i(center - 3, y - 1), "notice_board", "Notice Board", "", "notice")
	fixture(_map, _grid, Vector2i(center + 3, y - 1), "lantern_tower_lit" if _city else "well_courtyard",
		"Lantern Network" if _city else "Village Well", "Residents draw water here.", "network" if _city else "read")
	var directory := Vector2i(center - 3, y)
	_map.spawns["directory"] = directory + Vector2i.DOWN
	fixture(_map, _grid, directory, "bamboo_signpost", _map.display_name, "")
	if _city:
		fixture(_map, _grid, Vector2i(center + 3, y + 2), "healing_spring")


func _post(id: String, name_text: String, art: String, tile: Vector2i, line: String, role: String = "", facing: Vector2i = Vector2i.DOWN) -> void:
	if _posts.has(tile) or _grid[tile.y][tile.x] not in [".", "g", ":"]:
		return
	_posts[tile] = true
	_map.npcs.append({
		"id": "%s_%s" % [_map.id, id], "name": name_text, "asset_id": art, "pos": tile,
		"role": role, "facing": facing, "dialogue": [line],
	})


func _gate_guard(side: String) -> void:
	var post: Vector2i = _gate_shoulder(side, -2)
	_post("guard_" + side, "%s Gate Warden" % side.capitalize(), "city_guard", post,
		"This is the %s road out of %s. The notice board is by the Rift Gate." % [side, _map.display_name],
		"world_guard", TianxuMaps.TOWN_GATES[side])


func _gate_shoulder(side: String, offset: int) -> Vector2i:
	var approach: Vector2i = _map.spawns[side]
	var inward: Vector2i = -TianxuMaps.TOWN_GATES[side]
	var shoulder := Vector2i(inward.y, -inward.x) * signi(offset)
	for lateral: int in range(absi(offset), 7):
		for depth: int in [1, 2, 0, 3]:
			var tile: Vector2i = approach + inward * depth + shoulder * lateral
			if _grid[tile.y][tile.x] not in [".", "g"]:
				continue
			var clear: bool = true
			for npc: Vector2i in _posts:
				if tile.distance_squared_to(npc) < 9:
					clear = false
					break
			if clear:
				return tile
	return approach + shoulder * 7


func _directions(from: Vector2i) -> String:
	var entries: PackedStringArray = []
	for index: int in ([0, 11, 10, 22, 12] if _city else [7, 1, 8, 9, 0]):
		var building: Dictionary = _map.locations["%s@%d" % [_map.id, index]]
		var delta: Vector2i = building["door"] - from
		var direction: String = "east" if delta.x > 0 else "west"
		if absi(delta.y) >= absi(delta.x):
			direction = "south" if delta.y > 0 else "north"
		var title: String = "Market Hall" if index == 11 else building["name"]
		entries.append("%s %s" % [title, direction])
	return ". ".join(entries) + "."


static func furnish(map: MapDef, grid: Array[PackedStringArray], room: String, door: Vector2i) -> void:
	var art: Array = ROOM_ART.get(room, ["chest_closed", "herbs", "scroll_pedestal"])
	fixture(map, grid, Vector2i(door.x - 3, 2), art[0])
	fixture(map, grid, Vector2i(door.x + 3, 2), art[1])
	fixture(map, grid, Vector2i(door.x + 3, door.y - 2), art[2])
	var theme: String = OverworldArt.room_theme(room)
	fixture(map, grid, Vector2i(door.x - 3, 4), "world_%s_table" % theme)
	fixture(map, grid, Vector2i(door.x - 4, 4), "world_%s_chair" % theme)
	if room == "Restaurant":
		for x_offset: int in [-5, 2]:
			MapBuilder.fill_rect(grid, Rect2i(door.x + x_offset, 5, 3, 3), "g")
			fixture(map, grid, Vector2i(door.x + x_offset + 1, 6), "world_market_table")
	elif room in ["School Hall", "Pillar Hall"]:
		MapBuilder.fill_rect(grid, Rect2i(door.x - 1, 5, 3, door.y - 6), "g")
		for x_offset: int in [-5, 5]:
			fixture(map, grid, Vector2i(door.x + x_offset, 6), "lantern_tower_lit")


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
			if bed.size.y >= 6:
				for x: int in [bed.position.x + 2, bed.end.x - 3]:
					fixture(map, grid, Vector2i(x, bed.position.y + 1), "tree_blossom" if theme == "orchard" else "tree_pine")
					fixture(map, grid, Vector2i(x, bed.end.y - 2), "herbs" if theme == "orchard" else "bamboo_clump")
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
	if not map.terrain_underlays.has(tile):
		map.terrain_underlays[tile] = ground
	MapBuilder.set_tile(grid, tile, "O")
	map.props.append({"asset": asset, "tile": tile})
	if not label.is_empty():
		map.interactables[tile] = {"name": label, "line": line, "action": action}
