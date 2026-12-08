extends SceneTree

const DIRECTIONS: Array[Vector2i] = [
	Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT,
]
const BLOCKED_TILES: Array[String] = ["#", "~", "T", "I", "M", "L"]
const DOOR_TILES: Array[String] = ["D"]
const INTERIORS: Dictionary = {"inn": "inn_front", "market": "market_front", "sect_hall": "sect_hall_front"}


func _init() -> void:
	var maps: Dictionary = WorldCatalog.build_maps()
	var passed: int = 0
	var expected_ids: Array[String] = ["hamlet", "route_one", "tribulation_hall", "inn", "market", "sect_hall"]
	var complete: bool = maps.size() == expected_ids.size() and maps.has_all(expected_ids)
	if not complete:
		print("FAIL: expected six named maps")
	for map_id: String in maps:
		var map: MapDef = maps[map_id]
		var failures: Array[String] = _validate_map(map, maps)
		if failures.is_empty():
			passed += 1
			print("PASS: ", map_id)
		else:
			print("FAIL: ", map_id, " — ", "; ".join(failures))
	var mainland_connected: bool = _validate_mainland_routes()
	print("%s: all 48 mainland settlements and 17 passes connect by road" % ["PASS" if mainland_connected else "FAIL"])
	var districts_connected: bool = _validate_districts()
	print("%s: 48 unique settlements have connected services, training grounds and spaced NPC posts" % ["PASS" if districts_connected else "FAIL"])
	var all_passed: bool = complete and passed == maps.size() and mainland_connected and districts_connected
	print("%s: %d/%d maps passed" % ["PASS" if all_passed else "FAIL", passed, maps.size()])
	quit(0 if all_passed else 1)


func _validate_mainland_routes() -> bool:
	var generator: TianxuMaps = TianxuMaps.new(0, TianxuWorld.settlements())
	for school: String in TianxuWorld.GRID:
		var city: Vector2i = generator.anchors[school + "_city"]
		var origin: Vector2i = TianxuMaps._origin(TianxuWorld.GRID.find(school))
		var rows: Array[String] = generator._build_region(school)
		var visited: Dictionary = {city: true}
		var queue: Array[Vector2i] = [city]
		var index: int = 0
		while index < queue.size():
			var tile: Vector2i = queue[index]
			index += 1
			for direction: Vector2i in DIRECTIONS:
				var next: Vector2i = tile + direction
				var local: Vector2i = next - origin
				if not visited.has(next) and Rect2i(Vector2i.ZERO, Vector2i.ONE * TianxuMaps.REGION_SIZE).has_point(local):
					if rows[local.y][local.x] in [":", "=", "D"]:
						visited[next] = true
						queue.append(next)
		for number: int in range(1, 4):
			if not visited.has(generator.anchors["%s_village%d" % [school, number]]):
				return false
		if not visited.has(city + TianxuDistricts.LANDMARK_OFFSET):
			print("Unreachable roadside landmark: ", school)
			return false
		for pass_data: Dictionary in generator.passes.values():
			var schools: Array = pass_data["schools"]
			if school in schools and not visited.has(pass_data["a" if school == schools[0] else "b"]):
				return false
	return true


func _validate_districts() -> bool:
	var generator: TianxuMaps = TianxuMaps.new(0, TianxuWorld.settlements())
	var addresses: Dictionary = {}
	var posts: Dictionary = {}
	for id: String in generator.places:
		var town: MapDef = generator.settlement(id)
		var city: bool = generator.places[id]["city"]
		if not _validate_town_layout(town, city, addresses, posts):
			return false
		var reachable: Dictionary = _walkable_area(town, town.spawns["start"])
		var streets: Dictionary = _walkable_area(town, town.spawns["start"], [":", "R", "="])
		var doors: Dictionary = {}
		for side: String in TianxuMaps.TOWN_GATES:
			var step: Vector2i = town.spawns[side]
			var edge: Vector2i = step + (TianxuMaps.TOWN_GATES[side] as Vector2i)
			var warp: Dictionary = town.warps[town.pos_key(edge)]
			if not streets.has(step) or warp["target_spawn"] != side:
				print("Unreachable town gate: ", id, " ", side)
				return false
		for tile: Vector2i in town.interactables:
			if not _has_reachable_side(tile, reachable):
				print("Unreachable town fixture: ", id, " ", town.interactables[tile]["name"])
				return false
		for room_id: String in town.locations:
			var building: Dictionary = town.locations[room_id]
			var door: Vector2i = building["door"]
			if doors.has(door) or not streets.has(building["outside"]) or town.get_tile_char(door) != "D":
				print("Overlapping or inaccessible building: ", room_id)
				return false
			doors[door] = true
			var interior: MapDef = generator.interior(room_id, town)
			var floor: Dictionary = _walkable_area(interior, interior.spawns["arrival"])
			if building["name"] in ["School Hall", "Inn", "Restaurant", "General Shop", "Village Shop"] and interior.npcs.is_empty():
				print("Unstaffed service: ", room_id)
				return false
			for person: Dictionary in interior.npcs:
				if not _has_reachable_side(person["pos"], floor):
					print("Unreachable interior service: ", room_id)
					return false
		for person: Dictionary in town.npcs:
			if not _has_reachable_side(person["pos"], reachable):
				print("Unreachable resident: ", id, " ", person["id"])
				return false
		if not streets.has(town.spawns["rift"]):
			return false
	return true


func _validate_town_layout(town: MapDef, city: bool, addresses: Dictionary, posts: Dictionary) -> bool:
	var footprints: Dictionary = {}
	var street_addresses: Array[Vector2i] = []
	var roster: Array[Vector2i] = []
	var roles: Array[String] = []
	var catalog: Array[String] = TianxuDistricts.CITY_BUILDINGS if city else TianxuDistricts.VILLAGE_BUILDINGS
	if town.locations.size() != catalog.size():
		print("Missing settlement buildings: ", town.id)
		return false
	for index: int in catalog.size():
		var address: Dictionary = town.locations.get("%s@%d" % [town.id, index], {})
		if address.get("name") != catalog[index]:
			print("Changed building address: ", town.id, "@", index)
			return false
		street_addresses.append(address["door"])
		var lot: Rect2i = town.landmarks[index]["lot"]
		for y: int in range(lot.position.y, lot.end.y):
			for x: int in range(lot.position.x, lot.end.x):
				var tile := Vector2i(x, y)
				if footprints.has(tile) or town.get_tile_char(tile) not in ["D", "#"]:
					print("Building footprint overlap: ", town.id, " ", tile)
					return false
				footprints[tile] = true
	for person: Dictionary in town.npcs:
		var tile: Vector2i = person["pos"]
		if town.spawns.values().has(tile) or town.get_tile_char(tile) not in [".", "g", ":"]:
			print("NPC blocks essential space: ", town.id, " ", tile)
			return false
		for other: Vector2i in roster:
			if tile.distance_squared_to(other) < 9:
				print("Crowded NPC posts: ", town.id, " ", tile, " ", other)
				return false
		roster.append(tile)
		roles.append(person["role"])
	if roles.count("world_guard") != (2 if city else 1) or roles.count("campaign_sparring") != 1:
		print("Missing gate or training posts: ", town.id)
		return false
	if addresses.has(street_addresses) or posts.has(roster):
		print("Duplicate settlement placements: ", town.id)
		return false
	addresses[street_addresses] = true
	posts[roster] = true
	return true


func _walkable_area(map: MapDef, start: Vector2i, tiles: Array[String] = [".", ":", "g", "R", "="]) -> Dictionary:
	var occupied: Dictionary = {}
	for npc: Dictionary in map.npcs:
		occupied[npc["pos"]] = true
	var reachable: Dictionary = {start: true}
	var queue: Array[Vector2i] = [start]
	var index: int = 0
	while index < queue.size():
		var tile: Vector2i = queue[index]
		index += 1
		for direction: Vector2i in DIRECTIONS:
			var neighbor: Vector2i = tile + direction
			if not reachable.has(neighbor) and not occupied.has(neighbor) and map.get_tile_char(neighbor) in tiles:
				reachable[neighbor] = true
				queue.append(neighbor)
	return reachable


func _has_reachable_side(tile: Vector2i, reachable: Dictionary) -> bool:
	for direction: Vector2i in DIRECTIONS:
		if reachable.has(tile + direction):
			return true
	return false


func _validate_map(map: MapDef, maps: Dictionary) -> Array[String]:
	var failures: Array[String] = []
	var width: int = map.get_width()
	var expected_size: Vector2i = Config.INTERIOR_MAP_SIZE
	if map.id == "hamlet" or map.id == "route_one":
		expected_size = Config.OUTDOOR_MAP_SIZE
	if Vector2i(width, map.get_height()) != expected_size or map.get_height() != map.rows.size():
		failures.append("invalid dimensions")
	for row_index: int in range(map.rows.size()):
		var length: int = map.rows[row_index].length()
		if length != width:
			failures.append("row %d has width %d, expected %d" % [row_index, length, width])

	for row: String in map.rows:
		if "I" in row or "M" in row:
			failures.append("contains a retired I or M tile")
			break
	if INTERIORS.has(map.id) and not _has_reciprocal_door(map, maps):
		failures.append("interior must have one door linked to Hamlet")
	var destinations: Array[Vector2i] = []
	for entry: Dictionary in map.npcs + map.pickups:
		var tile: Variant = entry.get("pos")
		if tile is Vector2i and map.is_in_bounds(tile):
			destinations.append(tile)
		else:
			failures.append("invalid NPC or pickup position %s" % str(tile))
	for key: String in map.warps:
		var coordinates: PackedStringArray = key.split(",")
		if coordinates.size() != 2 or not coordinates[0].is_valid_int() or not coordinates[1].is_valid_int():
			failures.append("invalid warp key %s" % key)
			continue
		var tile: Vector2i = Vector2i(coordinates[0].to_int(), coordinates[1].to_int())
		var tile_char: String = map.get_tile_char(tile)
		if not map.is_in_bounds(tile) or map.pos_key(tile) != key:
			failures.append("invalid warp position %s" % key)
		elif tile_char in BLOCKED_TILES and tile_char not in DOOR_TILES:
			failures.append("warp %s is on blocked tile %s" % [key, tile_char])
		else:
			destinations.append(tile)
		var warp: Dictionary = map.warps[key]
		var target_map: MapDef = maps.get(warp.get("target_map"))
		if target_map == null or not target_map.spawns.has(warp.get("target_spawn")):
			failures.append("warp %s has no target map or spawn" % key)

	if map.spawns.is_empty():
		failures.append("no spawn points")
	for spawn_id: String in map.spawns:
		var spawn: Variant = map.spawns[spawn_id]
		if not (spawn is Vector2i) or not _can_flood(map, spawn):
			failures.append("invalid spawn %s" % spawn_id)
			continue
		var reachable: Dictionary = _flood(map, spawn)
		for destination: Vector2i in destinations:
			if not reachable.has(destination):
				failures.append("spawn %s cannot reach %s" % [spawn_id, str(destination)])
	return failures


func _has_reciprocal_door(map: MapDef, maps: Dictionary) -> bool:
	if map.warps.size() != 1 or map.spawns.get("door") != Config.INTERIOR_DOOR_SPAWN:
		return false
	var exit_tile: Vector2i = Config.INTERIOR_DOOR_SPAWN + Vector2i.DOWN
	var exit_warp: Dictionary = map.warps.get(map.pos_key(exit_tile), {})
	var return_spawn: String = INTERIORS[map.id]
	var hamlet: MapDef = maps.get("hamlet")
	if hamlet == null or map.get_tile_char(exit_tile) != "D":
		return false
	if exit_warp.get("target_map") != "hamlet" or exit_warp.get("target_spawn") != return_spawn:
		return false
	var front: Variant = hamlet.spawns.get(return_spawn)
	if not (front is Vector2i):
		return false
	var entrance: Vector2i = front + Vector2i.UP
	var enter_warp: Dictionary = hamlet.warps.get(hamlet.pos_key(entrance), {})
	if hamlet.get_tile_char(entrance) != "D" or enter_warp.get("target_map") != map.id:
		return false
	if enter_warp.get("target_spawn") != "door":
		return false
	var door_count: int = 0
	for row: String in map.rows:
		door_count += row.count("D")
	return door_count == 1


func _can_flood(map: MapDef, tile: Vector2i) -> bool:
	if not map.is_in_bounds(tile):
		return false
	var tile_char: String = map.get_tile_char(tile)
	return tile_char == "L" or tile_char not in BLOCKED_TILES


func _flood(map: MapDef, spawn: Vector2i) -> Dictionary:
	var reachable: Dictionary = {spawn: true}
	var queue: Array[Vector2i] = [spawn]
	var index: int = 0
	while index < queue.size():
		var tile: Vector2i = queue[index]
		index += 1
		for direction: Vector2i in DIRECTIONS:
			var neighbor: Vector2i = tile + direction
			if reachable.has(neighbor) or not _can_flood(map, neighbor):
				continue
			reachable[neighbor] = true
			queue.append(neighbor)
	return reachable
