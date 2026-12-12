class_name TianxuExterior
extends RefCounted

const BUFFER: int = 12
const MAINLAND_PAINT = preload("res://data/mainlandPaint.gd")
# Short joins between road stubs left by the expanded exterior footprints.
const ROAD_JOINS: Array[Rect2i] = [
	Rect2i(756, 461, 1, 13),
	Rect2i(118, 466, 1, 23),
	Rect2i(521, 556, 9, 1),
	Rect2i(163, 824, 16, 1),
]
const OPEN: String = ".gF,:=s~T#l"
const LIQUID: String = "~s=l"

var world: TianxuMaps
var areas: Dictionary[String, Rect2i] = {}
var maps: Dictionary[String, MapDef] = {}
var mouths: Dictionary[String, Dictionary] = {}
var _aprons: Dictionary[Vector2i, String] = {}
var _turns: Dictionary[String, Transform2D] = {}
var _prepared: Dictionary[String, bool] = {}


func _init(source: TianxuMaps) -> void:
	world = source
	for id: String in world.anchors:
		var size: Vector2i = TianxuMaps.CITY_SIZE if world.places[id]["city"] else TianxuMaps.VILLAGE_SIZE
		areas[id] = Rect2i((world.anchors[id] as Vector2i) - size / 2, size)
	for id: String in world.passes:
		_place_pass(id)
	for join: Rect2i in ROAD_JOINS:
		for y: int in range(join.position.y, join.end.y):
			for x: int in range(join.position.x, join.end.x):
				_aprons[Vector2i(x, y)] = ":"


func area_at(point: Vector2i) -> String:
	for id: String in areas:
		if areas[id].has_point(point):
			return id
	return TianxuMaps.WORLD_ID


func area(id: String) -> MapDef:
	if not maps.has(id):
		var town: MapDef = world.settlement(id)
		town.world_origin = areas[id].position
		var exits: Dictionary = {}
		for side: String in TianxuMaps.TOWN_GATES:
			var outward: Vector2i = TianxuMaps.TOWN_GATES[side]
			exits[side] = {"center": (town.spawns[side] as Vector2i) + outward, "outward": outward,
				"width": TianxuMaps.settlement_road_half_width(world.places[id]["city"])}
		mouths[id] = exits
		maps[id] = town
	return maps[id]


func outside(id: String, side: String, lane: int = 0) -> Vector2i:
	if side.begins_with("pass_"):
		side = side.get_slice("_", 1)
	area(id)
	var exit: Dictionary = mouths[id][side]
	var outward: Vector2i = exit["outward"]
	var shoulder := Vector2i(-outward.y, outward.x)
	return areas[id].position + (exit["center"] as Vector2i) + outward + shoulder * lane


func nearest_road(id: String, point: Vector2i) -> Vector2i:
	area(id)
	var closest: Vector2i
	var distance: float = INF
	for side: String in mouths[id]:
		var candidate: Vector2i = outside(id, side)
		var squared: float = point.distance_squared_to(candidate)
		if squared < distance:
			closest = candidate
			distance = squared
	return closest


func restore_legacy_world(point: Vector2i) -> Vector2i:
	var id: String = area_at(point)
	return point if id == TianxuMaps.WORLD_ID else nearest_road(id, point)


func restore_legacy_pass(id: String, tile: Vector2i) -> Vector2i:
	return Vector2i(_turns[id] * Vector2(tile))


func window(center: Vector2i) -> MapDef:
	var bounds := Rect2i(TianxuMaps.window_origin(center), Vector2i.ONE * TianxuMaps.CHUNK_SIZE * 3)
	var nearby: Array[String] = []
	for id: String in areas:
		if bounds.grow(72).intersects(areas[id]):
			_prepare_aprons(id)
			if bounds.grow(BUFFER + 14).intersects(areas[id]):
				nearby.append(id)
	var map: MapDef = world.walk_window(center, true, _aprons)
	var grid: Array[PackedStringArray] = []
	for row: String in map.rows:
		grid.append(row.split(""))
	map.connected_exterior = true
	map.warps.clear()
	var sampling: Rect2i = bounds.grow(RockRelief.REACH)
	var important: Dictionary[Vector2i, bool] = {}
	for y: int in range(sampling.position.y, sampling.end.y):
		for x: int in range(sampling.position.x, sampling.end.x):
			var cell := Vector2i(x, y)
			if _aprons.has(cell):
				var tile: Vector2i = cell - bounds.position
				if bounds.has_point(cell):
					important[tile] = true
					grid[tile.y][tile.x] = _aprons[cell]
					map.terrain_underlays.erase(tile)
				else:
					map.terrain_fringe[tile] = _aprons[cell]
	for id: String in nearby:
		var lot: Rect2i = areas[id]
		var overlap: Rect2i = sampling.intersection(lot)
		var part: MapDef = area(id)
		if overlap.has_area():
			_remove_proxy_content(map, lot)
		for y: int in range(overlap.position.y, overlap.end.y):
			for x: int in range(overlap.position.x, overlap.end.x):
				var cell := Vector2i(x, y)
				var local: Vector2i = cell - lot.position
				var tile: Vector2i = cell - bounds.position
				var char: String = part.rows[local.y][local.x]
				var art: String = part.terrain_underlays.get(local, "town_wall" if world.places.has(id) and char == "#" else char)
				if world.places.has(id) and art == ":":
					var inset: int = mini(mini(local.x, local.y), mini(lot.size.x - local.x - 1, lot.size.y - local.y - 1))
					if inset >= 6:
						art = "town_paving"
				if not bounds.has_point(cell):
					map.terrain_fringe[tile] = art
					continue
				map.terrain_underlays.erase(tile)
				grid[tile.y][tile.x] = char
				if art != char:
					map.terrain_underlays[tile] = art
		_mark_road_tiles(map, part, bounds)
	_remove_apron_props(map, important)
	for entry: Array in MAINLAND_PAINT.REGIONS:
		var region := Rect2i(entry[0], entry[1], entry[2], entry[3])
		if bounds.intersects(region):
			region.position -= bounds.position
			map.exterior_art.append({
				"bounds": region,
				"layers": ["res://assets/village_art/" + entry[4]],
				"linear_filter": true,
			})
	for id: String in nearby:
		_add_area_content(map, area(id), bounds)
	map.rows = MapBuilder.to_rows(grid)
	return map


func _prepare_aprons(id: String) -> void:
	if _prepared.has(id):
		return
	_prepared[id] = true
	var part: MapDef = area(id)
	var lot: Rect2i = areas[id]
	for side: String in mouths[id]:
		var exit: Dictionary = mouths[id][side]
		var outward: Vector2i = exit["outward"]
		var cross := Vector2i(-outward.y, outward.x)
		var lip: Vector2i = lot.position + (exit["center"] as Vector2i)
		var half_width: int = exit["width"]
		var school: String = TianxuMaps.dominion_at(lip + outward)
		var origin: Vector2i = TianxuMaps._origin(TianxuWorld.GRID.find(school))
		var source: Array = world.exterior_region(school)
		var merges: Array[Vector2i] = _join_existing_road(lip, outward, cross, origin, source)
		for lane: int in range(-half_width, half_width + 1):
			var shore: Vector2i = lip + cross * lane
			if _base_code(shore + outward, origin, source) in LIQUID:
				var edge: Vector2i = shore - lot.position
				var row: String = part.rows[edge.y]
				part.rows[edge.y] = row.left(edge.x) + "=" + row.substr(edge.x + 1)
		for depth: int in range(1, BUFFER + 1):
			var shoulder_width: int = maxi(1, half_width - floori(float(depth - 1) / 3.0))
			for lane: int in range(-shoulder_width, shoulder_width + 1):
				var shore: Vector2i = lip + cross * lane
				var tile: Vector2i = shore + outward * depth
				if lot.has_point(tile):
					continue
				var old: String = _base_code(tile, origin, source)
				var approach: String = part.get_tile_char(shore - lot.position)
				_aprons[tile] = "=" if old in LIQUID or (approach == "=" and depth <= 3) else ":"
		for point: Vector2i in merges:
			if not _aprons.has(point):
				_aprons[point] = "=" if _base_code(point, origin, source) in LIQUID else ":"


func _join_existing_road(lip: Vector2i, outward: Vector2i, cross: Vector2i, origin: Vector2i, source: Array) -> Array[Vector2i]:
	var start: Vector2i = lip + outward * BUFFER
	var queue: Array[Vector2i] = [start]
	var previous: Dictionary[Vector2i, Vector2i] = {start: start}
	var cursor: int = 0
	while cursor < queue.size():
		var point: Vector2i = queue[cursor]
		cursor += 1
		if _base_code(point, origin, source) in [":", "="]:
			var road: Array[Vector2i] = []
			while point != start:
				road.append(point)
				point = previous[point]
			return road
		for direction: Vector2i in [outward, cross, -cross, -outward]:
			var next: Vector2i = point + direction
			var delta: Vector2i = next - lip
			if previous.has(next) or absi(delta.x) + absi(delta.y) > BUFFER + 14 or delta.x * outward.x + delta.y * outward.y <= 0:
				continue
			var code: String = _base_code(next, origin, source)
			if code in OPEN:
				previous[next] = point
				queue.append(next)
	return []


func _base_code(tile: Vector2i, origin: Vector2i, source: Array) -> String:
	var local: Vector2i = tile - origin
	return source[local.y][local.x] if Rect2i(Vector2i.ZERO, Vector2i.ONE * TianxuMaps.REGION_SIZE).has_point(local) else ""


func _remove_proxy_content(map: MapDef, lot: Rect2i) -> void:
	map.props = map.props.filter(func(item: Dictionary) -> bool: return not lot.has_point(map.world_origin + item["tile"]))
	map.npcs = map.npcs.filter(func(item: Dictionary) -> bool: return not lot.has_point(map.world_origin + item["pos"]))
	map.pickups = map.pickups.filter(func(item: Dictionary) -> bool: return not lot.has_point(map.world_origin + item["pos"]))
	for tile: Vector2i in map.interactables.keys():
		if lot.has_point(map.world_origin + tile):
			map.interactables.erase(tile)


func _add_area_content(map: MapDef, part: MapDef, bounds: Rect2i) -> void:
	var offset: Vector2i = part.world_origin - bounds.position
	for layer: Dictionary in part.exterior_art:
		var region: Rect2i = layer["bounds"]
		region.position += offset
		if region.intersects(Rect2i(Vector2i.ZERO, bounds.size)):
			var registered: Dictionary = layer.duplicate()
			registered["bounds"] = region
			if layer.has("roof"):
				var roof: Rect2 = layer["roof"]
				roof.position += Vector2(offset)
				registered["roof"] = roof
			map.exterior_art.append(registered)
	_copy_positions(part.landmarks, map.landmarks, "tile", offset, bounds.size)
	_copy_positions(part.props, map.props, "tile", offset, bounds.size)
	_copy_positions(part.npcs, map.npcs, "pos", offset, bounds.size)
	_copy_positions(part.pickups, map.pickups, "pos", offset, bounds.size)


func _copy_positions(from: Array[Dictionary], to: Array[Dictionary], key: String, offset: Vector2i, size: Vector2i) -> void:
	var view := Rect2i(Vector2i.ZERO, size).grow(6)
	for element: Dictionary in from:
		var tile: Vector2i = element[key] + offset
		if view.has_point(tile):
			var copy: Dictionary = element.duplicate()
			copy[key] = tile
			if element.has("lot"):
				var lot: Rect2i = element["lot"]
				lot.position += offset
				copy["lot"] = lot
			to.append(copy)


func _mark_road_tiles(map: MapDef, part: MapDef, view: Rect2i) -> void:
	for side: String in mouths[part.id]:
		var exit: Dictionary = mouths[part.id][side]
		var direction: Vector2i = exit["outward"]
		var cross := Vector2i(-direction.y, direction.x)
		var center: Vector2i = part.world_origin + (exit["center"] as Vector2i)
		if not view.grow(BUFFER).has_point(center):
			continue
		for lane: int in range(-int(exit["width"]), int(exit["width"]) + 1):
			for depth: int in range(-4, BUFFER + 1):
				var point: Vector2i = center + cross * lane + direction * depth - view.position
				map.exterior_roads[point] = {"target_map": part.id, "direction": -direction, "lip": depth == 0}


func _remove_apron_props(map: MapDef, roads: Dictionary[Vector2i, bool]) -> void:
	map.props = map.props.filter(func(item: Dictionary) -> bool: return not roads.has(item["tile"]))
	map.npcs = map.npcs.filter(func(item: Dictionary) -> bool: return not roads.has(item["pos"]))
	map.pickups = map.pickups.filter(func(item: Dictionary) -> bool: return not roads.has(item["pos"]))
	for tile: Vector2i in map.interactables.keys():
		if roads.has(tile):
			map.interactables.erase(tile)


func _place_pass(id: String) -> void:
	var data: Dictionary = world.passes[id]
	var native: MapDef = world.border_pass(id)
	var border_a: Vector2i = data["a"]
	var border_b: Vector2i = data["b"]
	var direction: Vector2i = border_b - border_a
	var old_a: Vector2i = native.spawns["arrival_a"]
	var along: Vector2i = direction if old_a.y < TianxuMaps.BORDER_SIZE.y / 2 else -direction
	var across := Vector2i(along.y, -along.x)
	var trans := Transform2D(Vector2(across), Vector2(along), Vector2.ZERO)
	var corner := Vector2i(trans * Vector2(TianxuMaps.BORDER_SIZE - Vector2i.ONE))
	trans.origin = Vector2(-corner.min(Vector2i.ZERO))
	_turns[id] = trans
	var size: Vector2i = corner.abs() + Vector2i.ONE
	var delta: Vector2i = Vector2i(trans * Vector2(old_a))
	var origin: Vector2i = border_a - direction * (TianxuMaps.BORDER_SIZE.y / 2 - 1) - delta + direction * 3
	var placed := MapDef.new()
	placed.id = id
	placed.display_name = native.display_name
	placed.fixed_geography = true
	placed.world_origin = origin
	placed.biome = native.biome
	areas[id] = Rect2i(origin, size)
	var grid: Array[PackedStringArray] = MapBuilder.blank(size, "#")
	for y: int in native.get_height():
		for x: int in native.get_width():
			var tile := Vector2i(trans * Vector2(x, y))
			grid[tile.y][tile.x] = native.rows[y][x]
	for tile: Vector2i in native.terrain_underlays:
		placed.terrain_underlays[Vector2i(trans * Vector2(tile))] = native.terrain_underlays[tile]
	for tile: Vector2i in native.interactables:
		placed.interactables[Vector2i(trans * Vector2(tile))] = native.interactables[tile]
	for entry: Array in [[native.props, placed.props, "tile"], [native.npcs, placed.npcs, "pos"], [native.landmarks, placed.landmarks, "tile"]]:
		for item: Dictionary in entry[0]:
			var copy: Dictionary = item.duplicate()
			copy[entry[2]] = Vector2i(trans * Vector2(item[entry[2]]))
			entry[1].append(copy)
	var exits: Dictionary = {}
	for side: String in ["a", "b"]:
		var original: Vector2i = native.spawns["arrival_" + side]
		var outward: Vector2i = -direction if side == "a" else direction
		var arrival := Vector2i(trans * Vector2(original))
		var edge: Vector2i = arrival + outward * 3
		var cross := Vector2i(-outward.y, outward.x)
		exits[side] = {"center": edge, "outward": outward, "width": 1}
		placed.spawns["arrival_" + side] = arrival
		for lane: int in range(-1, 2):
			for depth: int in range(4):
				var tile: Vector2i = edge + cross * lane - outward * depth
				if grid[tile.y][tile.x] != "=":
					grid[tile.y][tile.x] = ":"
			placed.warps[placed.pos_key(edge + cross * lane)] = {
				"target_map": TianxuMaps.WORLD_ID, "target_spawn": "pass_" + side, "label": "Border Road",
				"entry_direction": outward, "road_lane": lane, "show_label": false,
			}
	placed.rows = MapBuilder.to_rows(grid)
	mouths[id] = exits
	maps[id] = placed
