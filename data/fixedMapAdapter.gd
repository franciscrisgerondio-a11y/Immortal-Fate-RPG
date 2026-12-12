class_name FixedMapAdapter
extends RefCounted

const ROOT: String = "res://data/fixed_maps/"
const WALKABLE: String = ".g:,=F"
const CITY_SERVICES: Dictionary = {
	"School Hall": ["sect"], "Pillar Hall": ["shrine"], "Library": ["archive"],
	"Dormitory East": ["workshop"], "Dormitory West": ["watchhouse"],
	"Alchemy House": ["forge"], "Alchemist": ["alchemy"], "Meditation Hall": ["training"],
	"Breakthrough Altar": ["lodge", "ferry"], "Clinic": ["clinic"], "Inn": ["inn"],
	"General Shop": ["market"], "Sparring Ring": ["arena"], "Restaurant": ["restaurant"],
}
const VILLAGE_SERVICES: Dictionary = {
	"Task Hall": ["workshop", "lodge"], "Village Shop": ["shop"], "School Hall": ["shrine"],
	"Inn": ["inn"], "Restaurant": ["restaurant"],
}
const FACADES: Dictionary = {
	"watchhouse": "building_thunder", "lodge": "facade_inn", "farmhouse": "facade_house",
	"ferry_house": "building_water", "workshop": "building_earth", "coliseum": "facade_hall",
	"inn": "facade_inn", "restaurant": "building_wood", "market_hall": "building_palm",
}
const PROP_ART: Dictionary = {
	"training_dummy": "stone_stele",
}

var _metadata: Dictionary = {}


func metadata(id: String) -> Dictionary:
	if not _metadata.has(id):
		var record: FixedMapRecord = load(ROOT + id + ".tres")
		_metadata[id] = JSON.parse_string(record.metadata_json)
	return _metadata[id]


func world_links(id: String) -> Array:
	return metadata("world_links")[id]


static func point(coordinates: Array) -> Vector2i:
	return Vector2i(int(coordinates[0]), int(coordinates[1]))


static func rows(id: String) -> Array[String]:
	var record: FixedMapRecord = load(ROOT + id + ".tres")
	var output: Array[String] = []
	output.assign(record.rows)
	return output


static func grid(id: String) -> Array[PackedStringArray]:
	var output: Array[PackedStringArray] = []
	for row: String in rows(id):
		output.append(row.split(""))
	return output


func settlement(map: MapDef, city: bool) -> void:
	var terrain: Array[PackedStringArray] = grid(map.id)
	var plan: Dictionary = metadata(map.id)
	var extent := Vector2i(terrain[0].size(), terrain.size())
	map.spawns["start"] = point(plan["spawn"])
	var used: Dictionary = {map.spawns["start"]: true}
	var placements: Array = plan["placements"]
	var catalog: Array[String] = TianxuDistricts.CITY_BUILDINGS if city else TianxuDistricts.VILLAGE_BUILDINGS
	var roles: Dictionary = CITY_SERVICES if city else VILLAGE_SERVICES
	var canonical_ids: Dictionary = {}
	for index: int in catalog.size():
		var role_options: Array = ["house"] if catalog[index].begins_with("House ") else roles[catalog[index]]
		for placement: Dictionary in placements:
			if placement["kind"] == "building" and placement["role"] in role_options and not canonical_ids.has(placement["name"]):
				canonical_ids[placement["name"]] = index
				break
	for placement: Dictionary in placements:
		if placement["kind"] == "building":
			var index: int = canonical_ids.get(placement["name"], -1)
			var service: String = catalog[index] if index >= 0 else ""
			var door: Vector2i = _building(map, terrain, placement, index, service)
			used[door] = true
			used[door + Vector2i.DOWN] = true
	var streets: Dictionary = _main_streets(terrain)
	var half_width: int = TianxuMaps.settlement_road_half_width(city)
	for side: String in TianxuMaps.TOWN_GATES:
		var direction: Vector2i = TianxuMaps.TOWN_GATES[side]
		var approach: Array[Vector2i] = _gate_approach(plan["portals"], terrain, streets, map.terrain_underlays, direction, extent, half_width)
		var edge: Vector2i = approach[0]
		var entry: Vector2i = edge - direction
		_open_road(map, terrain, approach, direction, used, side, side.capitalize() + " Road", half_width)
		map.spawns[side] = entry
	map.spawns["arrival"] = map.spawns["south"]
	_add_settlement_content(map, terrain, plan, used, city)
	map.rows = MapBuilder.to_rows(terrain)
	if not city:
		# The three-tile margin blends the village into its surroundings.
		map.exterior_art.append({
			"bounds": Rect2i(Vector2i.ZERO, extent).grow(3),
			"layers": ["res://assets/village_art/" + map.id + "_illustration.webp"],
			"illustrated_village": true,
			"linear_filter": true,
		})


static func _building(map: MapDef, terrain: Array[PackedStringArray], placement: Dictionary, index: int, service: String) -> Vector2i:
	var address: Vector2i = point(placement["door"])
	var footprint: Array = placement["footprint"]
	var lot := Rect2i(int(footprint[0]), int(footprint[1]), int(footprint[2]), int(footprint[3]))
	var source_art: String = placement["asset"]
	var art: String = FACADES.get(source_art, source_art)
	var outside: Vector2i = address + Vector2i.DOWN
	var body: Rect2i = OverworldArt.facade_footprint(art, address, lot)
	for y: int in range(body.position.y, body.end.y):
		for x: int in range(body.position.x, body.end.x):
			map.terrain_underlays[Vector2i(x, y)] = terrain[y][x]
			MapBuilder.set_tile(terrain, Vector2i(x, y), "#")
	map.landmarks.append({
		"asset": art, "tile": address, "lot": body, "width": lot.size.x, "index": index,
		"threshold": Vector2(0.5, 1.0), "source_name": placement["name"],
		"painted": map.id.contains("_village"),
	})
	if index >= 0:
		var id: String = "%s@%d" % [map.id, index]
		map.locations[id] = {"name": service, "door": address, "outside": outside}
		TianxuMaps._door(map, terrain, address, id, "arrival")
	else:
		map.terrain_underlays[address] = terrain[address.y][address.x]
		MapBuilder.set_tile(terrain, address, "O")
		map.interactables[address] = {"name": placement["name"], "line": str(placement["name"]), "action": "read"}
	return address


static func _open_road(map: MapDef, terrain: Array[PackedStringArray], approach: Array[Vector2i], outward: Vector2i, used: Dictionary, spawn: String, label: String, town_width: int = 0) -> void:
	var cross := Vector2i(-outward.y, outward.x)
	var bounds := Rect2i(Vector2i.ZERO, Vector2i(terrain[0].size(), terrain.size()))
	var half_width: int = maxi(1, town_width)
	for offset: int in range(-half_width, half_width + 1):
		var mouth: Vector2i = approach[0] + cross * offset
		if not _lane_is_clear(approach, cross * offset, terrain, map.terrain_underlays, bounds, town_width > 0 or offset == 0):
			continue
		for base: Vector2i in approach:
			var tile: Vector2i = base + cross * offset
			var code: String = terrain[tile.y][tile.x]
			MapBuilder.set_tile(terrain, tile, "=" if code in ["~", "="] else ":")
			used[tile] = true
		var warp: Dictionary = {
			"target_map": TianxuMaps.WORLD_ID, "target_spawn": spawn, "label": label, "show_label": offset == 0,
		}
		if town_width > 0:
			warp["road_lane"] = offset
			warp["entry_direction"] = outward
			warp["show_label"] = false
		map.warps[map.pos_key(mouth)] = warp


static func _lane_is_clear(approach: Array[Vector2i], offset: Vector2i, terrain: Array[PackedStringArray], foundations: Dictionary, bounds: Rect2i, bridge: bool) -> bool:
	for base: Vector2i in approach:
		var tile: Vector2i = base + offset
		if not bounds.has_point(tile) or foundations.has(tile) or terrain[tile.y][tile.x] in ["l", "W", "D", "O"]:
			return false
		if not bridge and terrain[tile.y][tile.x] == "~":
			return false
	return true


static func _gate_approach(portals: Array, terrain: Array[PackedStringArray], streets: Dictionary, foundations: Dictionary, direction: Vector2i, extent: Vector2i, half_width: int) -> Array[Vector2i]:
	var edge: Vector2i = extent / 2
	if direction.x != 0:
		edge.x = extent.x - 1 if direction.x > 0 else 0
	else:
		edge.y = extent.y - 1 if direction.y > 0 else 0
	var bounds := Rect2i(Vector2i.ZERO, extent)
	var alongside := Vector2i(-direction.y, direction.x)
	for portal: Dictionary in portals:
		var address: Vector2i = point(portal["tile"])
		if (direction.x != 0 and address.x == edge.x) or (direction.y != 0 and address.y == edge.y):
			var authored: Array[Vector2i] = _link_gate(address, direction, terrain, streets, foundations)
			if _road_fits(authored, alongside, half_width, terrain, foundations, bounds):
				return authored
	var half: int = floori((extent.y if direction.x != 0 else extent.x) * 0.5)
	var best: Array[Vector2i] = []
	var best_cost: int = 100000
	for offset: int in range(2 - half, half - 1):
		var candidate: Array[Vector2i] = _link_gate(edge + alongside * offset, direction, terrain, streets, foundations)
		var cost: int = candidate.size() * 5 + absi(offset)
		if cost < best_cost and _road_fits(candidate, alongside, half_width, terrain, foundations, bounds):
			best = candidate
			best_cost = cost
	return best


static func _road_fits(approach: Array[Vector2i], alongside: Vector2i, half_width: int, terrain: Array[PackedStringArray], foundations: Dictionary, bounds: Rect2i) -> bool:
	if approach.is_empty():
		return false
	for lane: int in range(-half_width, half_width + 1):
		if not _lane_is_clear(approach, alongside * lane, terrain, foundations, bounds, true):
			return false
	return true


static func _link_gate(edge: Vector2i, direction: Vector2i, terrain: Array[PackedStringArray], streets: Dictionary, foundations: Dictionary) -> Array[Vector2i]:
	var line: Array[Vector2i] = [edge]
	for distance: int in range(1, mini(16, terrain.size() - 1)):
		var tile: Vector2i = edge - direction * distance
		if foundations.has(tile) or terrain[tile.y][tile.x] in ["l", "W", "D", "O"]:
			break
		line.append(tile)
		if distance >= 2 and streets.has(tile):
			return line
	return []


static func _main_streets(terrain: Array[PackedStringArray]) -> Dictionary:
	var bounds := Rect2i(Vector2i.ZERO, Vector2i(terrain[0].size(), terrain.size()))
	var visited: Dictionary = {}
	var main: Dictionary = {}
	for y: int in bounds.size.y:
		for x: int in bounds.size.x:
			var start := Vector2i(x, y)
			if visited.has(start) or terrain[y][x] not in [":", "="]:
				continue
			var street: Dictionary = {start: true}
			var queue: Array[Vector2i] = [start]
			visited[start] = true
			var cursor: int = 0
			while cursor < queue.size():
				var tile: Vector2i = queue[cursor]
				cursor += 1
				for direction: Vector2i in TianxuMaps.CARDINAL:
					var next: Vector2i = tile + direction
					if bounds.has_point(next) and not visited.has(next) and terrain[next.y][next.x] in [":", "="]:
						street[next] = true
						visited[next] = true
						queue.append(next)
			if street.size() > main.size():
				main = street
	return main



func _add_settlement_content(map: MapDef, terrain: Array[PackedStringArray], plan: Dictionary, used: Dictionary, city: bool) -> void:
	var start: Vector2i = map.spawns["start"]
	var rift: Vector2i = nearest(terrain, start + Vector2i(3, -6), used, ":", Vector2i.DOWN)
	var rift_arrival: Vector2i = rift + Vector2i.DOWN
	MapBuilder.set_tile(terrain, rift, "R")
	map.spawns["rift"] = rift_arrival
	used[rift] = true
	used[rift_arrival] = true
	for entry: Array in [["notice_board", "Notice Board", "notice", Vector2i(-3, -4)],
		["bamboo_signpost", map.display_name, "read", Vector2i(2, -3)],
		["lantern_tower_lit", "Lantern Network", "network", Vector2i(4, -4)]]:
		if entry[2] == "network" and not city:
			continue
		var tile: Vector2i = nearest(terrain, start + (entry[3] as Vector2i), used, ".gF,", Vector2i.DOWN)
		var line: String = "The paved streets connect the public halls, market and roads out of town."
		if entry[0] == "bamboo_signpost":
			var addresses: Array[String] = []
			for location: Dictionary in map.locations.values():
				if not str(location["name"]).begins_with("House"):
					addresses.append(location["name"])
			line = "%s. %s" % [line, ", ".join(addresses)]
		TianxuDistricts.fixture(map, terrain, tile, entry[0], entry[1], line, entry[2])
		if entry[0] == "bamboo_signpost":
			map.spawns["directory"] = tile + Vector2i.DOWN
			used[map.spawns["directory"]] = true
		used[tile] = true
	_add_posts(map, terrain, plan["placements"], used, map.id)
	_add_props(map, terrain, plan["placements"], used)
	if not city:
		var trainer: Vector2i = nearest(terrain, start + Vector2i(6, -7), used, WALKABLE)
		map.npcs.append(TianxuMaps._npc(map.id + ":trainer", "Sparring Coach", trainer, "campaign_sparring"))


static func nearest(terrain: Array, center: Vector2i, reserved: Dictionary, allowed: String, enter_from: Vector2i = Vector2i.ZERO) -> Vector2i:
	var width: int = terrain[0].length() if terrain[0] is String else terrain[0].size()
	var extent := Vector2i(width, terrain.size())
	var inner := Rect2i(Vector2i.ONE, extent - Vector2i(2, 2))
	for radius: int in range(maxi(extent.x, extent.y)):
		for y: int in range(-radius, radius + 1):
			for x: int in range(-radius, radius + 1):
				if maxi(absi(x), absi(y)) != radius:
					continue
				var tile: Vector2i = center + Vector2i(x, y)
				if not inner.has_point(tile) or reserved.has(tile) or not terrain[tile.y][tile.x] in allowed:
					continue
				var front: Vector2i = tile + enter_from
				if enter_from == Vector2i.ZERO or (not reserved.has(front) and terrain[front.y][front.x] in WALKABLE):
					return tile
	return Vector2i(-1, -1)


static func _add_posts(map: MapDef, terrain: Array[PackedStringArray], placements: Array, used: Dictionary, source_id: String, offset: Vector2i = Vector2i.ZERO) -> void:
	for placement: Dictionary in placements:
		if placement["kind"] != "npc":
			continue
		# Named instructors have a single service location rather than an outdoor duplicate.
		if placement.get("character_id") == map.biome + "_instructor":
			continue
		var tile: Vector2i = point(placement["tile"]) + offset
		if tile.x < 0 or tile.y < 0 or tile.y >= terrain.size() or tile.x >= terrain[0].size():
			continue
		if used.has(tile) or not terrain[tile.y][tile.x] in WALKABLE:
			tile = nearest(terrain, tile, used, WALKABLE)
		if tile.x < 0:
			continue
		var id: String = source_id + ":" + str(placement["id"])
		var role: String = "world_guard" if placement["asset"] == "city_guard" else ""
		var name_text: String = placement["name"]
		var art: String = placement["asset"]
		if placement["role"] == "training":
			name_text = "Sparring Coach"
			art = "city_guard"
			role = "campaign_sparring"
		var npc: Dictionary = TianxuMaps._npc(id, name_text, tile, role)
		npc["asset_id"] = art
		npc["source_id"] = placement["id"]
		npc["dialogue"] = ["The main road leads through %s." % map.display_name]
		map.npcs.append(npc)
		used[tile] = true


static func _add_props(map: MapDef, terrain: Array[PackedStringArray], placements: Array, used: Dictionary, offset: Vector2i = Vector2i.ZERO) -> void:
	for placement: Dictionary in placements:
		if placement["kind"] != "prop":
			continue
		if placement["asset"] in ["city_gate", "paifang_gate"]:
			continue
		var tile: Vector2i = point(placement["tile"]) + offset
		if tile.x < 0 or tile.y < 0 or tile.y >= terrain.size() or tile.x >= terrain[0].size() or used.has(tile):
			continue
		var ground: String = terrain[tile.y][tile.x]
		if map.id == TianxuMaps.WORLD_ID and ground == "#":
			continue
		var art: String = PROP_ART.get(placement["asset"], placement["asset"])
		if placement["blocking"] and ground in WALKABLE and ground != ":" and ground != "=":
			map.terrain_underlays[tile] = ground
			MapBuilder.set_tile(terrain, tile, "O")
		elif ground in ["D", "R"]:
			continue
		map.props.append({"asset": art, "tile": tile})


func region_contents(map: MapDef, terrain: Array[PackedStringArray], school: String, origin: Vector2i, used: Dictionary) -> void:
	var source_id: String = "region_" + school
	var placements: Array = metadata(source_id)["placements"]
	var offset: Vector2i = origin - map.world_origin
	_add_posts(map, terrain, placements, used, source_id, offset)
	_add_props(map, terrain, placements, used, offset)


func border(map: MapDef, schools: Array) -> void:
	var terrain: Array[PackedStringArray] = grid(map.id)
	var plan: Dictionary = metadata(map.id)
	var used: Dictionary = {}
	for portal: Dictionary in plan["portals"]:
		var first: bool = portal["to"] == "region_" + str(schools[0])
		var gate: Vector2i = point(portal["tile"])
		var outward := Vector2i.UP if gate.y == 0 else Vector2i.DOWN
		var arrival: Vector2i = gate - outward * 3
		var school: String = schools[0 if first else 1]
		var road: Array[Vector2i] = [gate, gate - outward, gate - outward * 2, arrival]
		_open_road(map, terrain, road, outward, used, "pass_a" if first else "pass_b", "Road to " + school.capitalize())
		map.spawns["arrival_a" if first else "arrival_b"] = arrival
		var sign: Vector2i = nearest(terrain, arrival + Vector2i(3, 0), used, WALKABLE)
		TianxuDistricts.fixture(map, terrain, sign, "bamboo_signpost", "%s Dominion" % school.capitalize(), "This road leads to %s." % school.capitalize())
		used[sign] = true
	# The renderer reads exit_biome along the northern half.
	map.exit_biome = schools[0]
	map.biome = schools[1]
	for placement: Dictionary in plan["placements"]:
		if placement["kind"] == "building":
			used[_building(map, terrain, placement, -1, "")] = true
	MainlandLandscape.dress_pass(map.id, terrain, plan["placements"], used)
	_add_posts(map, terrain, plan["placements"], used, map.id)
	_add_props(map, terrain, plan["placements"], used)
	var duel: Vector2i = nearest(terrain, Vector2i(7, 19), used, WALKABLE)
	map.npcs.append(TianxuMaps._npc(map.id + "_duelist", "Pass Duelist", duel, "world_duelist"))
	map.rows = MapBuilder.to_rows(terrain)
