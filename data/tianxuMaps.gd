class_name TianxuMaps
extends RefCounted

const WORLD_ID: String = "tianxu_world"
const REGION_SIZE: int = 320
const CHUNK_SIZE: int = 32
const WORLD_SIZE: Vector2i = Vector2i(1280, 960)
const CITY_SIZE: Vector2i = Vector2i(64, 64)
const VILLAGE_SIZE: Vector2i = Vector2i(32, 32)
const DEPTH_SIDES: Array[int] = [45, 51, 55, 60, 64, 68, 75, 85, 101]
const BORDER_SIZE: Vector2i = Vector2i(20, 40)
const CARDINAL: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
const BIOMES: Dictionary = {
	"blade": [0.02, 0.20, 0.35, "Dust", "#905d47"],
	"spear": [0.13, 0.33, 0.54, "Fog", "#607f69"],
	"sword": [0.09, 0.26, 0.49, "Clear", "#717d98"],
	"fist": [0.03, 0.25, 0.26, "Wind", "#8b806f"],
	"palm": [0.17, 0.35, 0.53, "Rain", "#65846f"],
	"finger": [0.03, 0.23, 0.42, "Clear", "#907f90"],
	"fire": [0.08, 0.25, 0.39, "Ash", "#865953"],
	"water": [0.22, 0.37, 0.52, "Rain", "#5d8191"],
	"thunder": [0.03, 0.23, 0.45, "Storm", "#8c8357"],
	"wind": [0.02, 0.28, 0.66, "Wind", "#89966b"],
	"earth": [0.04, 0.25, 0.38, "Dust", "#907550"],
	"wood": [0.08, 0.31, 0.42, "Pollen", "#507b56"],
}
const FIELD_ARTS: Dictionary = {
	"f": ["blade", "Vine Cut"], "x": ["spear", "Vault"], "w": ["sword", "Sword Flight"],
	"b": ["fist", "Boulder Push"], "s": ["palm", "Wave Step"], "k": ["finger", "Seal Break"],
	"j": ["fire", "Burn Brush"], "i": ["water", "Frost Bridge"], "p": ["thunder", "Spark"],
	"u": ["wind", "Glide"], "c": ["earth", "Rock Smash"], "v": ["wood", "Sprout Bridge"],
}
const SCHOOL_BUILDINGS: Array[String] = [
	"School Hall", "Pillar Hall", "Dormitory East", "Dormitory West", "Library", "Alchemy House",
]
const CITY_BUILDINGS: Array[String] = [
	"Alchemist", "Meditation Hall", "Breakthrough Altar", "Clinic", "Inn", "General Shop",
	"Sparring Ring", "House 1", "House 2", "House 3", "House 4", "House 5", "House 6", "House 7",
	"House 8", "House 9",
]
const BUILDING_ART: Dictionary = {
	"Library": "building_academy", "Alchemy House": "building_alchemy_shop",
	"Alchemist": "building_alchemy_shop", "Meditation Hall": "building_lantern_shrine",
	"Breakthrough Altar": "building_lantern_shrine", "Clinic": "building_clinic",
	"Inn": "inn", "General Shop": "market_stall", "Sparring Ring": "building_academy",
	"Task Hall": "building_academy", "Village Shop": "market_stall",
}
const BEAST_PREFIXES: Array[String] = ["Ashgrass", "Hollowroot", "Glasshide", "Cinder", "Drowned", "Fangspine", "Whisper", "Voidtooth", "Throne"]
const CLANS: Array[String] = [
	"Galetalon hawk", "Stormhorn ram", "Thornback boar", "Gashfang wolf", "Briarhorn stag",
	"Lotus serpent", "Razorwing crane", "Stonehide ape", "Tidecoil eel", "Quakeback tortoise",
	"Needle spider", "Emberhide drake",
]

var seed_value: int
var places: Dictionary
var anchors: Dictionary = {}
var passes: Dictionary = {}
var _regions: Dictionary = {}
var _chunks: Dictionary = {}
var _elevation: FastNoiseLite
var _moisture: FastNoiseLite
var _entrances: Dictionary = {}


func _init(world_seed: int, settlements: Dictionary) -> void:
	seed_value = world_seed
	places = settlements
	_elevation = _noise("elevation", 48.0)
	_moisture = _noise("moisture", 64.0)
	_build_anchors()
	_build_passes()


func _seed_for(id: String) -> int:
	return seed_value ^ (id.hash() * 1664525)


func _rng(id: String) -> RandomNumberGenerator:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = _seed_for(id)
	return rng


func _noise(id: String, feature: float) -> FastNoiseLite:
	var noise: FastNoiseLite = FastNoiseLite.new()
	noise.seed = int(_seed_for(id) & 0x7fffffff)
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	noise.fractal_octaves = 3
	noise.frequency = 1.0 / feature
	return noise


static func dominion_at(tile: Vector2i) -> String:
	if not Rect2i(Vector2i.ZERO, WORLD_SIZE).has_point(tile):
		return ""
	return TianxuWorld.GRID[floori(tile.y / float(REGION_SIZE)) * 4 + floori(tile.x / float(REGION_SIZE))]


static func _origin(index: int) -> Vector2i:
	return Vector2i(index % 4, floori(index / 4.0)) * REGION_SIZE


func _build_anchors() -> void:
	for index: int in range(12):
		var school: String = TianxuWorld.GRID[index]
		var rng: RandomNumberGenerator = _rng(school + "/anchors")
		var center: Vector2i = Vector2i(160 + rng.randi_range(-20, 20), 160 + rng.randi_range(-20, 20))
		anchors[school + "_city"] = _origin(index) + center
		var phase: float = rng.randf_range(0.0, TAU)
		for village: int in range(3):
			var angle: float = phase + village * TAU / 3.0
			var point: Vector2i = center + Vector2i((Vector2.from_angle(angle) * rng.randi_range(85, 105)).round())
			point.x = clampi(point.x, 40, 259 if index % 4 == 3 else 279)
			point.y = clampi(point.y, 40, 279)
			anchors["%s_village%d" % [school, village + 1]] = _origin(index) + point
	for id: String in anchors:
		_entrances[anchors[id]] = {"target_map": id, "target_spawn": "arrival"}


func _build_passes() -> void:
	for index: int in range(12):
		var school: String = TianxuWorld.GRID[index]
		for axis: int in range(2):
			var neighbor_index: int = index + (1 if axis == 0 else 4)
			if (axis == 0 and index % 4 == 3) or neighbor_index >= 12:
				continue
			var neighbor: String = TianxuWorld.GRID[neighbor_index]
			var id: String = "pass_%s_%s" % [school, neighbor]
			var offset: int = 160 + posmod(id.hash(), 81) - 40
			var a: Vector2i = _origin(index) + (Vector2i(318, offset) if axis == 0 else Vector2i(offset, 318))
			var b: Vector2i = _origin(neighbor_index) + (Vector2i(1, offset) if axis == 0 else Vector2i(offset, 1))
			passes[id] = {"a": a, "b": b, "schools": [school, neighbor]}
			_entrances[a] = {"target_map": id, "target_spawn": "arrival_a"}
			_entrances[b] = {"target_map": id, "target_spawn": "arrival_b"}


func _terrain(tile: Vector2i, school: String) -> String:
	var biome: Array = BIOMES[school]
	var elevation: float = (_elevation.get_noise_2dv(Vector2(tile)) + 1.0) * 0.5
	var moisture: float = (_moisture.get_noise_2dv(Vector2(tile)) + 1.0) * 0.5
	if elevation < float(biome[0]) + 0.17:
		return "~"
	if elevation < float(biome[0]) + 0.25:
		return "s" if school != "fire" else "~"
	if elevation > float(biome[1]) + 0.55:
		return "#"
	if moisture > float(biome[2]) + 0.20:
		return "T"
	return "."


func _region(school: String) -> Dictionary:
	if not _regions.has(school):
		_regions[school] = _generate_routes(school)
	return _regions[school]


func _generate_routes(school: String) -> Dictionary:
	var index: int = TianxuWorld.GRID.find(school)
	var origin: Vector2i = _origin(index)
	var city: Vector2i = anchors[school + "_city"] - origin
	# Pathfinding at four-tile intervals keeps generation bounded; the path is then widened at tile scale.
	var search: AStarGrid2D = AStarGrid2D.new()
	search.region = Rect2i(0, 0, 80, 80)
	search.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	search.update()
	for y: int in range(80):
		for x: int in range(80):
			var p: Vector2i = Vector2i(x, y)
			var tile: String = _terrain(origin + p * 4, school)
			if tile in ["#", "~"]:
				search.set_point_solid(p)
			elif tile != ".":
				search.set_point_weight_scale(p, 3.0 if tile == "T" else 8.0)
	var roads: Dictionary = {}
	_stamp_route(roads, origin, city, city, 3)
	var villages: Array[Vector2i] = []
	for number: int in range(1, 4):
		var village: Vector2i = anchors["%s_village%d" % [school, number]] - origin
		villages.append(village)
		_connect_route(roads, search, origin, city, village, 3)
		_stamp_route(roads, origin, village, village, 3)
	for village: Vector2i in villages:
		var closest: Vector2i = city
		var best_distance: float = INF
		for other: Vector2i in villages:
			if other != village and village.distance_squared_to(other) < best_distance:
				closest = other
				best_distance = village.distance_squared_to(other)
		_connect_route(roads, search, origin, village, closest, 3)
	for pass_id: String in passes:
		var pass_data: Dictionary = passes[pass_id]
		var schools: Array = pass_data["schools"]
		if school in schools:
			var mouth: Vector2i = pass_data["a"] if school == schools[0] else pass_data["b"]
			_connect_route(roads, search, origin, city, mouth - origin, 4)
	return roads


func _connect_route(roads: Dictionary, search: AStarGrid2D, origin: Vector2i, start: Vector2i, goal: Vector2i, width: int) -> void:
	var start_cell: Vector2i = Vector2i(Vector2(start) / 4.0)
	var goal_cell: Vector2i = Vector2i(Vector2(goal) / 4.0)
	search.set_point_solid(start_cell, false)
	search.set_point_solid(goal_cell, false)
	var route: Array[Vector2i] = search.get_id_path(start_cell, goal_cell)
	var cursor: Vector2i = start
	for cell: Vector2i in route:
		cursor = _stamp_route(roads, origin, cursor, cell * 4, width)
	_stamp_route(roads, origin, cursor, goal, width)


func _stamp_route(roads: Dictionary, origin: Vector2i, start: Vector2i, goal: Vector2i, width: int) -> Vector2i:
	var cursor: Vector2i = start
	while true:
		var half: int = floori(width / 2.0)
		for y: int in range(-half, width - half):
			for x: int in range(-half, width - half):
				var local: Vector2i = cursor + Vector2i(x, y)
				if Rect2i(0, 0, REGION_SIZE, REGION_SIZE).has_point(local):
					roads[origin + local] = true
		if cursor == goal:
			break
		if cursor.x != goal.x:
			cursor.x += signi(goal.x - cursor.x)
		else:
			cursor.y += signi(goal.y - cursor.y)
	return cursor


func _chunk(chunk: Vector2i) -> Array[PackedStringArray]:
	if _chunks.has(chunk):
		return _chunks[chunk]
	var start: Vector2i = chunk * CHUNK_SIZE
	var school: String = dominion_at(start)
	var grid: Array[PackedStringArray] = MapBuilder.blank(Vector2i(CHUNK_SIZE, CHUNK_SIZE), "#")
	if school.is_empty():
		return grid
	var roads: Dictionary = _region(school)
	for y: int in range(CHUNK_SIZE):
		for x: int in range(CHUNK_SIZE):
			var local: Vector2i = Vector2i(x, y)
			var world_tile: Vector2i = start + local
			var tile: String = ":" if roads.has(world_tile) else _terrain(world_tile, school)
			if world_tile.x % REGION_SIZE in [0, REGION_SIZE - 1] or world_tile.y % REGION_SIZE in [0, REGION_SIZE - 1]:
				tile = "W" if world_tile.x == WORLD_SIZE.x - 1 else "#"
			if _entrances.has(world_tile):
				tile = "D"
			MapBuilder.set_tile(grid, local, tile)
	_chunks[chunk] = grid
	return grid


static func window_origin(center: Vector2i) -> Vector2i:
	var chunk_center: Vector2i = Vector2i(Vector2(center) / float(CHUNK_SIZE))
	var max_corner: Vector2i = Vector2i(Vector2(WORLD_SIZE) / float(CHUNK_SIZE)) - Vector2i(3, 3)
	return (chunk_center - Vector2i.ONE).clamp(Vector2i.ZERO, max_corner) * CHUNK_SIZE


func walk_window(center: Vector2i) -> MapDef:
	var map: MapDef = MapDef.new()
	map.id = WORLD_ID
	map.display_name = "Tianxu"
	var chunk_center: Vector2i = Vector2i(Vector2(center) / float(CHUNK_SIZE))
	map.world_origin = window_origin(center)
	var base_chunk: Vector2i = Vector2i(Vector2(map.world_origin) / float(CHUNK_SIZE))
	var grid: Array[PackedStringArray] = []
	for y: int in range(3):
		var first: Array[PackedStringArray] = _chunk(base_chunk + Vector2i(0, y))
		var second: Array[PackedStringArray] = _chunk(base_chunk + Vector2i(1, y))
		var third: Array[PackedStringArray] = _chunk(base_chunk + Vector2i(2, y))
		for row: int in range(CHUNK_SIZE):
			grid.append(first[row] + second[row] + third[row])
	for entrance: Vector2i in _entrances:
		var local: Vector2i = entrance - map.world_origin
		if Rect2i(0, 0, 96, 96).has_point(local):
			map.warps[map.pos_key(local)] = _entrances[entrance]
	_spawn_route_content(map, grid)
	var position_in_chunk: Vector2i = center - chunk_center * CHUNK_SIZE
	var forward: Vector2i = Vector2i(-1 if position_in_chunk.x < CHUNK_SIZE / 2.0 else 1, -1 if position_in_chunk.y < CHUNK_SIZE / 2.0 else 1)
	for offset: int in range(-2, 3):
		_prefetch_chunk(chunk_center + Vector2i(forward.x * 2, offset))
		_prefetch_chunk(chunk_center + Vector2i(offset, forward.y * 2))
	map.rows = MapBuilder.to_rows(grid)
	for chunk: Vector2i in _chunks.keys():
		if absi(chunk.x - chunk_center.x) >= 3 or absi(chunk.y - chunk_center.y) >= 3:
			_chunks.erase(chunk)
	return map


func _prefetch_chunk(chunk: Vector2i) -> void:
	if Rect2i(Vector2i.ZERO, Vector2i(Vector2(WORLD_SIZE) / float(CHUNK_SIZE))).has_point(chunk):
		_chunk(chunk)


func _spawn_route_content(map: MapDef, grid: Array[PackedStringArray]) -> void:
	for y: int in range(grid.size()):
		for x: int in range(grid[y].size()):
			var local: Vector2i = Vector2i(x, y)
			var global_tile: Vector2i = map.world_origin + local
			var code: String = grid[y][x]
			var chance: int = posmod(_seed_for("route/%d/%d" % [global_tile.x, global_tile.y]), 211)
			if code == "." and chance == 0:
				MapBuilder.set_tile(grid, local, "h")
			elif code == "." and chance < 12:
				var school: String = dominion_at(global_tile)
				for art: String in FIELD_ARTS:
					if FIELD_ARTS[art][0] == school and art != "s":
						MapBuilder.set_tile(grid, local, art)
						break
			elif code == ":" and chance == 1:
				var close_to_entrance: bool = false
				for direction: Vector2i in CARDINAL:
					if _entrances.has(global_tile + direction):
						close_to_entrance = true
				if close_to_entrance:
					continue
				var id: String = "duelist_%d_%d" % [global_tile.x, global_tile.y]
				map.npcs.append(_npc(id, "Traveling Disciple", local, "world_duelist"))


func settlement(id: String) -> MapDef:
	var place: Dictionary = places[id]
	var school: String = place["school"]
	var city: bool = place["city"]
	var size: Vector2i = CITY_SIZE if city else VILLAGE_SIZE
	var map: MapDef = MapDef.new()
	map.id = id
	map.display_name = place["name"]
	map.biome = school
	var grid: Array[PackedStringArray] = MapBuilder.blank(size, ".")
	MapBuilder.outline_rect(grid, Rect2i(Vector2i.ZERO, size), "#")
	var half: Vector2i = Vector2i(Vector2(size) / 2.0)
	var road_width: int = 4 if city else 3
	MapBuilder.fill_rect(grid, Rect2i(half.x - 1, 1, road_width, size.y - 2), ":")
	MapBuilder.fill_rect(grid, Rect2i(1, half.y - 1, size.x - 2, road_width), ":")
	var plaza: int = 16 if city else 7
	MapBuilder.fill_rect(grid, Rect2i(half - Vector2i.ONE * floori(plaza / 2.0), Vector2i.ONE * plaza), ":")
	var arrow: Vector2i = Vector2i(half.x, size.y - 1)
	for distance: int in range(4 if city else 2):
		var edge: Vector2i = [arrow, Vector2i(half.x, 0), Vector2i(0, half.y), Vector2i(size.x - 1, half.y)][distance]
		_door(map, grid, edge, WORLD_ID, id)
	var gate: Vector2i = half + Vector2i(3, -3) if city else half + Vector2i(2, -2)
	MapBuilder.set_tile(grid, gate, "R")
	map.spawns = {"arrival": arrow + Vector2i.UP, "start": half + Vector2i.DOWN, "rift": gate + Vector2i.DOWN}
	if city:
		_city_lots(map, grid)
		map.npcs.append(_npc("notice", "Notice Board", half + Vector2i(-5, -5), "world_notice"))
		map.npcs.append(_npc("lantern", "Lantern Tower", half + Vector2i(5, -5), "world_lantern"))
	else:
		_village_lots(map, grid)
	_place_settlement_props(map, grid, half, city)
	_populate(map, grid, school, city)
	map.rows = MapBuilder.to_rows(grid)
	return map


func _place_settlement_props(map: MapDef, grid: Array[PackedStringArray], center: Vector2i, city: bool) -> void:
	var fixtures: Dictionary = {
		"lotus_sword_shrine": Vector2i(-7, -3) if city else Vector2i(-3, -2),
		"bagua_stele": Vector2i(7, 4) if city else Vector2i(3, 2),
		"fountain": Vector2i(-5, 5) if city else Vector2i(-3, 3),
		"wayside_shrine": Vector2i(10, -3) if city else Vector2i(4, -3),
	}
	for asset: String in fixtures:
		var tile: Vector2i = center + Vector2i(fixtures[asset])
		if grid[tile.y][tile.x] not in [".", ":"]:
			continue
		MapBuilder.set_tile(grid, tile, "O")
		map.props.append({"asset": asset, "tile": tile})
	var bridge: Vector2i = center + Vector2i(-10 if city else -7, -5)
	# The bridge deck remains walkable between the two banks.
	for y: int in [-1, 1]:
		for x: int in range(-1, 2):
			if grid[bridge.y + y][bridge.x + x] != ".":
				return
	for x: int in range(-1, 2):
		if grid[bridge.y][bridge.x + x] != ".":
			return
	for y: int in [-1, 1]:
		for x: int in range(-1, 2):
			MapBuilder.set_tile(grid, bridge + Vector2i(x, y), "~")
	MapBuilder.fill_rect(grid, Rect2i(bridge + Vector2i.LEFT, Vector2i(3, 1)), "=")


func _city_lots(map: MapDef, grid: Array[PackedStringArray]) -> void:
	var rng: RandomNumberGenerator = _rng(map.id + "/city")
	var buildings: Array[String] = SCHOOL_BUILDINGS.duplicate()
	buildings.append_array(CITY_BUILDINGS)
	for index: int in range(buildings.size()):
		var x: int = index % 6
		var y: int = floori(index / 6.0)
		var origin: Vector2i = Vector2i([3, 12, 21, 37, 46, 55][x], [4, 17, 40, 53][y])
		origin += Vector2i(rng.randi_range(0, 1), rng.randi_range(0, 2))
		_lot(map, grid, origin, Vector2i(rng.randi_range(5, 7), rng.randi_range(5, 7)), index, buildings[index])


func _village_lots(map: MapDef, grid: Array[PackedStringArray]) -> void:
	var rng: RandomNumberGenerator = _rng(map.id + "/village")
	var lots: Array[String] = ["Task Hall", "Village Shop", "House 1", "House 2", "House 3"]
	for extra: int in range(rng.randi_range(0, 2)):
		lots.append("House %d" % (extra + 4))
	var positions: Array[Vector2i] = [Vector2i(4, 5), Vector2i(22, 5), Vector2i(4, 21), Vector2i(22, 21), Vector2i(10, 5), Vector2i(10, 21), Vector2i(22, 12)]
	for index: int in range(lots.size()):
		_lot(map, grid, positions[index], Vector2i(5, 4), index, lots[index])
	map.npcs.append(_npc("meditation", "Meditation Teacher", Vector2i(12, 19), "campaign_meditation"))


func _lot(map: MapDef, grid: Array[PackedStringArray], start: Vector2i, size: Vector2i, index: int, building: String) -> void:
	var tile: Vector2i = start + Vector2i(size.x / 2, size.y - 1)
	var interior_id: String = "%s@%d" % [map.id, index]
	var shop: bool = building in ["Village Shop", "General Shop", "Alchemist"]
	var width: int = 3 if shop or building.begins_with("House") else mini(size.x, 6)
	var depth: int = 2 if shop else 3
	var footprint: Rect2i = Rect2i(tile - Vector2i(width / 2, depth - 1), Vector2i(width, depth))
	MapBuilder.fill_rect(grid, footprint, "#")
	MapBuilder.set_tile(grid, tile + Vector2i.DOWN, ":")
	map.landmarks.append({
		"asset": BUILDING_ART.get(building, "building_" + map.biome), "tile": tile, "lot": footprint,
		"width": width,
	})
	map.locations[interior_id] = {"name": building, "outside": tile + Vector2i.DOWN}
	_door(map, grid, tile, interior_id, "arrival")


func _populate(map: MapDef, grid: Array[PackedStringArray], school: String, city: bool) -> void:
	var rng: RandomNumberGenerator = _rng(map.id + "/people")
	var target: int = rng.randi_range(40, 56) if city else rng.randi_range(8, 14)
	var used: Dictionary = {}
	for entry: Dictionary in map.npcs:
		used[entry["pos"]] = true
	var family: Array[String] = ["Luo", "Fang", "Xu", "Ren", "Wei", "Xie", "Zhou", "He", "Yan", "Su", "Yu", "Gao"]
	var names: Array[String] = ["Jin", "Ning", "An", "Hua", "Ming", "Luo", "Chen", "Lan", "Yun", "Bai", "Qiu", "Heng", "Shao", "Xi", "Zhen", "Rui", "Ying", "Ping", "Fei", "Qing"]
	var school_index: int = TianxuWorld.GRID.find(school)
	var place_index: int = int(places[map.id]["index"])
	var district: int = school_index * 4 + place_index
	var resident_start: int = map.npcs.size()
	var center: Vector2i = Vector2i(grid[0].size(), grid.size()) / 2
	var near_plaza: Vector2i = center + (Vector2i(9, 4) if city else Vector2i(5, 4))
	while map.npcs.size() < target:
		var tile: Vector2i = Vector2i(rng.randi_range(2, grid[0].size() - 3), rng.randi_range(2, grid.size() - 3))
		if map.npcs.size() == resident_start and grid[near_plaza.y][near_plaza.x] == "." and not used.has(near_plaza):
			tile = near_plaza
		if grid[tile.y][tile.x] != "." or used.has(tile):
			continue
		used[tile] = true
		var n: int = map.npcs.size()
		var serial: int = district * 56 + n
		var name_text: String = "%s %s%s" % [family[serial % 12], names[floori(serial / 12.0) % 12], names[floori(serial / 144.0)]]
		var entry: Dictionary = _npc("%s_npc_%d" % [map.id, n], name_text, tile, "")
		entry["portrait_serial"] = serial
		entry["dialogue"] = ["The roads are clear near %s." % map.display_name, "%s holds the Lanterns with the other schools." % TianxuWorld.DOMINIONS[school][0]]
		map.npcs.append(entry)


func interior(id: String, outside: MapDef) -> MapDef:
	var building: Dictionary = outside.locations[id]
	var name_text: String = building["name"]
	var map: MapDef = MapDef.new()
	map.id = id
	map.display_name = name_text
	map.biome = outside.biome
	var size: Vector2i = Vector2i(16, 12)
	if name_text in ["School Hall", "Pillar Hall"]:
		size = Vector2i(24, 16)
	elif name_text.begins_with("House"):
		var houses: Array[Vector2i] = [Vector2i(10, 8), Vector2i(14, 10), Vector2i(18, 12)]
		size = houses[posmod(id.hash(), houses.size())]
	var grid: Array[PackedStringArray] = MapBuilder.blank(size, ".")
	MapBuilder.outline_rect(grid, Rect2i(Vector2i.ZERO, size), "#")
	var door: Vector2i = Vector2i(floori(size.x / 2.0), size.y - 1)
	_door(map, grid, door, outside.id, "interior_exit")
	map.spawns["arrival"] = door + Vector2i.UP
	var roles: Dictionary = {
		"School Hall": "campaign_instructor", "Pillar Hall": "campaign_pillar",
		"Task Hall": "campaign_village", "Village Shop": "campaign_shop", "General Shop": "campaign_shop",
		"Alchemist": "campaign_shop", "Alchemy House": "campaign_shop", "Breakthrough Altar": "campaign_altar",
		"Meditation Hall": "campaign_meditation", "Inn": "campaign_rest", "Clinic": "campaign_rest",
		"Sparring Ring": "campaign_sparring",
	}
	if roles.has(name_text):
		var person: String = "Task Giver" if name_text == "Task Hall" else name_text
		if name_text == "School Hall":
			person = TianxuWorld.DOMINIONS[outside.biome][6]
		elif name_text == "Pillar Hall":
			person = TianxuWorld.DOMINIONS[outside.biome][5]
		var service: Dictionary = _npc("service", person, Vector2i(door.x, 3), roles[name_text])
		var service_art: Dictionary = {
			"Alchemist": "alchemist", "Alchemy House": "alchemist", "Clinic": "clinic_healer",
			"Inn": "inn_keeper", "Pillar Hall": person.to_lower().replace(" ", "_"),
		}
		if service_art.has(name_text):
			service["asset_id"] = service_art[name_text]
		map.npcs.append(service)
	if name_text in ["School Hall", "Pillar Hall", "Alchemy House", "Breakthrough Altar", "Meditation Hall"]:
		for x: int in [door.x - 3, door.x + 3]:
			var fixture: Vector2i = Vector2i(x, 2)
			MapBuilder.set_tile(grid, fixture, "O")
			map.props.append({"asset": "incense_censer", "tile": fixture})
	map.rows = MapBuilder.to_rows(grid)
	return map


func border_pass(id: String) -> MapDef:
	var map: MapDef = MapDef.new()
	var pass_data: Dictionary = passes[id]
	var schools: Array = pass_data["schools"]
	map.id = id
	map.display_name = "%s–%s Pass" % [str(schools[0]).capitalize(), str(schools[1]).capitalize()]
	map.biome = schools[0]
	map.exit_biome = schools[1]
	var grid: Array[PackedStringArray] = MapBuilder.blank(BORDER_SIZE, ".")
	MapBuilder.outline_rect(grid, Rect2i(Vector2i.ZERO, BORDER_SIZE), "#")
	for y: int in range(1, BORDER_SIZE.y - 1):
		var left_cliff: int = 2 + roundi(sin(float(y) * 0.36) + 1.0)
		var right_cliff: int = 2 + roundi(cos(float(y) * 0.41) + 1.0)
		MapBuilder.fill_rect(grid, Rect2i(0, y, left_cliff, 1), "#")
		MapBuilder.fill_rect(grid, Rect2i(BORDER_SIZE.x - right_cliff, y, right_cliff, 1), "#")
		var road_width: int = mini(4, 1 + mini(y, BORDER_SIZE.y - 1 - y))
		var road_start: int = 10 - road_width / 2
		MapBuilder.fill_rect(grid, Rect2i(road_start, y, road_width, 1), ":")
	_door(map, grid, Vector2i(10, 0), WORLD_ID, "pass_b")
	_door(map, grid, Vector2i(10, 39), WORLD_ID, "pass_a")
	map.spawns = {"arrival_a": Vector2i(10, 37), "arrival_b": Vector2i(10, 2)}
	map.npcs = [
		_npc("guard_a", "Pass Guard", Vector2i(7, 31), "world_guard"),
		_npc("guard_b", "Pass Warden", Vector2i(12, 10), "world_guard"),
		_npc(id + "_duelist", "Pass Duelist", Vector2i(7, 19), "world_duelist"),
	]
	map.rows = MapBuilder.to_rows(grid)
	return map


func depth_map(zone: int, depth: int) -> MapDef:
	var map: MapDef = MapDef.new()
	map.id = "maw_%d_%d" % [zone, depth]
	map.display_name = "%s · Depth %d" % [TianxuWorld.MAW_NAMES[zone], depth]
	map.biome = "maw"
	var size: int = DEPTH_SIDES[zone]
	var dims: Vector2i = Vector2i(size, size)
	var grid: Array[PackedStringArray] = MapBuilder.blank(dims, ".")
	var noise: FastNoiseLite = _noise(map.id, 12.0)
	var rng: RandomNumberGenerator = _rng(map.id)
	for y: int in range(1, size - 1):
		for x: int in range(1, size - 1):
			var tile: Vector2i = Vector2i(x, y)
			var value: float = noise.get_noise_2dv(Vector2(tile))
			var code: String = "."
			if zone == 7:
				code = "~" if value < -0.12 else "."
			elif zone in [3, 5, 6, 8]:
				code = "#" if value < -0.16 else "."
			elif value < -0.24:
				code = "~"
			if code == "." and value > 0.25:
				code = "m"
			MapBuilder.set_tile(grid, tile, code)
	match zone:
		3, 5:
			_shape_cave(grid, rng)
		6:
			_shape_ruins(grid)
		7:
			_shape_islands(grid, rng)
		8:
			_shape_throne(grid)
	if zone in [3, 5]:
		for y: int in range(1, size - 1):
			for x: int in range(1, size - 1):
				if grid[y][x] == "." and noise.get_noise_2dv(Vector2(x, y)) > 0.25:
					grid[y][x] = "m"
	MapBuilder.outline_rect(grid, Rect2i(Vector2i.ZERO, dims), "#")
	var stem: int = floori(size / 2.0)
	MapBuilder.fill_rect(grid, Rect2i(stem - 1, 2, 3, size - 4), ".")
	MapBuilder.fill_rect(grid, Rect2i(stem - 3, size - 9, 7, 7), ".")
	var anchor: Vector2i = Vector2i(stem, size - 5)
	MapBuilder.set_tile(grid, anchor, "R")
	map.spawns["arrival"] = anchor + Vector2i.UP
	var arrival: Vector2i = map.spawns["arrival"]
	var reachable: Dictionary = {arrival: true}
	var frontier: Array[Vector2i] = [arrival]
	var cursor: int = 0
	while cursor < frontier.size():
		var current: Vector2i = frontier[cursor]
		cursor += 1
		for direction: Vector2i in CARDINAL:
			var next: Vector2i = current + direction
			if not reachable.has(next) and grid[next.y][next.x] in [".", "m", "R"]:
				reachable[next] = true
				frontier.append(next)
	var count: int = clampi(floori(reachable.size() / 150.0), 8, 60)
	var placed: Dictionary = {}
	for index: int in range(count):
		for attempt: int in range(30):
			var pos: Vector2i = Vector2i(rng.randi_range(2, size - 3), rng.randi_range(2, size - 11))
			if not reachable.has(pos) or placed.has(pos) or pos.x == stem:
				continue
			placed[pos] = true
			var roll: int = index % 3
			var clan: int = (zone * 3 + depth + roll) % CLANS.size()
			var beast: Dictionary = _npc("%s_beast_%d" % [map.id, index], "%s %s" % [BEAST_PREFIXES[zone], CLANS[clan]], pos, "maw_beast")
			beast["beast_roll"] = roll
			beast["asset_id"] = TianxuWorld.BEAST_ART[clan]
			map.npcs.append(beast)
			break
	if depth == 10 and zone != 8:
		var enemy: EnemyGenome = TianxuWorld.hunt_enemy(zone, depth, 0)
		var lord: Dictionary = _npc(map.id + "_lord", enemy.display_name, Vector2i(stem, 3), "maw_lord")
		lord["asset_id"] = enemy.asset_id
		map.npcs.append(lord)
	map.rows = MapBuilder.to_rows(grid)
	return map


func _shape_cave(grid: Array[PackedStringArray], rng: RandomNumberGenerator) -> void:
	var size: int = grid.size()
	for y: int in range(size):
		for x: int in range(size):
			grid[y][x] = "#" if rng.randf() < 0.45 else "."
	for pass_number: int in range(4):
		var next_grid: Array[PackedStringArray] = MapBuilder.blank(Vector2i(size, size), "#")
		for y: int in range(1, size - 1):
			for x: int in range(1, size - 1):
				var walls: int = 0
				for dy: int in range(-1, 2):
					for dx: int in range(-1, 2):
						if (dx != 0 or dy != 0) and grid[y + dy][x + dx] == "#":
							walls += 1
				next_grid[y][x] = "#" if walls >= 5 else "."
		grid.assign(next_grid)
	MapBuilder.fill_rect(grid, Rect2i(1, floori(size / 2.0), size - 2, 2), ".")


func _shape_ruins(grid: Array[PackedStringArray]) -> void:
	var side: int = grid.size()
	MapBuilder.fill_rect(grid, Rect2i(0, 0, side, side), "#")
	for y: int in range(2, side - 9, 12):
		for x: int in range(2, side - 9, 12):
			MapBuilder.fill_rect(grid, Rect2i(x, y, 9, 8), ".")
			MapBuilder.fill_rect(grid, Rect2i(x + 4, y + 8, 1, 4), ".")
		MapBuilder.fill_rect(grid, Rect2i(2, y + 6, side - 4, 2), "m")


func _shape_islands(grid: Array[PackedStringArray], rng: RandomNumberGenerator) -> void:
	var side: int = grid.size()
	var center: int = floori(side / 2.0)
	MapBuilder.fill_rect(grid, Rect2i(0, 0, side, side), "~")
	for y: int in range(8, side - 8, 15):
		for direction: int in [-1, 1]:
			var x: int = center + direction * rng.randi_range(13, 29)
			MapBuilder.fill_rect(grid, Rect2i(x - 4, y - 4, 9, 9), ".")
			MapBuilder.fill_rect(grid, Rect2i(mini(x, center), y, absi(x - center) + 1, 2), ".")


func _shape_throne(grid: Array[PackedStringArray]) -> void:
	var side: int = grid.size()
	var center: int = floori(side / 2.0)
	MapBuilder.fill_rect(grid, Rect2i(0, 0, side, side), "#")
	MapBuilder.fill_rect(grid, Rect2i(center - 10, 4, 21, 18), "m")
	for y: int in [26, 48, 72]:
		MapBuilder.fill_rect(grid, Rect2i(center - 22, y, 45, 8), ".")


static func _door(map: MapDef, grid: Array[PackedStringArray], tile: Vector2i, target: String, spawn: String) -> void:
	MapBuilder.set_tile(grid, tile, "D")
	map.warps[map.pos_key(tile)] = {"target_map": target, "target_spawn": spawn}


static func _npc(id: String, name_text: String, pos: Vector2i, role: String) -> Dictionary:
	return {"id": id, "name": name_text, "pos": pos, "role": role, "facing": Vector2i.DOWN}
