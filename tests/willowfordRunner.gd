extends Node

var _failures: int = 0


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	var game := GameController.new()
	add_child(game)
	var button: Button = game._title_screen.find_child("WillowfordWalkButton", true, false)
	_check("the title offers Willowford Walk", button != null and button.visible)
	if button != null:
		button.pressed.emit()
	var walk := game._ui_layer.get_node_or_null("WillowfordWalk") as WillowfordWalk
	_check("the map opens from the title", walk != null and not game._title_screen.visible)
	if walk == null:
		get_tree().quit(1)
		return
	await _frames()

	for node: Node in walk.landscape.get_children():
		var layer := node as TileMapLayer
		_check("%s uses the same atlas and collision data" % node.name, layer != null and layer.tile_set == walk.ground.tile_set)
	var road: TileMapLayer = walk.landscape.get_node("Road")
	_check("the three-lane road keeps its material and edge masks across the boundary", _matching_strip(road, 24, 27))
	_check("every lane stays open through the transition buffer", _road_is_open(walk))
	_check("the five-tile river keeps its material and edge masks across the boundary", _matching_strip(walk.river, 16, 21))
	_check("the north ridge crosses with matching geometry", _matching_strip(walk.cliffs, 0, 7))
	var river_source: TileSetAtlasSource = walk.river.tile_set.get_source(2)
	var water_cell: Vector2i = walk.river.get_cell_atlas_coords(Vector2i(33, 18))
	_check("the shared water frames stay on the same animation", river_source.get_tile_animation_frames_count(water_cell) == 4)
	_check("water, the forest edge, tree trunks and building bases block walking",
		not walk.can_walk(Vector2i(33, 18)) and not walk.can_walk(Vector2i(35, 34))
		and not walk.can_walk(Vector2i(35, 37)) and not walk.can_walk(Vector2i(21, 32)))
	_check("both bridges and the ridge lookout can be reached from town", _reaches_landmarks(walk))
	walk.player.place_at_tile(Vector2i(30, 24))
	walk.player.face_direction(Vector2i.UP, false)
	walk._interact()
	_check("the roadside sign opens dialogue and pauses walking", walk._dialogue.visible
		and not walk.request_step(Vector2i.RIGHT))
	walk._dialogue.cancel()

	var before: Vector2i = Vector2i(33, 25)
	var after: Vector2i = Vector2i(34, 25)
	walk.player.place_at_tile(before)
	walk.camera.reset_smoothing()
	await _frames()
	var camera: Camera2D = walk.player.get_viewport().get_camera_2d()
	var center_before: Vector2 = camera.get_screen_center_position()
	var half_view: float = camera.get_viewport().get_visible_rect().size.x * 0.5 / camera.zoom.x
	var seam: float = 34 * Config.TILE_SIZE
	_check("the camera sees ground well into both districts before crossing", center_before.x - half_view < seam - 160
		and center_before.x + half_view > seam + 160 and walk._area_name.text == WillowfordWalk.TOWN)
	if walk.request_step(Vector2i.RIGHT):
		await walk.player.step_finished
		await _frames()
	_check("the route name changes while the same camera moves by one tile",
		walk.player.tile_pos == after and walk._area_name.text == WillowfordWalk.TRAIL
		and walk.player.get_viewport().get_camera_2d() == camera
		and is_equal_approx(camera.get_screen_center_position().x - center_before.x, Config.TILE_SIZE))
	if walk.request_step(Vector2i.LEFT):
		await walk.player.step_finished
		await _frames()
	_check("walking back keeps the exact lane and restores the town name", walk.player.tile_pos == before
		and walk._area_name.text == WillowfordWalk.TOWN)
	walk._close()
	await _frames()
	_check("the walk returns to the title", game._title_screen.visible and not is_instance_valid(walk))
	get_tree().quit(0 if _failures == 0 else 1)


func _frames() -> void:
	for frame: int in 6:
		await get_tree().physics_frame


func _matching_strip(layer: TileMapLayer, start: int, end: int) -> bool:
	for row: int in range(start, end):
		var town := Vector2i(33, row)
		var trail := Vector2i(34, row)
		var source: int = layer.get_cell_source_id(town)
		if source < 0 or source != layer.get_cell_source_id(trail):
			return false
		if layer.get_cell_atlas_coords(town) != layer.get_cell_atlas_coords(trail):
			return false
	return true


func _reaches_landmarks(walk: WillowfordWalk) -> bool:
	var visited: Dictionary[Vector2i, bool] = {WillowfordWalk.START: true}
	var queue: Array[Vector2i] = [WillowfordWalk.START]
	var cursor: int = 0
	while cursor < queue.size():
		var tile: Vector2i = queue[cursor]
		cursor += 1
		for direction: Vector2i in TianxuMaps.CARDINAL:
			var next: Vector2i = tile + direction
			if not visited.has(next) and walk.can_walk(next):
				visited[next] = true
				queue.append(next)
	return visited.has(Vector2i(18, 17)) and visited.has(Vector2i(52, 16)) \
		and visited.has(Vector2i(40, 8)) and visited.has(Vector2i(62, 23))


func _road_is_open(walk: WillowfordWalk) -> bool:
	for x: int in range(28, 40):
		for y: int in range(24, 27):
			if not walk.can_walk(Vector2i(x, y)):
				return false
	return true


func _check(label: String, condition: bool) -> void:
	print("%s: %s" % ["PASS" if condition else "FAIL", label])
	if not condition:
		_failures += 1
