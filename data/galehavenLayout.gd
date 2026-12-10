class_name GalehavenLayout
extends RefCounted

const SIZE := Vector2i(64, 64)
const PLAZA := Vector2i(32, 33)
const SOUTH_GATE := Rect2i(31, 60, 3, 1)
const BRIDGE_START := Vector2i(32, 62)
const GATE_ARRIVAL := Vector2i(32, 56)
const ROAD := ":"
const COLUMN_X: Array[int] = [5, 13, 21, 40, 48, 56]
const DOOR_Y: Array[int] = [9, 16, 23, 29, 38, 45, 52, 57]
const SITES: Array[Array] = [
	["Noble Clan Mansion", "Ancestral Hall", "Hall of Laws and Punishments",
		"Command Tower", "Tribulation Tower", "Noble Clan Estate"],
	["Secluded Cultivation Caves", "Spirit Gathering Pavilion", "Pillar Hall",
		"School Hall", "Herb Gardens", "Spiritual Plantation"],
	["Scripture and Dao Pavilion", "Meditation Hall", "Breakthrough Altar",
		"Alchemy House", "Pill Pavilion", "Alchemy Hall"],
	["Sparring Ring", "Enlightenment Stone Forest", "Stele Garden",
		"Artifact Forging Pavilion", "Array and Formation Hall", "Spirit Beast Sanctuary"],
	["Grand Auction House", "Myriad Treasures Hall", "Spirit Stone Exchange",
		"Clinic", "Spirit Vein Well", "Healing Pools"],
	["General Shop", "Immortal Tavern", "Restaurant",
		"Talisman Guild", "Spirit Beast Stables", "Flying Boat Docks"],
	["Spirit Teahouse", "Inn", "Bounty and Mercenary Hall",
		"House 7", "Dormitory East", "Sky Port"],
	["Immortal Guesthouse", "Dormitory West", "House 1",
		"House 2", "House 3", "House 4"],
]
const HOMES: Dictionary = {
	"House 5": Vector2i(24, 38), "House 6": Vector2i(24, 45),
	"House 8": Vector2i(36, 45), "House 9": Vector2i(36, 52),
	"Alchemist": Vector2i(24, 52),
}


static func apply(map: MapDef, plan: Dictionary) -> void:
	var grid := MapBuilder.blank(SIZE, "#")
	var used: Dictionary = {}
	for name: String in plan["spawns"]:
		map.spawns[name] = FixedMapAdapter.point(plan["spawns"][name])
	map.spawns["start"] = PLAZA + Vector2i.DOWN * 2
	map.spawns["arrival"] = map.spawns["south"]
	map.spawns["directory"] = PLAZA + Vector2i(-3, 0)
	map.spawns["rift"] = PLAZA + Vector2i(0, -2)

	street(grid, Vector2i(32, 13), Vector2i(32, 63), 1)
	street(grid, Vector2i(2, 32), Vector2i(63, 32), 1)
	street(grid, Vector2i(2, 32), Vector2i(2, 40), 1)
	street(grid, Vector2i(0, 40), Vector2i(2, 40), 1)
	for x: int in [27, 37]:
		street(grid, Vector2i(x, 4), Vector2i(x, 13), 1)
	street(grid, Vector2i(8, 2), Vector2i(8, 4), 1)
	street(grid, Vector2i(8, 4), Vector2i(37, 4), 1)
	street(grid, Vector2i(27, 13), Vector2i(37, 13), 1)
	MapBuilder.fill_rect(grid, Rect2i(27, 29, 11, 9), "g")

	for y: int in DOOR_Y:
		var end_x := 37 if y == 9 else 32
		if y == 9:
			street(grid, Vector2i(3, y + 2), Vector2i(27, y + 2), 1)
			street(grid, Vector2i(end_x, y + 2), Vector2i(60, y + 2), 1)
		else:
			street(grid, Vector2i(3, y + 2), Vector2i(60, y + 2), 1)
	for key: String in plan["warps"]:
		var warp: Dictionary = plan["warps"][key].duplicate()
		var tile := Vector2i(int(key.get_slice(",", 0)), int(key.get_slice(",", 1)))
		var outward := FixedMapAdapter.point(warp["entry_direction"])
		warp["entry_direction"] = outward
		warp["road_lane"] = int(warp["road_lane"])
		map.warps[key] = warp
		for depth: int in range(4):
			MapBuilder.set_tile(grid, tile - outward * depth, ROAD)
	for y_index: int in SITES.size():
		for column: int in COLUMN_X.size():
			building(map, grid, SITES[y_index][column], Vector2i(COLUMN_X[column], DOOR_Y[y_index]), 5)
	for title: String in HOMES:
		building(map, grid, title, HOMES[title], 3)
	building(map, grid, "City Lord's Mansion", Vector2i(32, 10), 5)

	for x: int in SIZE.x:
		for y: int in [0, SIZE.y - 1]:
			perimeter(map, grid, Vector2i(x, y))
	for y: int in range(1, SIZE.y - 1):
		for x: int in [0, SIZE.x - 1]:
			perimeter(map, grid, Vector2i(x, y))
	gate(map, grid, Vector2i(32, 60), 1)
	gate(map, grid, Vector2i(8, 3), 1)
	side_gate(map, grid, Vector2i(1, 40))
	side_gate(map, grid, Vector2i(62, 32))
	for row: int in [14, 27]:
		for x: int in [31, 32, 33]:
			map.props.append({"asset": "gale_steps", "tile": Vector2i(x, row)})
	landscape(map, grid)
	MapBuilder.set_tile(grid, PLAZA, "R")
	MapBuilder.set_tile(grid, map.spawns["rift"], ROAD)
	used[PLAZA] = true
	for tile: Vector2i in map.spawns.values():
		used[tile] = true
	for location: Dictionary in map.locations.values():
		used[location["door"]] = true
		used[location["outside"]] = true
	place_service(map, grid, Vector2i(26, 34), "bamboo_signpost", "Town Directory", "read",
		"Follow the paved lanes to every district. The rift array is in the civic plaza.")
	place_service(map, grid, Vector2i(38, 34), "lantern_tower_lit", "Lantern Network", "network",
		"The lantern connects Tianxu’s settlements.")
	place_service(map, grid, Vector2i(25, 47), "notice_board", "Notice Board", "notice",
		"Local requests are posted here.")
	for entry: Dictionary in plan["npcs"]:
		var npc: Dictionary = entry.duplicate()
		var position := FixedMapAdapter.nearest(grid, FixedMapAdapter.point(entry["pos"]), used, "g")
		if position.x < 0:
			continue
		npc["pos"] = position
		npc["facing"] = FixedMapAdapter.point(entry["facing"])
		used[position] = true
		map.npcs.append(npc)
	map.rows = MapBuilder.to_rows(grid)


static func building(map: MapDef, grid: Array[PackedStringArray], title: String, door: Vector2i, width: int) -> void:
	var index: int = TianxuDistricts.CITY_BUILDINGS.find(title)
	if index < 0:
		index = TianxuDistricts.CITY_BUILDINGS.size() + map.locations.size()
	var name_text: String = title
	if title == "Sparring Ring":
		title = "Arena of Immortal Ascension"
	if title == "Scripture and Dao Pavilion":
		index = TianxuDistricts.CITY_BUILDINGS.find("Library")
		name_text = "Library"
	var room := "%s@%d" % [map.id, index]
	var lot := Rect2i(door.x - width / 2, door.y - 3, width, 4)
	for y: int in range(lot.position.y, lot.end.y):
		for x: int in range(lot.position.x, lot.end.x):
			var tile := Vector2i(x, y)
			var art := "roof" if y < door.y else ("door" if x == door.x else "facade")
			if y < door.y and title.contains("Tower") and absi(x - door.x) > 1:
				art = "wall"
			elif y < door.y and title in ["Arena of Immortal Ascension", "Herb Gardens", "Spiritual Plantation",
					"Enlightenment Stone Forest", "Stele Garden", "Spirit Beast Sanctuary", "Healing Pools"]:
				if y > lot.position.y and x in [lot.position.x + 1, lot.end.x - 2]:
					art = "garden"
				else:
					art = "wall"
			elif y == lot.position.y:
				art = "ridge"
			elif y < door.y and (title.contains("Tower") or title.contains("Pavilion")):
				art = "jade_roof"
			MapBuilder.set_tile(grid, tile, "#")
			map.terrain_underlays[tile] = "g"
			map.props.append({"asset": "gale_" + art, "tile": tile})
	var outside := door + Vector2i.DOWN
	street(grid, outside, door + Vector2i.DOWN * 3, 0)
	map.locations[room] = {"name": name_text, "door": door, "outside": outside}
	map.landmarks.append({"asset": "", "tile": door, "lot": lot, "width": width, "index": index,
		"painted": true, "source_name": title})
	TianxuMaps._door(map, grid, door, room, "arrival")


static func landscape(map: MapDef, grid: Array[PackedStringArray]) -> void:
	for y: int in range(46, 63):
		for x: int in range(34, 63):
			var tile := Vector2i(x, y)
			if grid[y][x] == "#" and not map.terrain_underlays.has(tile):
				MapBuilder.set_tile(grid, tile, "~")
			elif grid[y][x] == ROAD:
				MapBuilder.set_tile(grid, tile, "=")
	for y: int in range(60, 63):
		for x: int in range(8, 56):
			var tile := Vector2i(x, y)
			if grid[y][x] == "#" and not map.terrain_underlays.has(tile):
				MapBuilder.set_tile(grid, tile, "~")
			elif grid[y][x] == ROAD and x in [31, 32, 33]:
				MapBuilder.set_tile(grid, tile, "=")
	for y: int in range(1, SIZE.y - 1):
		for x: int in range(1, SIZE.x - 1):
			var tile := Vector2i(x, y)
			if grid[y][x] == "#" and not map.terrain_underlays.has(tile):
				map.terrain_underlays[tile] = "F"
	for y: int in range(2, 60, 2):
		for x: int in range(2 + (y / 2) % 2, 62, 2):
			var tile := Vector2i(x, y)
			if grid[y][x] != "#" or map.terrain_underlays.get(tile, "") != "F":
				continue
			map.props.append({"asset": "tree_blossom" if (x + y) % 7 == 0 else "tree_pine",
				"tile": tile, "width": 30.0})
	for tile: Vector2i in [Vector2i(28, 30), Vector2i(36, 30), Vector2i(28, 36), Vector2i(36, 36)]:
		MapBuilder.set_tile(grid, tile, "#")
		map.terrain_underlays[tile] = "g"
		map.props.append({"asset": "gale_pier", "tile": tile})


static func street(grid: Array[PackedStringArray], a: Vector2i, b: Vector2i, margin: int) -> void:
	var from := (a.min(b) - Vector2i.ONE * margin).max(Vector2i.ZERO)
	var to := (a.max(b) + Vector2i.ONE * (margin + 1)).min(SIZE)
	MapBuilder.fill_rect(grid, Rect2i(from, to - from), ROAD)


static func perimeter(map: MapDef, grid: Array[PackedStringArray], tile: Vector2i) -> void:
	if not map.warps.has(map.pos_key(tile)):
		MapBuilder.set_tile(grid, tile, "#")
		map.props.append({"asset": "gale_wall", "tile": tile})


static func gate(map: MapDef, grid: Array[PackedStringArray], center: Vector2i, half_width: int) -> void:
	for side: int in [-1, 1]:
		var pier := center + Vector2i(side * (half_width + 1), 0)
		MapBuilder.set_tile(grid, pier, "#")
		map.terrain_underlays[pier] = "g"
		map.props.append({"asset": "gale_pier", "tile": pier})
	for column: int in range(-half_width - 1, half_width + 2):
		map.props.append({"asset": "gale_beam", "tile": center + Vector2i(column, 0)})


static func side_gate(map: MapDef, grid: Array[PackedStringArray], center: Vector2i) -> void:
	for y: int in range(center.y - 4, center.y + 5):
		var tile := Vector2i(center.x, y)
		map.props.append({"asset": "gale_pier" if absi(y - center.y) == 4 else "gale_side_beam",
			"tile": tile})
		if absi(y - center.y) == 4:
			MapBuilder.set_tile(grid, tile, "#")
			map.terrain_underlays[tile] = "g"


static func place_service(map: MapDef, grid: Array[PackedStringArray], tile: Vector2i,
		asset: String, title: String, action: String, line: String) -> void:
	MapBuilder.set_tile(grid, tile, ".")
	TianxuDistricts.fixture(map, grid, tile, asset, title, line, action)
