extends SceneTree

const MEADOW: Texture2D = preload("res://assets/world_expanded/biomes/spear/terrain.png")
const EARTH: Texture2D = preload("res://assets/world_expanded/biomes/wind/terrain.png")
const WATER: Texture2D = preload("res://assets/world_expanded/biomes/wood/water.png")
const TIANXU: Texture2D = preload("res://assets/tilesets/tileset_tianxu.png")
const ATLAS_PATH: String = "res://assets/tilesets/willowford_edges.png"
const TILESET_PATH: String = "res://data/willowford_tiles.tres"
const CELL: int = 32
const COLUMNS: int = 12
const SIDES: Array[int] = [
	TileSet.CELL_NEIGHBOR_TOP_SIDE, TileSet.CELL_NEIGHBOR_RIGHT_SIDE,
	TileSet.CELL_NEIGHBOR_BOTTOM_SIDE, TileSet.CELL_NEIGHBOR_LEFT_SIDE,
]
const CORNERS: Array[int] = [
	TileSet.CELL_NEIGHBOR_TOP_RIGHT_CORNER, TileSet.CELL_NEIGHBOR_BOTTOM_RIGHT_CORNER,
	TileSet.CELL_NEIGHBOR_BOTTOM_LEFT_CORNER, TileSet.CELL_NEIGHBOR_TOP_LEFT_CORNER,
]


func _initialize() -> void:
	_bake.call_deferred()


func _bake() -> void:
	var shore_cells: Array[Vector2i] = []
	for sides: int in 16:
		for corners: int in 16:
			var allowed: int = sides & ((sides >> 1) | (sides << 3))
			if corners & ~allowed == 0:
				shore_cells.append(Vector2i(sides, corners))
	assert(shore_cells.size() == 47, "Each terrain needs the 47 valid borders.")

	var image := Image.create_empty(COLUMNS * CELL, 20 * CELL, false, Image.FORMAT_RGBA8)
	var earth_image: Image = EARTH.get_image()
	var water_image: Image = WATER.get_image()
	var tiles := TileSet.new()
	tiles.tile_size = Vector2i(CELL, CELL)
	tiles.add_custom_data_layer()
	tiles.set_custom_data_layer_name(0, "blocked")
	tiles.set_custom_data_layer_type(0, TYPE_BOOL)
	tiles.add_custom_data_layer()
	tiles.set_custom_data_layer_name(1, "bridge")
	tiles.set_custom_data_layer_type(1, TYPE_BOOL)
	_add_terrain(tiles, "Packed earth", Color("#b68a61"))
	_add_terrain(tiles, "River", Color("#357c78"))
	var atlas := TileSetAtlasSource.new()
	atlas.resource_name = "Packed earth and river edges"
	atlas.texture_region_size = Vector2i(CELL, CELL)
	for terrain: int in 2:
		var sample: Image = earth_image if terrain == 0 else water_image
		for index: int in shore_cells.size():
			var cell := Vector2i(index % COLUMNS, floori(index / float(COLUMNS)) + terrain * 4)
			var frames: int = 1 if terrain == 0 else 4
			for frame: int in frames:
				var source_x: int = CELL if terrain == 0 else frame * CELL
				var frame_cell: Vector2i = cell + Vector2i.DOWN * 4 * frame
				_draw_edge_tile(image, sample, source_x, frame_cell * CELL, shore_cells[index], terrain == 1)

	var error: Error = image.save_png(ATLAS_PATH)
	if error != OK:
		push_error("Could not write Willowford terrain atlas (%s)" % error)
		quit(1)
		return
	var texture := ImageTexture.create_from_image(image)
	texture.take_over_path(ATLAS_PATH)
	atlas.texture = texture
	tiles.add_source(atlas, 2)
	for terrain: int in 2:
		for index: int in shore_cells.size():
			var cell := Vector2i(index % COLUMNS, floori(index / float(COLUMNS)) + terrain * 4)
			var mask: Vector2i = shore_cells[index]
			atlas.create_tile(cell)
			if terrain == 1:
				atlas.set_tile_animation_columns(cell, 1)
				atlas.set_tile_animation_separation(cell, Vector2i(0, 3))
				atlas.set_tile_animation_frames_count(cell, 4)
				atlas.set_tile_animation_speed(cell, 3.0)
			var data: TileData = atlas.get_tile_data(cell, 0)
			data.terrain_set = terrain
			data.terrain = 0
			data.set_custom_data("blocked", terrain == 1)
			for side: int in 4:
				data.set_terrain_peering_bit(SIDES[side], 0 if mask.x & (1 << side) else -1)
				data.set_terrain_peering_bit(CORNERS[side], 0 if mask.y & (1 << side) else -1)

	_add_existing_tiles(tiles, MEADOW, 0)
	_add_existing_tiles(tiles, TIANXU, 1)
	error = ResourceSaver.save(tiles, TILESET_PATH)
	if error != OK:
		push_error("Could not write Willowford TileSet (%s)" % error)
	quit(0 if error == OK else 1)


func _add_terrain(tiles: TileSet, caption: String, color: Color) -> void:
	var index: int = tiles.get_terrain_sets_count()
	tiles.add_terrain_set()
	tiles.set_terrain_set_mode(index, TileSet.TERRAIN_MODE_MATCH_CORNERS_AND_SIDES)
	tiles.add_terrain(index)
	tiles.set_terrain_name(index, 0, caption)
	tiles.set_terrain_color(index, 0, color)


func _add_existing_tiles(tiles: TileSet, texture: Texture2D, source_id: int) -> void:
	var atlas := TileSetAtlasSource.new()
	atlas.texture = texture
	atlas.texture_region_size = Vector2i(CELL, CELL)
	tiles.add_source(atlas, source_id)
	for y: int in floori(texture.get_height() / float(CELL)):
		for x: int in floori(texture.get_width() / float(CELL)):
			var cell := Vector2i(x, y)
			atlas.create_tile(cell)
			if source_id == 0 and cell in [Vector2i(2, 0), Vector2i(0, 4), Vector2i(1, 4)]:
				atlas.get_tile_data(cell, 0).set_custom_data("blocked", true)
			if source_id == 0 and cell == Vector2i.ZERO:
				var high_ground: TileData = atlas.get_tile_data(cell, atlas.create_alternative_tile(cell, 1))
				high_ground.modulate = Color(0.69, 0.78, 0.72)
				high_ground.set_custom_data("blocked", true)
				var grove: TileData = atlas.get_tile_data(cell, atlas.create_alternative_tile(cell, 2))
				grove.modulate = Color(0.76, 0.84, 0.77)
			if source_id == 1 and cell == Vector2i(5, 3):
				atlas.get_tile_data(cell, 0).set_custom_data("bridge", true)


# Keep the original material underneath stepped pixel edges. Each legal corner
# combination uses the same outer pixels where it touches another terrain tile.
func _draw_edge_tile(target: Image, sample: Image, source_x: int, base: Vector2i, mask: Vector2i, wet: bool) -> void:
	var dry_edge := Color("#7d684b")
	var wet_edge := Color("#618471")
	for y: int in CELL:
		for x: int in CELL:
			var distance: int = _edge_distance(x, y, mask)
			if distance < 0:
				continue
			var pixel: Color = sample.get_pixel(source_x + x, y)
			if not wet:
				pixel = pixel.lerp(Color("#ac946f"), 0.35)
			if distance <= 1:
				pixel = pixel.lerp(wet_edge if wet else dry_edge, 0.60)
			elif distance <= 3 and wet:
				pixel = pixel.lightened(0.12)
			target.set_pixelv(base + Vector2i(x, y), pixel)


func _edge_distance(x: int, y: int, mask: Vector2i) -> int:
	var distances: Array[int] = [y, CELL - 1 - x, CELL - 1 - y, x]
	var nearest: int = CELL
	for side: int in 4:
		var next: int = (side + 1) % 4
		var first_edge: bool = mask.x & (1 << side) == 0
		var second_edge: bool = mask.x & (1 << next) == 0
		var a: int = distances[side]
		var b: int = distances[next]
		if first_edge:
			nearest = mini(nearest, a - 1)
		if first_edge and second_edge:
			nearest = mini(nearest, a + b - 4)
		elif not first_edge and not second_edge and mask.y & (1 << side) == 0:
			nearest = mini(nearest, maxi(a, b) - 3)
	return nearest
