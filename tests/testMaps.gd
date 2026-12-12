extends SceneTree

const DIRECTIONS: Array[Vector2i] = [
	Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT,
]
const BLOCKED_TILES: Array[String] = ["#", "~", "T", "I", "M", "L", "O", "W", "l", "q"]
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
	print("%s: 48 settlements have connected services, authored lots, training and guards" % ["PASS" if districts_connected else "FAIL"])
	var painted_capitals: bool = _validate_painted_capitals()
	print("%s: every painted capital keeps fixed artwork, building access, and four connected roads" % ["PASS" if painted_capitals else "FAIL"])
	var geography: bool = _validate_fixed_geography()
	print("%s: corrected river joins, lava, and reciprocal pass entrances" % ["PASS" if geography else "FAIL"])
	var edge_roads: bool = _validate_edge_roads()
	print("%s: settlements and passes use continuous roads through their map edges" % ["PASS" if edge_roads else "FAIL"])
	var landscape: bool = _validate_landscape()
	print("%s: mainland and pass landforms are placed and relief agrees across stream windows" % ["PASS" if landscape else "FAIL"])
	var all_passed: bool = complete and passed == maps.size() and mainland_connected and districts_connected \
		and geography and edge_roads and landscape and painted_capitals
	print("%s: %d/%d maps passed" % ["PASS" if all_passed else "FAIL", passed, maps.size()])
	quit(0 if all_passed else 1)


func _validate_mainland_routes() -> bool:
	var generator: TianxuMaps = TianxuMaps.new(0, TianxuWorld.settlements())
	for school: String in TianxuWorld.GRID:
		var origin: Vector2i = TianxuMaps._origin(TianxuWorld.GRID.find(school))
		var rows: Array[String] = generator._build_region(school)
		var approaches: Dictionary[Vector2i, String] = {}
		var reached_towns: Dictionary = {}
		var visited: Dictionary = {}
		var queue: Array[Vector2i] = [generator.settlement_exit(school + "_city", "south")]
		visited[queue[0]] = true
		for id: String in generator.places:
			if generator.places[id]["school"] == school:
				for side: String in TianxuMaps.TOWN_GATES:
					approaches[generator.settlement_exit(id, side)] = id
		var index: int = 0
		while index < queue.size():
			var tile: Vector2i = queue[index]
			index += 1
			# The town's internal streets connect its exterior roads.
			var town: String = approaches.get(tile, "")
			if not town.is_empty() and not reached_towns.has(town):
				reached_towns[town] = true
				for side: String in TianxuMaps.TOWN_GATES:
					var exit: Vector2i = generator.settlement_exit(town, side)
					if not visited.has(exit):
						visited[exit] = true
						queue.append(exit)
			for direction: Vector2i in DIRECTIONS:
				var next: Vector2i = tile + direction
				var local: Vector2i = next - origin
				if not visited.has(next) and Rect2i(Vector2i.ZERO, Vector2i.ONE * TianxuMaps.REGION_SIZE).has_point(local):
					if rows[local.y][local.x] in [":", "=", "D"]:
						visited[next] = true
						queue.append(next)
		for number: int in range(1, 4):
			if not reached_towns.has("%s_village%d" % [school, number]):
				print("No road reaches ", school, " village ", number)
				return false
		for pass_data: Dictionary in generator.passes.values():
			var schools: Array = pass_data["schools"]
			if school in schools and not visited.has(pass_data["a" if school == schools[0] else "b"]):
				print("No road reaches the border of ", schools, " from ", school)
				return false
	return true


func _validate_fixed_geography() -> bool:
	var generator: TianxuMaps = TianxuMaps.new(0, TianxuWorld.settlements())
	var bridge_centers: Array[Vector2i] = [Vector2i(110, 320), Vector2i(497, 320),
		Vector2i(828, 320), Vector2i(1100, 320), Vector2i(1060, 640)]
	for center: Vector2i in bridge_centers:
		var window: MapDef = generator.walk_window(center)
		var local: Vector2i = center - window.world_origin
		var bridge_tiles: int = 0
		for x: int in range(-6, 7):
			if window.get_tile_char(local + Vector2i(x, -1)) == "=" and window.get_tile_char(local + Vector2i(x, 0)) == "=":
				bridge_tiles += 1
		if bridge_tiles < 4 or generator.border_crossing(center + Vector2i.UP, center).is_empty():
			print("Broken river seam at ", center)
			return false
	var fire: Array[String] = generator._build_region("fire")
	var lava: int = 0
	for row: String in fire:
		lava += row.count("l")
	if lava != 3809:
		print("Fire lava cells changed: ", lava)
		return false
	var springmere: MapDef = generator.walk_window(generator.anchors["water_city"])
	var frost_banks: int = 0
	for y: int in springmere.get_height():
		for x: int in springmere.get_width():
			var tile := Vector2i(x, y)
			if springmere.get_tile_char(tile) != "i":
				continue
			frost_banks += 1
			if springmere.get_terrain_char(tile) != "s" \
				or not DIRECTIONS.any(func(step: Vector2i) -> bool: return springmere.get_tile_char(tile + step) == "~"):
				print("A Frost Bridge cue is disconnected from its pond at ", tile)
				return false
	if frost_banks == 0:
		print("Missing Frost Bridge cue at the Springmere pond")
		return false
	for id: String in generator.passes:
		var data: Dictionary = generator.passes[id]
		var map: MapDef = generator.border_pass(id)
		var reachable: Dictionary = _walkable_area(map, map.spawns["arrival_a"])
		for end: String in ["a", "b"]:
			var return_tile: Vector2i = data["return_" + end]
			var window: MapDef = generator.walk_window(return_tile)
			var gate: Vector2i = data[end] - window.world_origin
			if not reachable.has(map.spawns["arrival_" + end]) or window.get_tile_char(return_tile - window.world_origin) in BLOCKED_TILES:
				print("Unsafe pass arrival: ", id, " ", end)
				return false
			if window.warps[window.pos_key(gate)]["target_spawn"] != "arrival_" + end:
				return false
			var mouth: Vector2i = data[end]
			var school: String = data["schools"][0 if end == "a" else 1]
			var local: Vector2i = mouth - TianxuMaps._origin(TianxuWorld.GRID.find(school))
			var direction: Vector2i = _region_edge_direction(local)
			var alongside := Vector2i(-direction.y, direction.x)
			for offset: int in [-18, -12, 12, 18]:
				var closed: Vector2i = mouth + alongside * offset
				if not generator.border_crossing(closed, closed + direction).is_empty() \
					or window.get_tile_char(closed - window.world_origin) not in BLOCKED_TILES:
					print("An unmarked border is open near ", id, " ", closed)
					return false
	return true


func _region_edge_direction(local: Vector2i) -> Vector2i:
	if local.x == 0:
		return Vector2i.LEFT
	if local.x == TianxuMaps.REGION_SIZE - 1:
		return Vector2i.RIGHT
	return Vector2i.UP if local.y == 0 else Vector2i.DOWN


func _validate_edge_roads() -> bool:
	var generator := TianxuMaps.new(0, TianxuWorld.settlements())
	for id: String in generator.places:
		var town: MapDef = generator.settlement(id)
		var world: MapDef = generator.walk_window(generator.anchors[id])
		var lanes: int = TianxuMaps.settlement_road_half_width(generator.places[id]["city"])
		if world.warps.has(world.pos_key(generator.anchors[id] - world.world_origin)):
			print("The settlement center still triggers a transition: ", id)
			return false
		var outside: Vector2i = generator.settlement_exit(id, "south")
		if generator.restore_mainland_position(generator.anchors[id]) != outside \
			or generator.restore_mainland_position(outside) != outside:
			print("Unsafe old mainland save recovery for ", id)
			return false
		for side: String in TianxuMaps.TOWN_GATES:
			var outward: Vector2i = TianxuMaps.TOWN_GATES[side]
			var step: Vector2i = town.spawns[side]
			var cross := Vector2i(-outward.y, outward.x)
			for lane: int in range(-lanes, lanes + 1):
				var edge: Vector2i = step + outward + cross * lane
				var exit: Dictionary = town.warps.get(town.pos_key(edge), {})
				if not _is_edge_road(town, edge, outward, side) or exit.get("road_lane") != lane or exit.get("entry_direction") != outward:
					print("Invalid road out of ", id, " ", side, " lane ", lane)
					return false
				var mouth: Vector2i = generator.settlement_mouth(id, side, lane) - world.world_origin
				var warp: Dictionary = world.warps.get(world.pos_key(mouth), {})
				if warp.get("target_map") != id or warp.get("target_spawn") != side or warp.get("entry_direction") != -outward \
					or warp.get("road_lane") != lane or warp.get("show_label", true):
					print("Invalid mainland approach for ", id, " ", side, " lane ", lane)
					return false
				for depth: int in range(TianxuMaps.APPROACH_LENGTH + 1):
					if world.get_tile_char(mouth + outward * depth) not in [":", "="]:
						print("Blocked mainland approach for ", id, " ", side, " lane ", lane)
						return false
			var shoulder: Vector2i = generator.settlement_mouth(id, side, lanes + 1) - world.world_origin
			if world.get_terrain_char(shoulder) not in ["town_wall", "~", "l"]:
				print("Missing visible mainland boundary beside the road for ", id, " ", side)
				return false
		if town.props.any(_is_arch_prop):
			return false
	for id: String in generator.passes:
		var pass_map: MapDef = generator.border_pass(id)
		for side: String in ["a", "b"]:
			var step: Vector2i = pass_map.spawns["arrival_" + side]
			var outward := Vector2i.UP if step.y < pass_map.get_height() * 0.5 else Vector2i.DOWN
			if not _is_edge_road(pass_map, step + outward * 3, outward, "pass_" + side):
				print("Invalid road out of ", id, " ", side)
				return false
		if pass_map.props.any(_is_arch_prop):
			return false
	return true


func _is_edge_road(map: MapDef, edge: Vector2i, outward: Vector2i, arrival: String) -> bool:
	var warp: Dictionary = map.warps.get(map.pos_key(edge), {})
	return not map.is_in_bounds(edge + outward) and warp.get("target_spawn") == arrival \
		and not str(warp.get("label", "")).is_empty() and map.get_tile_char(edge) in [":", "="] \
		and map.get_tile_char(edge - outward) in [":", "="]


func _is_arch_prop(prop: Dictionary) -> bool:
	return prop["asset"] in ["city_gate", "paifang_gate", "paifang_frontal"]


func _validate_landscape() -> bool:
	var generator := TianxuMaps.new(0, TianxuWorld.settlements())
	for school: String in TianxuWorld.GRID:
		var rows: Array[String] = generator._build_region(school)
		for site: Array in MainlandLandscape.SITES[school] + MainlandLandscape.CONNECTOR_SITES[school]:
			var form: int = site[0]
			var expected: String = ["FT", "g", "#", "~", "s", "FT"][form]
			if rows[site[2]][site[1]] not in expected:
				print("Missing ",
					MainlandLandscape.Form.keys()[form], " at ", school, " ", Vector2i(site[1], site[2]))
				return false
		var origin: Vector2i = TianxuMaps._origin(TianxuWorld.GRID.find(school))
		var a: MapDef = generator.walk_window(origin + Vector2i(107, 104))
		var b: MapDef = generator.walk_window(origin + Vector2i(139, 104))
		var first: PackedByteArray = RockRelief.heights(a)
		var second: PackedByteArray = RockRelief.heights(b)
		var bounds := Rect2i(a.world_origin, Vector2i(a.get_width(), a.get_height()))
		var overlap: Rect2i = bounds.intersection(Rect2i(b.world_origin, Vector2i(b.get_width(), b.get_height())))
		for y: int in range(overlap.position.y, overlap.end.y):
			for x: int in range(overlap.position.x, overlap.end.x):
				var point := Vector2i(x, y)
				if RockRelief.height_at(first, a.get_width(), point - a.world_origin) \
					!= RockRelief.height_at(second, b.get_width(), point - b.world_origin):
					print("Relief seam at ", school, " ", point)
					return false
	for id: String in generator.passes:
		var pass_map: MapDef = generator.border_pass(id)
		for site: Array in MainlandLandscape.PASS_SITES[id]:
			var center := Vector2i(site[1], site[2])
			var expected: String = ["FT", "g", "#", "~", "s", "FT"][site[0]]
			if pass_map.get_tile_char(center) not in expected:
				print("A pass landform has lost its center: ", id, " at ", center)
				return false
	return true


func _validate_districts() -> bool:
	var generator: TianxuMaps = TianxuMaps.new(0, TianxuWorld.settlements())
	for id: String in generator.places:
		var town: MapDef = generator.settlement(id)
		var city: bool = generator.places[id]["city"]
		# Residents, doors and fixtures use the walking grid inside Galehaven.
		if id == "wind_city":
			town = GalehavenLayout.local_map(town)
		if not _validate_town_layout(town, city):
			return false
		var reachable: Dictionary = _walkable_area(town, town.spawns["start"])
		var doors: Dictionary = {}
		for side: String in TianxuMaps.TOWN_GATES:
			var step: Vector2i = town.spawns[side]
			var outward: Vector2i = TianxuMaps.TOWN_GATES[side]
			var edge := step + outward
			# The enlarged north and south approaches span several local tiles.
			while town.is_in_bounds(edge + outward) and reachable.has(edge):
				edge += outward
			var warp: Dictionary = town.warps.get(town.pos_key(edge), {})
			if not reachable.has(step) or not reachable.has(edge) or warp.get("target_spawn") != side:
				print("Unreachable town gate: ", id, " ", side)
				return false
		for tile: Vector2i in town.interactables:
			if not _has_reachable_side(tile, reachable):
				print("Unreachable town fixture: ", id, " ", town.interactables[tile]["name"])
				return false
		for room_id: String in town.locations:
			var building: Dictionary = town.locations[room_id]
			var door: Vector2i = building["door"]
			if doors.has(door) or not reachable.has(building["outside"]) or town.get_tile_char(door) != "D":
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
		if not reachable.has(town.spawns["rift"]):
			return false
	return true


func _validate_town_layout(town: MapDef, city: bool) -> bool:
	var footprints: Dictionary = {}
	var roster: Dictionary = {}
	var roles: Array[String] = []
	var catalog: Array[String] = TianxuDistricts.CITY_BUILDINGS if city else TianxuDistricts.VILLAGE_BUILDINGS
	var expected := GalehavenReference.DOORS.size() if town.id == "wind_city" else catalog.size()
	if town.locations.size() != expected:
		print("Missing settlement buildings: ", town.id)
		return false
	for index: int in catalog.size():
		var address: Dictionary = town.locations.get("%s@%d" % [town.id, index], {})
		if address.get("name") != catalog[index]:
			print("Changed building address: ", town.id, "@", index)
			return false
	for landmark: Dictionary in town.landmarks:
		var lot: Rect2i = landmark["lot"]
		for y: int in range(lot.position.y, lot.end.y):
			for x: int in range(lot.position.x, lot.end.x):
				var tile := Vector2i(x, y)
				if footprints.has(tile) or town.get_tile_char(tile) not in ["D", "#"]:
					print("Building footprint overlap: ", town.id, " ", tile)
					return false
				footprints[tile] = true
	for person: Dictionary in town.npcs:
		var tile: Vector2i = person["pos"]
		if town.spawns.values().has(tile) or roster.has(tile) or town.get_tile_char(tile) not in FixedMapAdapter.WALKABLE:
			print("NPC blocks essential space: ", town.id, " ", tile)
			return false
		roster[tile] = true
		roles.append(person["role"])
	if roles.count("world_guard") < (2 if city else 1) or roles.count("campaign_sparring") != 1:
		print("Missing gate or training posts: ", town.id)
		return false
	return true


func _validate_painted_capitals() -> bool:
	var world := TianxuMaps.new(0, TianxuWorld.settlements())
	var exterior := TianxuExterior.new(world)
	for school: String in TianxuWorld.GRID:
		var town: MapDef = exterior.area(school + "_city")
		var galehaven := town.id == "wind_city"
		var landmarks := GalehavenReference.DOORS.size() if galehaven else 31
		if town.exterior_art.size() != 1 or town.landmarks.size() != landmarks or town.npcs.size() != 18:
			print("Incomplete capital layout: ", town.id)
			return false
		var art: Dictionary = town.exterior_art[0]
		var bounds: Rect2i = art["bounds"]
		var valid_art: bool = ResourceLoader.exists(art.get("path", "")) if not galehaven else (
			art.get("streets") == town.rows and art.get("art_offset") == GalehavenReference.ART_BOUNDS.position
			and bounds == Rect2i(Vector2i.ZERO, GalehavenLayout.SIZE))
		if not valid_art or not Rect2i(Vector2i.ZERO, TianxuMaps.CITY_SIZE).encloses(bounds):
			print("Missing or misplaced painted city floor: ", town.id)
			return false
		var center: Vector2i = exterior.areas[town.id].get_center()
		for sample: Vector2i in [center, center + Vector2i(TianxuMaps.CHUNK_SIZE, 0)]:
			var window: MapDef = exterior.window(sample)
			var layer: Dictionary = {}
			for painted: Dictionary in window.exterior_art:
				# Mainland illustrations can precede the city in the same window.
				if (galehaven and painted.get("streets") == town.rows) \
						or (not galehaven and painted.get("path") == art["path"]):
					layer = painted
					break
			if layer.is_empty() or (layer["bounds"] as Rect2i).position + window.world_origin != bounds.position + town.world_origin:
				print("City artwork shifted at a stream seam: ", town.id)
				return false
		for side: String in TianxuMaps.TOWN_GATES:
			var reachable: Dictionary = _walkable_area(town, town.spawns[side])
			for site: Dictionary in town.locations.values():
				if not reachable.has(site["outside"]):
					print("Unreachable exterior room: ", town.id, " ", side, " ", site["name"])
					return false
		if town.get_tile_char(town.locations[town.id + "@0"]["door"]) != "D":
			return false
	return true


func _walkable_area(map: MapDef, start: Vector2i) -> Dictionary:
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
			if not reachable.has(neighbor) and not occupied.has(neighbor) and map.get_tile_char(neighbor) in FixedMapAdapter.WALKABLE + "R":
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
