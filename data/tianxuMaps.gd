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
const LAYOUT_SEED: int = 740234
const CARDINAL: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
const TOWN_GATES: Dictionary = {
	"north": Vector2i.UP, "east": Vector2i.RIGHT, "south": Vector2i.DOWN, "west": Vector2i.LEFT,
}
const BIOMES: Dictionary = {
	"blade": ["Dust", "#905d47"],
	"spear": ["Fog", "#607f69"],
	"sword": ["Clear", "#717d98"],
	"fist": ["Wind", "#8b806f"],
	"palm": ["Rain", "#65846f"],
	"finger": ["Clear", "#907f90"],
	"fire": ["Ash", "#865953"],
	"water": ["Rain", "#5d8191"],
	"thunder": ["Storm", "#8c8357"],
	"wind": ["Wind", "#89966b"],
	"earth": ["Dust", "#907550"],
	"wood": ["Pollen", "#507b56"],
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
	"Clinic": "facade_clinic", "Alchemy House": "facade_clinic", "Alchemist": "facade_clinic",
	"Inn": "facade_inn", "General Shop": "facade_house", "Village Shop": "facade_house",
	"Dormitory East": "facade_house", "Dormitory West": "facade_house",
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
var _region_rows: Dictionary[String, Array] = {}
var _chunks: Dictionary = {}
var _terrain_generator: TerrainGenerator
var _entrances: Dictionary = {}


func _init(world_seed: int, settlements: Dictionary) -> void:
	seed_value = world_seed
	places = settlements
	_terrain_generator = TerrainGenerator.new(LAYOUT_SEED)
	_build_anchors()
	_build_passes()


func _seed_for(id: String) -> int:
	return LAYOUT_SEED ^ (id.hash() * 1664525)


func _rng(id: String) -> RandomNumberGenerator:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = _seed_for(id)
	return rng


static func dominion_at(tile: Vector2i) -> String:
	if not Rect2i(Vector2i.ZERO, WORLD_SIZE).has_point(tile):
		return ""
	return TianxuWorld.GRID[floori(tile.y / float(REGION_SIZE)) * 4 + floori(tile.x / float(REGION_SIZE))]


static func _origin(index: int) -> Vector2i:
	return Vector2i(index % 4, floori(index / 4.0)) * REGION_SIZE


func _build_anchors() -> void:
	for index: int in range(12):
		var school: String = TianxuWorld.GRID[index]
		var rng: RandomNumberGenerator = RandomNumberGenerator.new()
		rng.seed = Config.DEFAULT_GAME_SEED ^ ((school + "/anchors").hash() * 1664525)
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


func _build_region(school: String) -> Array[String]:
	var index: int = TianxuWorld.GRID.find(school)
	var origin: Vector2i = _origin(index)
	var city: Vector2i = anchors[school + "_city"] - origin
	var terrain: Array[PackedStringArray] = MapBuilder.blank(Vector2i.ONE * REGION_SIZE, ".")
	TianxuLandscape.paint(terrain, school)
	MapBuilder.fill_rect(terrain, Rect2i(city - CITY_SIZE / 2, CITY_SIZE), ".")
	var villages: Array[Vector2i] = []
	for number: int in range(1, 4):
		var village: Vector2i = anchors["%s_village%d" % [school, number]] - origin
		villages.append(village)
		MapBuilder.fill_rect(terrain, Rect2i(village - VILLAGE_SIZE / 2, VILLAGE_SIZE), ".")
	var landmark: Vector2i = city + TianxuDistricts.LANDMARK_OFFSET
	TianxuLandscape.frame_approach(terrain, city, school, landmark)
	MapBuilder.outline_rect(terrain, Rect2i(Vector2i.ZERO, Vector2i.ONE * REGION_SIZE), "#")
	if origin.x + REGION_SIZE == WORLD_SIZE.x:
		MapBuilder.fill_rect(terrain, Rect2i(REGION_SIZE - 1, 0, 1, REGION_SIZE), "W")

	var search: AStarGrid2D = AStarGrid2D.new()
	search.region = Rect2i(0, 0, REGION_SIZE, REGION_SIZE)
	search.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	search.default_compute_heuristic = AStarGrid2D.HEURISTIC_MANHATTAN
	search.default_estimate_heuristic = AStarGrid2D.HEURISTIC_MANHATTAN
	search.update()
	for y: int in range(REGION_SIZE):
		var row: PackedStringArray = terrain[y]
		for x: int in range(REGION_SIZE):
			match row[x]:
				"#", "~", "O", "W": search.set_point_solid(Vector2i(x, y))
				"F": search.set_point_weight_scale(Vector2i(x, y), 3.0)
				"s": search.set_point_weight_scale(Vector2i(x, y), 8.0)
	var roads: Dictionary = {}
	_stamp_route(roads, origin, city, city + Vector2i(0, 10), 3)
	for plaza: Vector2i in [city] + villages:
		# The portal has a walkable apron on all four sides.
		_stamp_route(roads, origin, plaza + Vector2i(0, -2), plaza + Vector2i(0, 2), 3)
	var waypoint: Vector2i = city + Vector2i(0, TianxuDistricts.LANDMARK_OFFSET.y)
	_stamp_route(roads, origin, city, waypoint, 2)
	_stamp_route(roads, origin, waypoint, landmark, 2)
	MapBuilder.fill_rect(terrain, Rect2i(landmark - Vector2i(2, 1), Vector2i(5, 4)), ":")
	for village: Vector2i in villages:
		_connect_route(roads, search, origin, city, village, 3)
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
	for world_tile: Vector2i in roads:
		if not _is_region_edge(world_tile):
			var local: Vector2i = world_tile - origin
			var code: String = terrain[local.y][local.x]
			if code in ["s", "~"]:
				if roads[world_tile]:
					MapBuilder.set_tile(terrain, local, ":" if school == "fire" else "=")
			else:
				MapBuilder.set_tile(terrain, local, ":")
	var region: Rect2i = Rect2i(origin, Vector2i.ONE * REGION_SIZE)
	for world_tile: Vector2i in _entrances:
		if region.has_point(world_tile):
			MapBuilder.set_tile(terrain, world_tile - origin, "D")
	TianxuLandscape.plant_trees(terrain)
	return MapBuilder.to_rows(terrain)


func _connect_route(roads: Dictionary, search: AStarGrid2D, origin: Vector2i, start: Vector2i, goal: Vector2i, width: int) -> void:
	search.set_point_solid(start, false)
	search.set_point_solid(goal, false)
	var route: Array[Vector2i] = search.get_id_path(start, goal)
	# Reuse the direct route fallback when cliffs or deep water split the search area.
	if route.is_empty():
		_stamp_route(roads, origin, start, goal, width)
		return
	var cursor: Vector2i = start
	for cell: Vector2i in route:
		cursor = _stamp_route(roads, origin, cursor, cell, width)
	_stamp_route(roads, origin, cursor, goal, width)


func _stamp_route(roads: Dictionary, origin: Vector2i, start: Vector2i, goal: Vector2i, width: int) -> Vector2i:
	var cursor: Vector2i = start
	while true:
		var half: int = floori(width / 2.0)
		for y: int in range(-half, width - half):
			for x: int in range(-half, width - half):
				var local: Vector2i = cursor + Vector2i(x, y)
				if Rect2i(0, 0, REGION_SIZE, REGION_SIZE).has_point(local):
					roads.get_or_add(origin + local, false)
		roads[origin + cursor] = true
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
	if school.is_empty():
		return MapBuilder.blank(Vector2i(CHUNK_SIZE, CHUNK_SIZE), "#")
	if not _region_rows.has(school):
		_region_rows[school] = _build_region(school)
	var rows: Array[String] = _region_rows[school]
	var local: Vector2i = Vector2i(start.x % REGION_SIZE, start.y % REGION_SIZE)
	var grid: Array[PackedStringArray] = []
	for y: int in range(local.y, local.y + CHUNK_SIZE):
		grid.append(rows[y].substr(local.x, CHUNK_SIZE).split(""))
	_chunks[chunk] = grid
	return grid


static func _is_region_edge(tile: Vector2i) -> bool:
	return tile.x % REGION_SIZE in [0, REGION_SIZE - 1] or tile.y % REGION_SIZE in [0, REGION_SIZE - 1]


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


func _bake_maw_elevation(map: MapDef, noise: FastNoiseLite) -> void:
	var width: int = map.get_width()
	map.elevation_bands.resize(width * map.get_height())
	for y: int in range(map.get_height()):
		var row: String = map.rows[y]
		for x: int in range(width):
			var code: String = row[x]
			if code not in [".", "m", "~"]:
				continue
			var elevation: float = (noise.get_noise_2d(x, y) + 1.0) * 0.5
			var low: float = 0.29 if code == "~" else 0.48
			var high: float = 0.36 if code == "~" else 0.56
			if elevation < low:
				map.elevation_bands[y * width + x] = MapDef.Elevation.LOW
			elif elevation >= high:
				map.elevation_bands[y * width + x] = MapDef.Elevation.HIGH


func _prefetch_chunk(chunk: Vector2i) -> void:
	if Rect2i(Vector2i.ZERO, Vector2i(Vector2(WORLD_SIZE) / float(CHUNK_SIZE))).has_point(chunk):
		_chunk(chunk)


func _spawn_route_content(map: MapDef, grid: Array[PackedStringArray]) -> void:
	var bounds: Rect2i = Rect2i(Vector2i.ZERO, Vector2i(grid[0].size(), grid.size()))
	for id: String in anchors:
		var anchor: Vector2i = anchors[id]
		var local: Vector2i = anchor - map.world_origin
		var sign: Vector2i = local + Vector2i(-2, 2)
		if bounds.has_point(sign):
			var place: Dictionary = places[id]
			var city_name: String = places[str(place["school"]) + "_city"]["name"]
			var line: String = "Follow the stone roads to the villages and the neighboring passes." if place["city"] else "The main road leads to %s." % city_name
			TianxuDistricts.fixture(map, grid, sign, "bamboo_signpost", place["name"], line)
		var herb: Vector2i = local + Vector2i(-5, 5)
		if bounds.has_point(herb) and grid[herb.y][herb.x] == ".":
			MapBuilder.set_tile(grid, herb, "h")
		var obstacle: Vector2i = local + Vector2i(7, -5)
		if bounds.has_point(obstacle) and grid[obstacle.y][obstacle.x] == ".":
			var school: String = dominion_at(anchor)
			for art: String in FIELD_ARTS:
				if FIELD_ARTS[art][0] == school and art != "s":
					MapBuilder.set_tile(grid, obstacle, art)
					break
		var duelist: Vector2i = local + Vector2i(1, 8)
		if id.ends_with("_city") and bounds.has_point(duelist):
			map.npcs.append(_npc(id + "_duelist", "Traveling Disciple", duelist, "world_duelist"))
		if id.ends_with("_city"):
			var feature: Array = TianxuDistricts.ROUTE_LANDMARKS[places[id]["school"]]
			var court: Vector2i = local + TianxuDistricts.LANDMARK_OFFSET
			var monument: Vector2i = court + Vector2i(1, -1)
			if bounds.has_point(monument):
				TianxuDistricts.fixture(map, grid, monument, feature[1], feature[0], feature[2])
			var cache: Vector2i = court + Vector2i(1, 2)
			if bounds.has_point(cache):
				map.pickups.append({
					"pos": cache, "flag_id": id + "_waypoint_supplies", "item_id": "world_herb",
					"count": 2, "message": "Found two spirit herbs in the waystation's supply chest.",
				})
	for pass_id: String in passes:
		var pass_data: Dictionary = passes[pass_id]
		var toward_b: Vector2i = Vector2i(pass_data["b"] - pass_data["a"]).sign()
		var alongside: Vector2i = Vector2i(-toward_b.y, toward_b.x)
		for is_a: bool in [true, false]:
			var inside: Vector2i = -toward_b if is_a else toward_b
			var mouth: Vector2i = pass_data["a" if is_a else "b"]
			var sign: Vector2i = mouth + inside + alongside * 3 - map.world_origin
			if bounds.has_point(sign):
				var neighbor: String = pass_data["schools"][1 if is_a else 0]
				TianxuDistricts.fixture(map, grid, sign, "bamboo_signpost", "%s Border Pass" % neighbor.capitalize(),
					"Beyond the pass is %s. Entering a Border Pass uses one action slot." % places[neighbor + "_city"]["name"])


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
	MapBuilder.fill_rect(grid, Rect2i(half.x - 1, 1, 3, size.y - 2), ":")
	MapBuilder.fill_rect(grid, Rect2i(1, half.y - 1, size.x - 2, 3), ":")
	MapBuilder.fill_rect(grid, Rect2i(half - Vector2i(3, 2), Vector2i(7, 5)), ":")
	for side: String in TOWN_GATES:
		var direction: Vector2i = TOWN_GATES[side]
		var edge: Vector2i = half + direction * (half.x - (1 if direction.x + direction.y > 0 else 0))
		_door(map, grid, edge, WORLD_ID, side)
		map.spawns[side] = edge - direction
		var sideways: Vector2i = Vector2i(direction.y, -direction.x) * 2
		TianxuDistricts.fixture(map, grid, edge - direction * 2 + sideways, "bamboo_signpost",
			"%s Gate" % side.capitalize(), "This gate leads to the %s road outside %s." % [side, map.display_name])
	var gate: Vector2i = half + Vector2i(3, -3) if city else half + Vector2i(2, -2)
	map.spawns["arrival"] = map.spawns["south"]
	map.spawns["start"] = half + Vector2i.DOWN
	map.spawns["rift"] = gate + Vector2i.DOWN
	TianxuDistricts.paint(map, grid, city, place["index"])
	if city:
		_city_lots(map, grid)
	else:
		_village_lots(map, grid)
	_populate(map, grid, school, city)
	map.rows = MapBuilder.to_rows(grid)
	return map


func _city_lots(map: MapDef, grid: Array[PackedStringArray]) -> void:
	var buildings: Array[String] = SCHOOL_BUILDINGS.duplicate()
	buildings.append_array(CITY_BUILDINGS)
	var rows: Array[int] = [5, 17, 39, 52]
	for y: int in rows:
		MapBuilder.fill_rect(grid, Rect2i(5, y + 5, 53 if y < 52 else 46, 1), ":")
	for index: int in range(buildings.size()):
		var x: int = index % 6
		var y: int = floori(index / 6.0)
		var origin: Vector2i = Vector2i([5, 13, 21, 37, 45, 53][x], rows[y])
		_lot(map, grid, origin, Vector2i(6, 5), index, buildings[index])


func _village_lots(map: MapDef, grid: Array[PackedStringArray]) -> void:
	var lots: Array[String] = ["Task Hall", "Village Shop", "House 1", "House 2", "House 3", "House 4", "House 5"]
	var positions: Array[Vector2i] = [Vector2i(4, 5), Vector2i(22, 5), Vector2i(4, 21), Vector2i(22, 21), Vector2i(10, 5), Vector2i(10, 21), Vector2i(16, 21)]
	for y: int in [9, 25]:
		MapBuilder.fill_rect(grid, Rect2i(4, y, 24, 1), ":")
	for index: int in range(lots.size()):
		_lot(map, grid, positions[index], Vector2i(5, 4), index, lots[index])
	map.npcs.append(_npc("meditation", "Meditation Teacher", Vector2i(12, 19), "campaign_meditation"))


func _lot(map: MapDef, grid: Array[PackedStringArray], start: Vector2i, size: Vector2i, index: int, building: String) -> void:
	var tile: Vector2i = start + Vector2i(size.x / 2, size.y - 1)
	var interior_id: String = "%s@%d" % [map.id, index]
	var house: bool = building.begins_with("House")
	var asset: String = BUILDING_ART.get(building, "facade_house" if house else "facade_hall")
	var width: int = 3 if house else size.x - 1
	var depth: int = 2 if house else 3
	var footprint: Rect2i = Rect2i(tile - Vector2i(width / 2, depth - 1), Vector2i(width, depth))
	MapBuilder.fill_rect(grid, footprint, "#")
	for y: int in range(footprint.position.y, footprint.end.y):
		for x: int in range(footprint.position.x, footprint.end.x):
			map.terrain_underlays[Vector2i(x, y)] = ":"
	MapBuilder.fill_rect(grid, Rect2i(tile - Vector2i(width / 2, -1), Vector2i(width, 1)), ":")
	map.landmarks.append({
		"asset": asset, "tile": tile, "lot": footprint, "width": width, "threshold": Vector2(0.5, 1.0),
	})
	map.locations[interior_id] = {"name": building, "door": tile, "outside": tile + Vector2i.DOWN}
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
	var candidates: Array[Vector2i] = []
	for y: int in range(3, grid.size() - 3):
		for x: int in range(3, grid[0].size() - 3):
			var tile: Vector2i = Vector2i(x, y)
			if grid[y][x] != "." or used.has(tile):
				continue
			for direction: Vector2i in CARDINAL:
				var curb: Vector2i = tile + direction
				if grid[curb.y][curb.x] == ":":
					candidates.append(tile)
					break
	while map.npcs.size() < target and not candidates.is_empty():
		var index: int = rng.randi_range(0, candidates.size() - 1)
		var tile: Vector2i = candidates[index]
		candidates[index] = candidates.back()
		candidates.pop_back()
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
	TianxuDistricts.furnish(map, grid, name_text, door)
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
		var left_cliff: int = 4 if y < 12 or y >= 28 else 3
		var right_cliff: int = 4 if y < 12 or y >= 28 else 3
		MapBuilder.fill_rect(grid, Rect2i(0, y, left_cliff, 1), "#")
		MapBuilder.fill_rect(grid, Rect2i(BORDER_SIZE.x - right_cliff, y, right_cliff, 1), "#")
		var road_width: int = mini(4, 1 + mini(y, BORDER_SIZE.y - 1 - y))
		var road_start: int = 10 - road_width / 2
		MapBuilder.fill_rect(grid, Rect2i(road_start, y, road_width, 1), ":")
	_door(map, grid, Vector2i(10, 0), WORLD_ID, "pass_b")
	_door(map, grid, Vector2i(10, 39), WORLD_ID, "pass_a")
	TianxuDistricts.fixture(map, grid, Vector2i(12, 36), "bamboo_signpost", "%s Dominion" % str(schools[0]).capitalize(),
		"South to %s." % places[str(schools[0]) + "_city"]["name"])
	TianxuDistricts.fixture(map, grid, Vector2i(12, 3), "bamboo_signpost", "%s Dominion" % str(schools[1]).capitalize(),
		"North to %s." % places[str(schools[1]) + "_city"]["name"])
	TianxuDistricts.fixture(map, grid, Vector2i(7, 22), "campfire_lit")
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
	var noise: FastNoiseLite = _terrain_generator.noise_layer(map.id, "elevation", 1.0 / 12.0)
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
	_bake_maw_elevation(map, noise)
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
