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
const CITY_EDGE_DISTANCE: int = 10
const VILLAGE_EDGE_DISTANCE: int = 7
const APPROACH_LENGTH: int = 3
const APPROACH_SEARCH: int = 24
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
var _profile: PlayerProfile
var _fixed: FixedMapAdapter = FixedMapAdapter.new()
var _roadside: Dictionary = {}


func _init(world_seed: int, settlements: Dictionary) -> void:
	seed_value = world_seed
	places = settlements
	_terrain_generator = TerrainGenerator.new(LAYOUT_SEED)
	_build_anchors()
	_build_passes()


func bind_profile(profile: PlayerProfile) -> void:
	_profile = profile


func pillar_contact(school: String) -> Dictionary:
	var steward: bool = _profile != null and _profile.is_campaign() \
		and _profile.main_school == school and bool(_profile.campaign.get("prologue_done", false))
	return {
		"name": TianxuCast.instructor_name(school) if steward else TianxuCast.mentor_name(school),
		"asset": TianxuCast.instructor_asset(school) if steward else TianxuCast.mentor_asset(school),
		"steward": steward,
	}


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
	for index: int in range(TianxuWorld.GRID.size()):
		var school: String = TianxuWorld.GRID[index]
		for link: Dictionary in _fixed.world_links("region_" + school):
			if link["purpose"] != "settlement_access" or not places.has(link["to"]):
				continue
			var id: String = link["to"]
			anchors[id] = _origin(index) + FixedMapAdapter.point(link["tile"])


func _build_passes() -> void:
	for index: int in range(TianxuWorld.GRID.size()):
		var school: String = TianxuWorld.GRID[index]
		for link: Dictionary in _fixed.world_links("region_" + school):
			if link["purpose"] != "border_pass":
				continue
			var id: String = link["to"]
			var schools: Array = passes.get_or_add(id, {"schools": [id.get_slice("_", 1), id.get_slice("_", 2)]})["schools"]
			var end: String = "a" if school == schools[0] else "b"
			var gate: Vector2i = _origin(index) + FixedMapAdapter.point(link["tile"])
			passes[id][end] = gate
			var next_school: String = schools[1] if end == "a" else schools[0]
			_entrances[gate] = {"target_map": id, "target_spawn": "arrival_" + end, "label": "Pass to " + next_school.capitalize()}
			for return_link: Dictionary in _fixed.world_links(id):
				if return_link["to"] == "region_" + school:
					passes[id]["return_" + end] = _origin(index) + FixedMapAdapter.point(return_link["arrival"])


func border_crossing(from: Vector2i, to: Vector2i) -> Dictionary:
	var origin_school: String = dominion_at(from)
	var target_school: String = dominion_at(to)
	if origin_school == target_school or origin_school.is_empty() or target_school.is_empty():
		return {}
	for id: String in passes:
		var schools: Array = passes[id]["schools"]
		if origin_school in schools and target_school in schools:
			var end: String = "a" if origin_school == schools[0] else "b"
			var mouth: Vector2i = passes[id][end]
			if from.distance_squared_to(mouth) <= MainlandLandscape.PASS_HALF_WIDTH * MainlandLandscape.PASS_HALF_WIDTH:
				return {"target_map": id, "target_spawn": "arrival_" + end}
	return {}


static func settlement_road_half_width(city: bool) -> int:
	return 3 if city else 2


func _settlement_edge_distance(id: String) -> int:
	return CITY_EDGE_DISTANCE if places[id]["city"] else VILLAGE_EDGE_DISTANCE


func settlement_mouth(id: String, side: String, lane: int = 0) -> Vector2i:
	var outward: Vector2i = TOWN_GATES.get(side, Vector2i.DOWN)
	var cross := Vector2i(-outward.y, outward.x)
	return (anchors[id] as Vector2i) + outward * _settlement_edge_distance(id) + cross * lane


func settlement_exit(id: String, side: String, lane: int = 0) -> Vector2i:
	return settlement_mouth(id, side, lane) + (TOWN_GATES.get(side, Vector2i.DOWN) as Vector2i)


func nearest_settlement_mouth(id: String, from: Vector2i) -> Vector2i:
	return settlement_mouth(id, _nearest_settlement_side(id, from))


func _nearest_settlement_side(id: String, from: Vector2i) -> String:
	var closest: String = "south"
	var distance: int = from.distance_squared_to(settlement_exit(id, closest))
	for side: String in TOWN_GATES:
		var candidate: int = from.distance_squared_to(settlement_exit(id, side))
		if candidate < distance:
			distance = candidate
			closest = side
	return closest


func restore_mainland_position(tile: Vector2i) -> Vector2i:
	for id: String in anchors:
		var delta: Vector2i = (tile - (anchors[id] as Vector2i)).abs()
		if maxi(delta.x, delta.y) <= _settlement_edge_distance(id):
			return settlement_exit(id, _nearest_settlement_side(id, tile))
	return tile


func exterior_region(school: String) -> Array:
	if not _region_rows.has(school):
		_region_rows[school] = _build_region(school)
	return _region_rows[school]


func _build_region(school: String) -> Array[String]:
	var source_id: String = "region_" + school
	var terrain: Array[PackedStringArray] = FixedMapAdapter.grid(source_id)
	var placements: Array = _fixed.metadata(source_id)["placements"]
	MainlandLandscape.compose(school, terrain, placements)
	var origin: Vector2i = _origin(TianxuWorld.GRID.find(school))
	var mouths: Array[Vector2i] = []
	for pass_data: Dictionary in passes.values():
		var schools: Array = pass_data["schools"]
		if school in schools:
			mouths.append(pass_data["a" if school == schools[0] else "b"] - origin)
	MainlandLandscape.frame_region_edges(school, terrain, mouths)
	var regional_roads: Array[String] = MapBuilder.to_rows(terrain)
	var scenery: Dictionary[Vector2i, bool] = {}
	for site: Array in MainlandLandscape.SITES[school] + MainlandLandscape.CONNECTOR_SITES[school]:
		var center := Vector2i(site[1], site[2])
		for y: int in range(-1, 2):
			for x: int in range(-1, 2):
				scenery[center + Vector2i(x, y)] = true
	for id: String in anchors:
		if places[id]["school"] == school:
			MainlandLandscape.plant_roadside_gardens(terrain, anchors[id] - origin, places[id]["city"], placements)
			_build_settlement_approaches(id, terrain, origin)
			for side: String in TOWN_GATES:
				_connect_outer_road(terrain, regional_roads, settlement_mouth(id, side) - origin, TOWN_GATES[side], scenery)
	for tile: Vector2i in _entrances:
		if dominion_at(tile) == school and not _entrances[tile].has("road_lane"):
			var local: Vector2i = tile - origin
			if terrain[local.y][local.x] != "=":
				terrain[local.y][local.x] = ":"
	return MapBuilder.to_rows(terrain)


func _build_settlement_approaches(id: String, terrain: Array[PackedStringArray], origin: Vector2i) -> void:
	var radius: int = _settlement_edge_distance(id)
	var center: Vector2i = anchors[id] - origin
	var half_width: int = settlement_road_half_width(places[id]["city"])
	for side: String in TOWN_GATES:
		var outward: Vector2i = TOWN_GATES[side]
		var cross := Vector2i(-outward.y, outward.x)
		for offset: int in range(-radius, radius + 1):
			if absi(offset) <= half_width:
				continue
			var wall: Vector2i = center + outward * radius + cross * offset
			if terrain[wall.y][wall.x] not in ["~", "l"]:
				terrain[wall.y][wall.x] = "#"
		# The outer path picks up older roads where they meet the edge off center.
		var path_distance: int = radius + 2
		for offset: int in range(-path_distance, path_distance + 1):
			_pave_approach(terrain, center + outward * path_distance + cross * offset)
		for lane: int in range(-half_width, half_width + 1):
			var tile: Vector2i = settlement_mouth(id, side, lane) - origin
			for depth: int in range(-1, APPROACH_LENGTH + 1):
				_pave_approach(terrain, tile + outward * depth)
			_entrances[origin + tile] = {
				"target_map": id, "target_spawn": side, "entry_direction": -outward,
				"road_lane": lane, "label": "%s · %s Road" % [places[id]["name"], side.capitalize()], "show_label": false,
			}


func _pave_approach(terrain: Array[PackedStringArray], tile: Vector2i) -> void:
	var code: String = terrain[tile.y][tile.x]
	if code != "l":
		terrain[tile.y][tile.x] = "=" if code in ["~", "s", "="] else ":"


func _connect_outer_road(terrain: Array[PackedStringArray], regional_roads: Array[String], mouth: Vector2i, outward: Vector2i, scenery: Dictionary[Vector2i, bool]) -> void:
	const ROAD_GROUND: String = ".gF,:="
	var cross := Vector2i(-outward.y, outward.x)
	var start: Vector2i = mouth + outward * APPROACH_LENGTH
	var straight: Vector2i = start
	for distance: int in range(1, 4):
		var point: Vector2i = start + outward * distance
		if scenery.has(point) or terrain[point.y][point.x] not in ROAD_GROUND:
			break
		straight = point
	var bounds := Rect2i(Vector2i.ONE, Vector2i.ONE * (REGION_SIZE - 2))
	var queue: Array[Vector2i] = [straight]
	var previous: Dictionary[Vector2i, Vector2i] = {straight: straight}
	var index: int = 0
	while index < queue.size():
		var tile: Vector2i = queue[index]
		index += 1
		if (tile - mouth).length_squared() >= 36 and regional_roads[tile.y][tile.x] in [":", "="]:
			while tile != straight:
				_pave_approach(terrain, tile)
				tile = previous[tile]
			while tile != start:
				for offset: int in [-1, 0, 1]:
					var shoulder: Vector2i = tile + cross * offset
					if not scenery.has(shoulder) and terrain[shoulder.y][shoulder.x] in ROAD_GROUND:
						_pave_approach(terrain, shoulder)
				tile -= outward
			return
		for direction: Vector2i in [outward, cross, -cross, -outward]:
			var next: Vector2i = tile + direction
			var delta: Vector2i = next - start
			if not bounds.has_point(next) or previous.has(next) or scenery.has(next) or delta.length_squared() > APPROACH_SEARCH * APPROACH_SEARCH:
				continue
			if delta.x * outward.x + delta.y * outward.y < 0 or terrain[next.y][next.x] not in ROAD_GROUND:
				continue
			previous[next] = tile
			queue.append(next)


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


static func window_origin(center: Vector2i) -> Vector2i:
	var chunk_center: Vector2i = Vector2i(Vector2(center) / float(CHUNK_SIZE))
	var max_corner: Vector2i = Vector2i(Vector2(WORLD_SIZE) / float(CHUNK_SIZE)) - Vector2i(3, 3)
	return (chunk_center - Vector2i.ONE).clamp(Vector2i.ZERO, max_corner) * CHUNK_SIZE


func walk_window(center: Vector2i, expanded_lots: bool = false, reserved_roads: Dictionary = {}) -> MapDef:
	var map: MapDef = MapDef.new()
	map.id = WORLD_ID
	map.display_name = "Tianxu"
	map.fixed_geography = true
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
	var occupied: Dictionary = {}
	var view := Rect2i(0, 0, 96, 96)
	_paint_settlement_forecourts(map, grid, view)
	for entrance: Vector2i in _entrances:
		var local: Vector2i = entrance - map.world_origin
		var warp: Dictionary = _entrances[entrance]
		if view.has_point(local):
			map.warps[map.pos_key(local)] = warp
			occupied[local] = true
		if warp.has("road_lane") and view.grow(APPROACH_LENGTH).has_point(local):
			var inward: Vector2i = warp["entry_direction"]
			occupied[local + inward] = true
			for distance: int in range(1, APPROACH_LENGTH + 1):
				occupied[local - inward * distance] = true
				_paint_approach_lane(map, grid, view, local - inward * distance)
			_paint_approach_lane(map, grid, view, local)
	_spawn_route_content(map, grid, expanded_lots, reserved_roads)
	for person: Dictionary in map.npcs:
		occupied[person["pos"]] = true
	for item: Dictionary in map.pickups:
		occupied[item["pos"]] = true
	for index: int in TianxuWorld.GRID.size():
		var origin: Vector2i = _origin(index)
		if Rect2i(origin, Vector2i.ONE * REGION_SIZE).intersects(Rect2i(map.world_origin, Vector2i(96, 96))):
			_fixed.region_contents(map, grid, TianxuWorld.GRID[index], origin, occupied)
	_record_terrain_neighbors(map)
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


func _paint_settlement_forecourts(map: MapDef, grid: Array[PackedStringArray], view: Rect2i) -> void:
	for id: String in anchors:
		var radius: int = _settlement_edge_distance(id)
		var center: Vector2i = anchors[id] - map.world_origin
		var extent: Vector2i = Vector2i.ONE * radius
		var forecourt: Rect2i = Rect2i(center - extent, extent * 2 + Vector2i.ONE).intersection(view)
		for y: int in range(forecourt.position.y, forecourt.end.y):
			for x: int in range(forecourt.position.x, forecourt.end.x):
				var tile := Vector2i(x, y)
				var delta: Vector2i = (tile - center).abs()
				if grid[y][x] == "#" and maxi(delta.x, delta.y) == radius:
					map.terrain_underlays[tile] = "town_wall"
				elif grid[y][x] == ":":
					map.terrain_underlays[tile] = "town_paving"


func _paint_approach_lane(map: MapDef, grid: Array[PackedStringArray], view: Rect2i, tile: Vector2i) -> void:
	if view.has_point(tile) and grid[tile.y][tile.x] == ":":
		map.terrain_underlays[tile] = "approach_road"


func _record_terrain_neighbors(map: MapDef) -> void:
	var window := Rect2i(map.world_origin, Vector2i.ONE * CHUNK_SIZE * 3)
	var surrounding: Rect2i = window.grow(RockRelief.REACH).intersection(Rect2i(Vector2i.ZERO, WORLD_SIZE))
	for y: int in range(surrounding.position.y, surrounding.end.y):
		if y < window.position.y or y >= window.end.y:
			_record_terrain_strip(map, y, surrounding.position.x, surrounding.end.x)
		else:
			_record_terrain_strip(map, y, surrounding.position.x, window.position.x)
			_record_terrain_strip(map, y, window.end.x, surrounding.end.x)


func _record_terrain_strip(map: MapDef, y: int, start_x: int, end_x: int) -> void:
	var x: int = start_x
	while x < end_x:
		var chunk := Vector2i(floori(x / float(CHUNK_SIZE)), floori(y / float(CHUNK_SIZE)))
		var row: PackedStringArray = _chunk(chunk)[y % CHUNK_SIZE]
		var next_chunk: int = mini(end_x, (chunk.x + 1) * CHUNK_SIZE)
		for world_x: int in range(x, next_chunk):
			var local := Vector2i(world_x, y) - map.world_origin
			map.terrain_fringe[local] = row[world_x % CHUNK_SIZE]
		x = next_chunk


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


func _spawn_route_content(map: MapDef, grid: Array[PackedStringArray], expanded_lots: bool, reserved_roads: Dictionary) -> void:
	var bounds := Rect2i(map.world_origin, Vector2i(96, 96))
	for id: String in anchors:
		var anchor: Vector2i = anchors[id]
		if not bounds.grow(32).has_point(anchor):
			continue
		var key_id: String = id + "_connected" if expanded_lots else id
		if not _roadside.has(key_id):
			_roadside[key_id] = _roadside_tiles(id, anchor, expanded_lots, reserved_roads)
		var extras: Dictionary = _roadside[key_id]
		for key: String in extras:
			var world_tile: Vector2i = extras[key]
			if not bounds.has_point(world_tile):
				continue
			var local: Vector2i = world_tile - map.world_origin
			var school: String = places[id]["school"]
			match key:
				"sign":
					TianxuDistricts.fixture(map, grid, local, "bamboo_signpost", places[id]["name"],
						"The paved road connects the dominion?s capital, villages and border passes.")
				"herb": MapBuilder.set_tile(grid, local, "h")
				"obstacle":
					for art: String in FIELD_ARTS:
						if FIELD_ARTS[art][0] == school and art != "s":
							if art == "i":
								map.terrain_underlays[local] = "s"
							MapBuilder.set_tile(grid, local, art)
				"duelist": map.npcs.append(_npc(id + "_duelist", "Traveling Disciple", local, "world_duelist"))
				"waystation":
					var feature: Array = TianxuDistricts.ROUTE_LANDMARKS[school]
					TianxuDistricts.fixture(map, grid, local, feature[1], feature[0], feature[2])
				"cache":
					map.pickups.append({"pos": local, "flag_id": id + "_waypoint_supplies", "item_id": "world_herb",
						"count": 2, "message": "Found two spirit herbs in the waystation's supply chest."})


func _roadside_tiles(id: String, anchor: Vector2i, expanded_lots: bool, reserved_roads: Dictionary) -> Dictionary:
	var school: String = places[id]["school"]
	var origin: Vector2i = _origin(TianxuWorld.GRID.find(school))
	if not _region_rows.has(school):
		_region_rows[school] = _build_region(school)
	var terrain: Array[String] = _region_rows[school]
	var reserved: Dictionary = {}
	var center: Vector2i = anchor - origin
	var reserve_radius: int = _settlement_edge_distance(id) + APPROACH_LENGTH
	if expanded_lots:
		reserve_radius = (CITY_SIZE.x if places[id]["city"] else VILLAGE_SIZE.x) / 2
	for y: int in range(-reserve_radius, reserve_radius + 1):
		for x: int in range(-reserve_radius, reserve_radius + 1):
			reserved[center + Vector2i(x, y)] = true
	if expanded_lots:
		for y: int in range(-reserve_radius - 16, reserve_radius + 17):
			for x: int in range(-reserve_radius - 16, reserve_radius + 17):
				var point: Vector2i = center + Vector2i(x, y)
				if reserved_roads.has(origin + point):
					reserved[point] = true
	for link: Dictionary in _fixed.world_links("region_" + school):
		var gate: Vector2i = FixedMapAdapter.point(link["tile"])
		reserved[gate] = true
		for heading: Vector2i in CARDINAL:
			reserved[gate + heading] = true
	for placement: Dictionary in _fixed.metadata("region_" + school)["placements"]:
		reserved[FixedMapAdapter.point(placement["tile"])] = true
	var posts: Dictionary = {"sign": Vector2i(-2, 2), "herb": Vector2i(-5, 5), "obstacle": Vector2i(7, -5)}
	if id.ends_with("_city"):
		posts["duelist"] = Vector2i(1, 8)
		posts["waystation"] = TianxuDistricts.LANDMARK_OFFSET
		posts["cache"] = TianxuDistricts.LANDMARK_OFFSET + Vector2i.DOWN * 2
	var result: Dictionary = {}
	for post: String in posts:
		var desired: Vector2i = anchor - origin + (posts[post] as Vector2i)
		var tile: Vector2i = _nearby_frost_bank(terrain, desired, reserved) if school == "water" and post == "obstacle" \
			else FixedMapAdapter.nearest(terrain, desired, reserved, ".gF")
		if tile.x >= 0:
			result[post] = tile + origin
			reserved[tile] = true
	return result


func _nearby_frost_bank(terrain: Array[String], desired: Vector2i, reserved: Dictionary) -> Vector2i:
	var bounds := Rect2i(Vector2i.ONE, Vector2i.ONE * (REGION_SIZE - 2))
	var search: Rect2i = Rect2i(desired - Vector2i(24, 24), Vector2i(49, 49)).intersection(bounds)
	var best := Vector2i(-1, -1)
	var distance: int = 49 * 49
	for y: int in range(search.position.y, search.end.y):
		for x: int in range(search.position.x, search.end.x):
			var tile := Vector2i(x, y)
			var separation: int = desired.distance_squared_to(tile)
			if separation >= distance or terrain[y][x] != "s" or reserved.has(tile):
				continue
			for direction: Vector2i in CARDINAL:
				var pond: Vector2i = tile + direction
				var shore: Vector2i = tile - direction
				if terrain[pond.y][pond.x] == "~" and terrain[shore.y][shore.x] in ".gF,":
					best = tile
					distance = separation
					break
	return best


func settlement(id: String) -> MapDef:
	var place: Dictionary = places[id]
	var map: MapDef = MapDef.new()
	map.id = id
	map.display_name = place["name"]
	map.biome = place["school"]
	map.fixed_geography = true
	if place["city"]:
		CapitalLayouts.apply(map)
	else:
		_fixed.settlement(map, false)
	return map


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
		var contact: Dictionary = {}
		var school_registrar: bool = name_text == "School Hall" and (not places[outside.id]["city"] or pillar_contact(outside.biome)["steward"])
		if name_text == "School Hall":
			person = "School Registrar" if school_registrar else TianxuCast.instructor_name(outside.biome)
		elif name_text == "Pillar Hall":
			contact = pillar_contact(outside.biome)
			person = str(contact["name"])
		var service: Dictionary = _npc("service", person, Vector2i(door.x, 3), roles[name_text])
		var service_art: Dictionary = {
			"Alchemist": "alchemist", "Alchemy House": "alchemist", "Clinic": "clinic_healer",
			"Inn": "inn_keeper", "School Hall": "notice_board_clerk" if school_registrar else TianxuCast.instructor_asset(outside.biome),
		}
		if name_text == "Pillar Hall":
			service["asset_id"] = str(contact["asset"])
			service["steward"] = bool(contact["steward"])
		elif service_art.has(name_text):
			service["asset_id"] = service_art[name_text]
		map.npcs.append(service)
	elif name_text == "Restaurant":
		var host: Dictionary = _npc("host", "Restaurant Host", Vector2i(door.x, 3), "")
		host["asset_id"] = "inn_keeper"
		host["dialogue"] = ["Today’s special is %s. Take a seat by the hearth." % TianxuDistricts.LOCAL_DISHES[outside.biome]]
		map.npcs.append(host)
	elif name_text.begins_with("House"):
		var resident: Dictionary = _npc("resident", "Householder", Vector2i(door.x, 3), "")
		resident["portrait_serial"] = id.hash()
		resident["dialogue"] = ["Welcome to our home in %s. The market is where we meet our neighbors." % outside.display_name]
		map.npcs.append(resident)
	TianxuDistricts.furnish(map, grid, name_text, door)
	StoryWorldBindings.add_room_passages(map, outside.id, grid, _profile)
	map.rows = MapBuilder.to_rows(grid)
	return map


func border_pass(id: String) -> MapDef:
	var map: MapDef = MapDef.new()
	var schools: Array = passes[id]["schools"]
	map.id = id
	map.display_name = "%s–%s Pass" % [str(schools[0]).capitalize(), str(schools[1]).capitalize()]
	map.fixed_geography = true
	_fixed.border(map, schools)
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


static func _door(map: MapDef, grid: Array[PackedStringArray], tile: Vector2i, target: String, spawn: String, label: String = "") -> void:
	MapBuilder.set_tile(grid, tile, "D")
	map.warps[map.pos_key(tile)] = {"target_map": target, "target_spawn": spawn}
	if not label.is_empty():
		map.warps[map.pos_key(tile)]["label"] = label


static func _npc(id: String, name_text: String, pos: Vector2i, role: String) -> Dictionary:
	return {"id": id, "name": name_text, "pos": pos, "role": role, "facing": Vector2i.DOWN}
