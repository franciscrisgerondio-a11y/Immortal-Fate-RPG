class_name GalehavenLayout
extends RefCounted

const SIZE := Vector2i(64, 64)
const PLAZA := Vector2i(32, 30)
const SOUTH_GATE := Rect2i(30, 48, 4, 3)
const BRIDGE_START := Vector2i(32, 54)
const GATE_ARRIVAL := Vector2i(32, 44)
const ROAD := ":"

static func apply(map: MapDef, plan: Dictionary) -> void:
	var grid := MapBuilder.blank(SIZE, "#")
	var used: Dictionary = {}
	for name: String in plan["spawns"]:
		map.spawns[name] = FixedMapAdapter.point(plan["spawns"][name])
	map.spawns["start"] = PLAZA + Vector2i.DOWN * 2
	map.spawns["arrival"] = map.spawns["south"]
	map.spawns["directory"] = PLAZA + Vector2i(-3, 0)
	map.spawns["rift"] = PLAZA + Vector2i(0, -2)

	for route: Array in GalehavenReference.ROUTES:
		for i: int in range(1, route[1].size()):
			line(grid, GalehavenReference.tile(route[1][i - 1]), GalehavenReference.tile(route[1][i]), route[0])
	# Leave through lanes beside the estate and alchemy door tiles.
	line(grid, Vector2i(7, 14), Vector2i(8, 14), 0)
	line(grid, Vector2i(8, 14), Vector2i(8, 17), 0)
	line(grid, Vector2i(46, 24), Vector2i(47, 26), 0)
	line(grid, Vector2i(47, 26), Vector2i(47, 31), 0)
	line(grid, Vector2i(8, 0), Vector2i(8, 5), 1)
	line(grid, Vector2i(8, 5), Vector2i(32, 5), 1)
	line(grid, Vector2i(32, 5), Vector2i(32, 12), 1)
	line(grid, Vector2i(32, 54), Vector2i(32, 63), 1)
	line(grid, Vector2i(0, 32), Vector2i(3, 32), 1)
	line(grid, Vector2i(0, 32), Vector2i(0, 40), 0)
	line(grid, Vector2i(0, 40), Vector2i(2, 40), 0)
	line(grid, Vector2i(61, 32), Vector2i(63, 32), 1)
	for key: String in plan["warps"]:
		var warp: Dictionary = plan["warps"][key].duplicate()
		var tile := Vector2i(int(key.get_slice(",", 0)), int(key.get_slice(",", 1)))
		var outward := FixedMapAdapter.point(warp["entry_direction"])
		warp["entry_direction"] = outward
		warp["road_lane"] = int(warp["road_lane"])
		map.warps[map.pos_key(tile)] = warp
		for depth: int in range(4):
			MapBuilder.set_tile(grid, tile - outward * depth, ROAD)
		if warp["road_lane"] == 0:
			map.spawns[warp["target_spawn"]] = tile - outward
	map.spawns["arrival"] = map.spawns["south"]
	map.spawns["start"] = PLAZA + Vector2i.DOWN * 2
	for title: String in GalehavenReference.DOORS:
		var placement: Array = GalehavenReference.DOORS[title]
		building(map, grid, title, GalehavenReference.tile(placement[0]),
			GalehavenReference.tile(placement[1]), used)

	MapBuilder.fill_rect(grid, Rect2i(29, 28, 7, 6), "g")
	MapBuilder.set_tile(grid, PLAZA, "R")
	MapBuilder.set_tile(grid, map.spawns["rift"], ROAD)
	used[PLAZA] = true
	for tile: Vector2i in map.spawns.values():
		used[tile] = true
	for room: String in map.locations:
		var location: Dictionary = map.locations[room]
		TianxuMaps._door(map, grid, location["door"], room, "arrival")
		used[location["door"]] = true
		used[location["outside"]] = true
	place_service(map, grid, Vector2i(29, 34), "bamboo_signpost", "Town Directory", "read",
		"Follow the paved lanes to every district. The rift array is in the civic plaza.")
	place_service(map, grid, Vector2i(35, 34), "lantern_tower_lit", "Lantern Network", "network",
		"The lantern connects Tianxu’s settlements.")
	place_service(map, grid, Vector2i(23, 43), "notice_board", "Notice Board", "notice",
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

	var bounds := GalehavenReference.ART_BOUNDS
	map.exterior_art.append({
		"bounds": Rect2i(Vector2i.ZERO, SIZE), "roof": Rect2(SOUTH_GATE),
		"art_offset": bounds.position, "streets": map.rows,
	})


static func building(map: MapDef, grid: Array[PackedStringArray], title: String, door: Vector2i,
		frontage: Vector2i, occupied: Dictionary) -> void:
	var name_text: String = "Library" if title == "Scripture and Dao Pavilion" else title
	var index: int = TianxuDistricts.CITY_BUILDINGS.find(name_text)
	if index < 0:
		index = TianxuDistricts.CITY_BUILDINGS.size() + map.locations.size()
	if occupied.has(door):
		door = FixedMapAdapter.nearest(grid, door, occupied, "#:")
	occupied[door] = true
	line(grid, door, frontage, 0)
	var outside := frontage
	if outside == door:
		outside = door + Vector2i.DOWN
		line(grid, door, outside, 0)
	occupied[outside] = true
	var room := "%s@%d" % [map.id, index]
	map.locations[room] = {"name": name_text, "door": door, "outside": outside}
	map.landmarks.append({"asset": "", "tile": door, "lot": Rect2i(door, Vector2i.ONE),
		"width": 1, "index": index, "painted": true, "source_name": title})


static func line(grid: Array[PackedStringArray], a: Vector2i, b: Vector2i, margin: int) -> void:
	var count := maxi(absi(b.x - a.x), absi(b.y - a.y))
	var previous := a
	for i: int in range(count + 1):
		var point := Vector2i(Vector2(a).lerp(Vector2(b), float(i) / maxi(1, count)).round())
		for center: Vector2i in [point, Vector2i(previous.x, point.y)]:
			var from := (center - Vector2i.ONE * margin).max(Vector2i.ZERO)
			var to := (center + Vector2i.ONE * (margin + 1)).min(SIZE)
			MapBuilder.fill_rect(grid, Rect2i(from, to - from), ROAD)
		previous = point


static func place_service(map: MapDef, grid: Array[PackedStringArray], tile: Vector2i,
		asset: String, title: String, action: String, line: String) -> void:
	MapBuilder.set_tile(grid, tile, ".")
	TianxuDistricts.fixture(map, grid, tile, asset, title, line, action)


# A ten-source-pixel house door occupies 28.29 world pixels at this scale.
const LOCAL_SCALE := 4
const WALK = preload("res://data/galehavenWalk.gd")
const SITES = preload("res://data/galehavenSites.json")

const ART_START := GalehavenReference.ART_BOUNDS.position * LOCAL_SCALE

static func foot_tile(pixel: Vector2) -> Vector2i:
	return ART_START + Vector2i((pixel * (LOCAL_SCALE / GalehavenReference.CELL) - OverworldArt.CELL_CONTACT).round())



static func local_tile(tile: Vector2i) -> Vector2i:
	return tile * LOCAL_SCALE + Vector2i(2, 2)


static func local_map(proxy: MapDef) -> MapDef:
	var city := MapDef.new()
	city.id = proxy.id
	city.display_name = proxy.display_name
	city.asset_id = proxy.asset_id
	city.biome = proxy.biome
	city.fixed_geography = true
	var grid := MapBuilder.blank(SIZE * LOCAL_SCALE, "#")
	for y in SIZE.y:
		for x in SIZE.x:
			var point := Vector2i(x, y)
			var code := proxy.get_tile_char(point)
			var ground := code if code not in ["D", "O", "R"] else ROAD
			MapBuilder.fill_rect(grid, Rect2i(point * LOCAL_SCALE, Vector2i.ONE * LOCAL_SCALE), ground)
			if code in ["O", "R"]:
				MapBuilder.set_tile(grid, local_tile(point), code)
	for y in WALK.ROWS.size():
		grid[y + ART_START.y] = WALK.ROWS[y].split("")
	# Join the four mainland approach strips to the openings in the art.
	MapBuilder.fill_rect(grid, Rect2i(126, 22, 4, 12), ROAD)
	MapBuilder.fill_rect(grid, Rect2i(126, 223, 6, 5), ROAD)
	var records := {}
	for site: Dictionary in SITES.data:
		records[site.name] = site
	for key in proxy.spawns:
		city.spawns[key] = local_tile(proxy.spawns[key])
	for key: String in proxy.warps:
		var warp: Dictionary = proxy.warps[key]
		var point := Vector2i(key.get_slice(",", 0).to_int(), key.get_slice(",", 1).to_int())
		if warp.has("road_lane"):
			var outward: Vector2i = warp["entry_direction"]
			if outward.x != 0:
				var lip := side_lip(outward, warp["road_lane"])
				city.warps[city.pos_key(lip)] = warp
				for depth in range(3):
					MapBuilder.set_tile(grid, lip - outward * depth, ROAD)
				if warp["road_lane"] == 0:
					city.spawns[warp["target_spawn"]] = lip - outward
				continue
			for lane in LOCAL_SCALE:
				var edge := point * LOCAL_SCALE
				edge += Vector2i(maxi(outward.x, 0), maxi(outward.y, 0)) * (LOCAL_SCALE - 1)
				edge += Vector2i(absi(outward.y), absi(outward.x)) * lane
				city.warps[city.pos_key(edge)] = warp
			continue
	for room in proxy.locations:
		var place: Dictionary = proxy.locations[room].duplicate()
		var title: String = place["name"]
		if title == "Library":
			title = "Scripture and Dao Pavilion"
		var record: Dictionary = records[title]
		var threshold := foot_tile(Vector2(record.x, record.y))
		var warp: Dictionary = proxy.warps[proxy.pos_key(place["door"])]
		var approach := threshold + Vector2i.DOWN
		city.warps[city.pos_key(threshold)] = warp
		place["door"] = threshold
		place["outside"] = approach
		city.locations[room] = place
	for place: Dictionary in city.locations.values():
		MapBuilder.set_tile(grid, place["door"], "D")
	var reserved := {}
	for place: Dictionary in city.locations.values():
		reserved[place["door"]] = true
		reserved[place["outside"]] = true
	for key in city.spawns:
		if key in ["north", "south", "east", "west", "arrival"]:
			continue
		city.spawns[key] = FixedMapAdapter.nearest(grid, city.spawns[key], reserved, ROAD)
	var rift: Vector2i = city.spawns["rift"]
	MapBuilder.set_tile(grid, rift, "R")
	reserved[rift] = true
	var number := 0
	for prop in proxy.props:
		var entry := prop.duplicate()
		var old: Vector2i = entry["tile"]
		var pos := _street_side(grid, local_tile(old), reserved)
		entry["tile"] = pos
		city.props.append(entry)
		if proxy.interactables.has(old):
			city.interactables[pos] = proxy.interactables[old]
		MapBuilder.set_tile(grid, pos, "O")
		reserved[pos] = true
	for npc in proxy.npcs:
		var entry := npc.duplicate()
		var district: Dictionary = SITES.data[(number * 13 + 3) % proxy.locations.size()]
		var pos := _street_side(grid, foot_tile(Vector2(district.x, district.y + 30)), reserved)
		entry["pos"] = pos
		reserved[pos] = true
		city.npcs.append(entry)
		number += 1
	for landmark in proxy.landmarks:
		var entry := landmark.duplicate()
		entry["tile"] = city.locations["%s@%d" % [city.id, entry["index"]]]["door"]
		entry["lot"] = Rect2i(entry["tile"], Vector2i.ONE)
		city.landmarks.append(entry)
	city.rows = MapBuilder.to_rows(grid)
	var art := proxy.exterior_art[0].duplicate()
	art["bounds"] = Rect2i(Vector2i.ZERO, SIZE * LOCAL_SCALE)
	art["art_offset"] *= LOCAL_SCALE
	art["magnification"] = LOCAL_SCALE
	city.exterior_art.append(art)
	return city

static func _street_side(grid: Array[PackedStringArray], start: Vector2i, reserved: Dictionary) -> Vector2i:
	# Keep a surrounding ring clear so stationary actors cannot sever a lane.
	for radius in range(1, 256):
		for y in range(-radius, radius + 1):
			for x in range(-radius, radius + 1):
				if maxi(absi(x), absi(y)) != radius:
					continue
				var point := start + Vector2i(x, y)
				if point.x < 1 or point.y < 1 or point.x >= 255 or point.y >= 255:
					continue
				var clear := true
				for dy in range(-1, 2):
					for dx in range(-1, 2):
						var cell := point + Vector2i(dx, dy)
						if reserved.has(cell) or grid[cell.y][cell.x] != ROAD:
							clear = false
				if clear:
					return point
	return Vector2i(-1, -1)

static func side_lip(outward: Vector2i, lane: int) -> Vector2i:
	var center := foot_tile(Vector2(0, 489))
	return Vector2i(0 if outward.x < 0 else SIZE.x * LOCAL_SCALE - 1, center.y + outward.x * lane)
