extends Node

var _failures: int = 0


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	var geography := TianxuMaps.new(0, TianxuWorld.settlements())
	var exterior := TianxuExterior.new(geography)
	var lanes: int = 0
	var warmed: int = 0
	for id: String in exterior.areas:
		var map: MapDef = exterior.area(id)
		var lot: Rect2i = exterior.areas[id]
		var first: MapDef = exterior.window(lot.get_center())
		for side: String in exterior.mouths[id]:
			var mouth: Dictionary = exterior.mouths[id][side]
			var direction: Vector2i = mouth["outward"]
			var shoulder := Vector2i(-direction.y, direction.x)
			var outer: Vector2i = exterior.outside(id, side)
			var window: MapDef = exterior.window(outer + direction * 24)
			var started: int = Time.get_ticks_usec()
			var normal: MapDef = exterior.window(outer)
			warmed = maxi(warmed, Time.get_ticks_usec() - started)
			for lane: int in range(-int(mouth["width"]), int(mouth["width"]) + 1):
				var road: Vector2i = outer + shoulder * lane
				var edge: Vector2i = road - direction
				if exterior.area_at(road) != TianxuMaps.WORLD_ID or exterior.area_at(edge) != id:
					_fail("Overlapping geography at %s %s lane %d" % [id, side, lane])
				elif normal.get_tile_char(road - normal.world_origin) not in [":", "="] \
					or map.get_tile_char(edge - map.world_origin) not in [":", "="]:
					_fail("Closed road at %s %s lane %d" % [id, side, lane])
				elif normal.get_tile_char(edge - normal.world_origin) != map.get_tile_char(edge - map.world_origin):
					_fail("Rendered tile differs from collision data at %s %s lane %d" % [id, side, lane])
				for offset: int in range(-5, 9):
					var tile: Vector2i = road + direction * offset
					var a: String = first.get_terrain_char(tile - first.world_origin)
					var b: String = window.get_terrain_char(tile - window.world_origin)
					if first.is_in_bounds(tile - first.world_origin) and window.is_in_bounds(tile - window.world_origin) and a != b:
						_fail("Stream order changed the approach at %s %s %s" % [id, side, tile])
				lanes += 1
	_check("all 48 settlements and 17 passes have walkable matching road edges", lanes == 1158 and _failures == 0)
	print("Slowest nearby 96 × 96 composition in this traversal: %.2f ms" % (warmed / 1000.0))

	_check_road_network(exterior)

	var game := GameController.new()
	add_child(game)
	game._title_screen._new_story_button.pressed.emit()
	game._title_screen._begin_button.pressed.emit()
	while not game._story_scene_id.is_empty():
		game._dialogue_box.advance()
	await get_tree().process_frame
	await _walk_crossings(game, "sword_city", "west")
	await _walk_crossings(game, "water_village3", "west")
	await _click_capital_road(game)
	await _check_galehaven_layers(game)
	await _check_galehaven_crossings(game)
	await _check_galehaven_doors(game)
	await _walk_crossings(game, "pass_sword_fist", "a")
	await _walk_crossings(game, "pass_spear_sword", "b")
	get_tree().quit(0 if _failures == 0 else 1)


func _check_road_network(exterior: TianxuExterior) -> void:
	var size: Vector2i = TianxuMaps.WORLD_SIZE
	var walkable := PackedByteArray()
	var road := PackedByteArray()
	var district := PackedByteArray()
	walkable.resize(size.x * size.y)
	road.resize(walkable.size())
	district.resize(walkable.size())
	var gate_links: Dictionary = {}
	var area_index: int = 0
	for id: String in exterior.areas:
		area_index += 1
		var rect: Rect2i = exterior.areas[id]
		for y: int in range(rect.position.y, rect.end.y):
			for x: int in range(rect.position.x, rect.end.x):
				district[y * size.x + x] = area_index
		for side: String in exterior.mouths[id]:
			var mouth: Dictionary = exterior.mouths[id][side]
			var outward: Vector2i = mouth["outward"]
			var shoulder := Vector2i(-outward.y, outward.x)
			for lane: int in range(-int(mouth["width"]), int(mouth["width"]) + 1):
				var outside: Vector2i = exterior.outside(id, side, lane)
				var edge: Vector2i = outside - outward
				gate_links[edge.y * size.x + edge.x] = outside.y * size.x + outside.x

	# Sample the composed windows, including road fixtures and exact transition mouths.
	const STRIDE: int = 64
	for y: int in range(0, size.y, STRIDE):
		for x: int in range(0, size.x, STRIDE):
			var block := Rect2i(x, y, STRIDE, STRIDE)
			var map: MapDef = exterior.window(block.get_center())
			for gy: int in range(y, block.end.y):
				for gx: int in range(x, block.end.x):
					var index: int = gy * size.x + gx
					var code: String = map.get_tile_char(Vector2i(gx, gy) - map.world_origin)
					road[index] = int(code in [":", "="])
					walkable[index] = int(road[index] != 0 or (district[index] != 0 and code in [".", "g", "F", ",", "R"]))
			for item: Dictionary in map.npcs + map.pickups:
				var pos: Vector2i = item["pos"] + map.world_origin
				if block.has_point(pos):
					var index: int = pos.y * size.x + pos.x
					walkable[index] = 0
					road[index] = 0

	var start: Vector2i = exterior.outside("sword_city", "south")
	var start_index: int = start.y * size.x + start.x
	var queue := PackedInt32Array([start_index])
	var cursor: int = 0
	walkable[start_index] = 2
	while cursor < queue.size():
		var index: int = queue[cursor]
		cursor += 1
		var x: int = index % size.x
		for step: int in [-1, 1, -size.x, size.x]:
			var next: int = index + step
			if next < 0 or next >= walkable.size() or (step == -1 and x == 0) or (step == 1 and x == size.x - 1):
				continue
			if walkable[next] != 1:
				continue
			if district[index] != district[next] and gate_links.get(index, -1) != next and gate_links.get(next, -1) != index:
				continue
			walkable[next] = 2
			queue.append(next)

	var isolated: int = 0
	for index: int in road.size():
		if road[index] != 0 and walkable[index] != 2:
			if isolated < 5:
				print("Unreachable road tile: ", Vector2i(index % size.x, floori(float(index) / size.x)))
			isolated += 1
	_check("every unoccupied road tile connects through the mainland and real gate crossings (%d isolated)" % isolated, isolated == 0)


func _click_capital_road(game: GameController) -> void:
	var id: String = "sword_city"
	var town: MapDef = game._campaign_map(id)
	var start: Vector2i = town.spawns["south"]
	var target: Vector2i = start + Vector2i.UP * 2
	game._load_campaign_map(id, start)
	game._begin_approach(target)
	for frame: int in 120:
		if game._player_actor.tile_pos == target:
			break
		await get_tree().physics_frame
	_check("clicking a plain capital road walks to the chosen tile", game._player_actor.tile_pos == target)


func _check_galehaven_layers(game: GameController) -> void:
	var map: MapDef = game._campaign_map("wind_city")
	_check("Galehaven uses code-drawn blocks with 54 registered locations", map.exterior_art.size() == 1 and map.exterior_art[0].has("streets")
		and map.locations.size() == 54)
	var start: Vector2i = GalehavenLayout.local_tile(GalehavenLayout.BRIDGE_START)
	var target: Vector2i = GalehavenLayout.local_tile(GalehavenLayout.GATE_ARRIVAL)
	game._load_campaign_map(map.id, start)
	var visited: Dictionary = {GalehavenLayout.local_tile(GalehavenLayout.PLAZA): true}
	var queue: Array[Vector2i] = [GalehavenLayout.local_tile(GalehavenLayout.PLAZA)]
	var cursor := 0
	while cursor < queue.size():
		var tile: Vector2i = queue[cursor]
		cursor += 1
		for step: Vector2i in TianxuMaps.CARDINAL:
			var next: Vector2i = tile + step
			if not visited.has(next) and map.get_tile_char(next) in [":", "g", "=", "D", "R"] \
					and game._is_tile_walkable(next):
				visited[next] = true
				queue.append(next)
	var accessible: int = 0
	for room: String in map.locations:
		var location: Dictionary = map.locations[room]
		if visited.has(location["outside"]) and visited.has(location["door"]):
			accessible += 1
		else:
			_fail("Galehaven room approach is disconnected: " + room)
	_check("all 54 Galehaven entrances are connected by roads", accessible == 54)
	for index: int in TianxuDistricts.CITY_BUILDINGS.size():
		var room := "%s@%d" % [map.id, index]
		_check_on_failure("missing Galehaven story entrance " + room,
			map.locations.has(room) and map.locations[room]["name"] == TianxuDistricts.CITY_BUILDINGS[index])
	for side: String in ["north", "east", "south", "west"]:
		_check_on_failure("Galehaven city gate is connected: " + side, visited.has(map.spawns[side]))
	_check("Galehaven exposes the in-game review controls", game._galehaven_controls.visible)
	game._galehaven_anchors.button_pressed = true
	_check("Design Anchors draws over the live map", game._galehaven_review.visible)
	game._galehaven_gate.button_pressed = true
	var view: MapView = game._map_view
	_check("Galehaven terrain is drawn without map tiles",
		view.ground_layer.get_cell_source_id(GalehavenLayout.local_tile(GalehavenLayout.PLAZA)) == -1
		and view._exterior_ground.get_child(0) is GalehavenPixels)
	_check("code-drawn roofs and feet-sorted structures are present",
		view._exterior_roofs.get_child_count() == 59 and view._pixel_structures.get_child_count() == 59 + 136
		and view._pixel_structures.y_sort_enabled and view._props.y_sort_enabled
		and view._exterior_roofs.z_index > game._player_actor.z_index)
	game._begin_approach(target)
	for frame: int in 1200:
		if game._player_actor.tile_pos == target and not game._player_actor.is_moving:
			break
		await get_tree().physics_frame
	_check("the player walks through Galehaven's southern gate", game._player_actor.tile_pos == target)
	_check("Gate Walkthrough completes using actual steps",
		game._galehaven_review.status().begins_with("Walkthrough complete"))
	game._galehaven_gate.button_pressed = false
	game._galehaven_anchors.button_pressed = false


func _check_galehaven_crossings(game: GameController) -> void:
	var city := game._campaign_map("wind_city")
	for side: String in TianxuMaps.TOWN_GATES:
		var outward: Vector2i = TianxuMaps.TOWN_GATES[side]
		var outside := game._exterior.outside(city.id, side, 1)
		game._profile.campaign["last_arrival"] = city.id
		game._load_world_at(outside)
		game._player_actor.face_direction(-outward, false)
		await game._handle_move_input(-outward)
		_check("enter enlarged Galehaven from " + side, game._current_map == city)
		game._player_actor.face_direction(outward, false)
		for step in GalehavenLayout.LOCAL_SCALE:
			if game._current_map != city:
				break
			await game._handle_move_input(outward)
		_check("return to the same mainland lane at " + side,
			game._current_map.id == TianxuMaps.WORLD_ID and game._saved_world_tile() == outside)
	for room in city.locations:
		var place: Dictionary = city.locations[room]
		var door: Vector2i = place["door"]
		_check_on_failure("missing registered threshold " + room,
			city.get_tile_char(door) == "D" and city.warps[city.pos_key(door)]["target_map"] == room)


func _check_galehaven_doors(game: GameController) -> void:
	var city := game._campaign_map("wind_city")
	game._load_campaign_map(city.id, city.spawns.start)
	var origin: Vector2i = city.spawns.start
	var visited := {origin: true}
	var queue: Array[Vector2i] = [origin]
	var cursor := 0
	while cursor < queue.size():
		var pos := queue[cursor]
		cursor += 1
		for direction: Vector2i in TianxuMaps.CARDINAL:
			var next := pos + direction
			if visited.has(next) or city.get_tile_char(next) == "D" or not game._is_tile_walkable(next):
				continue
			visited[next] = true
			queue.append(next)
	for pixel: Vector2 in [Vector2(691, 959), Vector2(758, 959), Vector2(702, 72), Vector2(743, 72),
			Vector2(34, 562), Vector2(72, 562), Vector2(1374, 562), Vector2(1414, 562),
			Vector2(620, 769), Vector2(1200, 850), Vector2(1000, 980)]:
		_check_on_failure("solid pier, house or water at %s" % pixel,
			not game._is_tile_walkable(GalehavenLayout.foot_tile(pixel)))
	for tile in [Vector2i(76, 111), Vector2i(81, 111), Vector2i(39, 159), Vector2i(40, 159)]:
		_check_on_failure("Stele garden and guesthouse approaches at %s" % tile, visited.has(tile))
	var isolated := 0
	for y in city.get_height():
		for x in city.get_width():
			var pos := Vector2i(x, y)
			if city.get_tile_char(pos) == ":" and not visited.has(pos) and game._is_tile_walkable(pos):
				isolated += 1
	_check("every unoccupied Galehaven road cell is reachable with door transitions active (%d isolated)" % isolated, isolated == 0)
	for room in city.locations:
		var place: Dictionary = city.locations[room]
		_check_on_failure("threshold access " + str(room), visited.has(place.outside))
		game._player_actor.place_at_tile(place.outside)
		game._profile.tile_pos = place.outside
		game._player_actor.face_direction(Vector2i.UP, false)
		await game._handle_move_input(Vector2i.UP)
		while game._input_locked:
			await get_tree().physics_frame
		if game._current_map.id != room:
			_fail("entry " + str(room))
			continue
		game._player_actor.face_direction(Vector2i.DOWN, false)
		await game._handle_move_input(Vector2i.DOWN)
		while game._input_locked:
			await get_tree().physics_frame
		_check("enter and return at " + str(place.name), game._current_map == city and game._player_actor.tile_pos == place.outside)


func _check_on_failure(message: String, result: bool) -> void:
	if not result:
		_fail(message)


func _walk_crossings(game: GameController, id: String, side: String) -> void:
	var exterior: TianxuExterior = game._exterior
	var part: MapDef = game._campaign_map(id)
	var direction: Vector2i = exterior.mouths[id][side]["outward"]
	var outer: Vector2i = exterior.outside(id, side, 1)
	var edge: Vector2i = outer - direction
	var next: Vector2i = edge - direction
	game._profile.time_slot = 0
	game._profile.campaign["last_arrival"] = id
	game._load_world_at(outer)
	await get_tree().process_frame
	var scene: MapDef = game._exterior_view
	var tiles: TileSet = game._map_view.ground_layer.tile_set
	var before: Vector2 = game._camera.get_screen_center_position() + Vector2(game._current_map.world_origin * Config.TILE_SIZE)
	game._player_actor.face_direction(-direction, false)
	await game._handle_move_input(-direction)
	_check("walk into %s on the same physical tile with the same render" % id, game._current_map == part
		and game._player_actor.tile_pos + part.world_origin == edge
		and game._exterior_view == scene and game._map_view.ground_layer.tile_set == tiles)
	var after: Vector2 = game._camera.get_screen_center_position() + Vector2(game._current_map.world_origin * Config.TILE_SIZE)
	_check("the camera moves by one tile through %s" % id, after.is_equal_approx(before - Vector2(direction * Config.TILE_SIZE)))
	await game._handle_move_input(-direction)
	_check("the approach continues into %s" % id, game._player_actor.tile_pos + part.world_origin == next)
	game._player_actor.face_direction(direction, false)
	await game._handle_move_input(direction)
	await game._handle_move_input(direction)
	_check("walk back from %s onto the same lane" % id, game._current_map.id == TianxuMaps.WORLD_ID
		and game._saved_world_tile() == outer and game._exterior_view == scene)


func _check(message: String, passed: bool) -> void:
	if passed:
		print("PASS: ", message)
	else:
		_fail(message)


func _fail(message: String) -> void:
	print("FAIL: ", message)
	_failures += 1
