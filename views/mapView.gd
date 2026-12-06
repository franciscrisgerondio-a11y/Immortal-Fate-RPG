class_name MapView
extends Node2D

const TILESET_ID: String = "tileset_sword_jian"
const NEIGHBORS: Array[Vector2i] = [
	Vector2i.RIGHT, Vector2i(1, 1), Vector2i.DOWN, Vector2i(-1, 1),
	Vector2i.LEFT, Vector2i(-1, -1), Vector2i.UP, Vector2i(1, -1),
]
const PEERING_BITS: Array[int] = [
	TileSet.CELL_NEIGHBOR_RIGHT_SIDE, TileSet.CELL_NEIGHBOR_BOTTOM_RIGHT_CORNER,
	TileSet.CELL_NEIGHBOR_BOTTOM_SIDE, TileSet.CELL_NEIGHBOR_BOTTOM_LEFT_CORNER,
	TileSet.CELL_NEIGHBOR_LEFT_SIDE, TileSet.CELL_NEIGHBOR_TOP_LEFT_CORNER,
	TileSet.CELL_NEIGHBOR_TOP_SIDE, TileSet.CELL_NEIGHBOR_TOP_RIGHT_CORNER,
]

var ground_layer: TileMapLayer
var _miasma_layer: TileMapLayer
var _props: Node2D
var _terrain_tiles: Dictionary = {}
var _map: MapDef
var _picked_up: Dictionary = {}


func _ready() -> void:
	z_index = -2
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ground_layer = TileMapLayer.new()
	ground_layer.collision_enabled = false
	add_child(ground_layer)
	_miasma_layer = TileMapLayer.new()
	_miasma_layer.collision_enabled = false
	_miasma_layer.modulate = Color("#bd737c")
	add_child(_miasma_layer)
	_props = Node2D.new()
	_props.name = "MapProps"
	_props.y_sort_enabled = true
	_props.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	get_parent().add_child.call_deferred(_props)


func render_map(map: MapDef) -> bool:
	_map = map
	ground_layer.clear()
	_miasma_layer.clear()
	queue_redraw()
	var tileset: TileSet = AssetRegistry.get_tile_set(TILESET_ID)
	ground_layer.tile_set = tileset
	_miasma_layer.tile_set = tileset
	if map == null or tileset == null:
		_render_props()
		return false
	# Keep terrain cells aligned with actors, doors, and props on the gameplay grid.
	var terrain_scale: Vector2 = Vector2.ONE * Config.TILE_SIZE / Vector2(tileset.tile_size)
	ground_layer.scale = terrain_scale
	_miasma_layer.scale = terrain_scale
	ground_layer.modulate = Color("#a2a5bb") if map.biome == "maw" else Color.WHITE
	if _terrain_tiles.is_empty():
		_index_terrain(tileset.get_source(0) as TileSetAtlasSource)
	var lots: Dictionary = {}
	for building: Dictionary in map.landmarks:
		var footprint: Rect2i = building["lot"]
		for y: int in range(footprint.position.y, footprint.end.y):
			for x: int in range(footprint.position.x, footprint.end.x):
				lots[Vector2i(x, y)] = true
	for y: int in range(map.get_height()):
		for x: int in range(map.get_width()):
			var tile: Vector2i = Vector2i(x, y)
			var terrain: int = _terrain_at(map, tile, lots)
			var atlas: Vector2i
			if terrain == 0:
				var variation: int = posmod(hash(map.world_origin + tile), 13)
				atlas = Vector2i(variation if variation < 4 else 0, 0)
				if map.id.contains("@"):
					atlas = Vector2i(4, 0)
			else:
				var mask: int = _terrain_mask(map, tile, lots, terrain)
				atlas = _terrain_tiles[terrain][mask]
				if terrain == 1 and mask == 255:
					atlas = Vector2i(0 if map.get_tile_char(tile) == "s" else 4, 1)
			if map.get_tile_char(tile) == "m":
				_miasma_layer.set_cell(tile, 0, atlas)
			else:
				ground_layer.set_cell(tile, 0, atlas)
	_render_props()
	return true


func _draw() -> void:
	if _map != null and _map.id.contains("@"):
		var margin: Vector2 = Vector2.ONE * 512.0
		var extent: Vector2 = Vector2(_map.get_width(), _map.get_height()) * Config.TILE_SIZE
		draw_rect(Rect2(-margin, extent + margin * 2.0), Color("#20292e"))


func _index_terrain(atlas: TileSetAtlasSource) -> void:
	for terrain: int in range(1, 4):
		_terrain_tiles[terrain] = {}
	for index: int in range(atlas.get_tiles_count()):
		var coordinates: Vector2i = atlas.get_tile_id(index)
		var data: TileData = atlas.get_tile_data(coordinates, 0)
		if data.terrain <= 0:
			continue
		var mask: int = 0
		for bit: int in range(8):
			if data.get_terrain_peering_bit(PEERING_BITS[bit]) == data.terrain:
				mask |= 1 << bit
		_terrain_tiles[data.terrain][mask] = coordinates


func _terrain_at(map: MapDef, tile: Vector2i, lots: Dictionary) -> int:
	match map.get_tile_char(tile):
		"~", "s", "=": return 1
		":", "D", "R": return 2
		"#", "T": return 0 if lots.has(tile) else 3
		_: return 0


func _terrain_mask(map: MapDef, tile: Vector2i, lots: Dictionary, terrain: int) -> int:
	var mask: int = 0
	for side: int in [0, 2, 4, 6]:
		if _terrain_at(map, tile + NEIGHBORS[side], lots) == terrain:
			mask |= 1 << side
	for corner: int in [1, 3, 5, 7]:
		var adjacent: int = (1 << (corner - 1)) | (1 << ((corner + 1) % 8))
		if (mask & adjacent) == adjacent and _terrain_at(map, tile + NEIGHBORS[corner], lots) == terrain:
			mask |= 1 << corner
	return mask


func update_pickups(flags: Dictionary) -> void:
	if _picked_up != flags:
		_picked_up = flags
		_render_props()


func _render_props() -> void:
	for child: Node in _props.get_children():
		_props.remove_child(child)
		child.queue_free()
	if _map == null:
		return
	for building: Dictionary in _map.landmarks:
		_add_prop(building["asset"], building["tile"], float(building["width"]) * Config.TILE_SIZE)
	for prop: Dictionary in _map.props:
		_add_prop(prop["asset"], prop["tile"], 48.0)
	for warp_key: String in _map.warps:
		var warp: Dictionary = _map.warps[warp_key]
		if not warp["target_map"].contains("@") and warp["target_spawn"] != "interior_exit":
			var tile: Vector2i = Vector2i(warp_key.get_slice(",", 0).to_int(), warp_key.get_slice(",", 1).to_int())
			_add_prop("stone_paifang", tile, 40.0)
	for y: int in range(_map.get_height()):
		for x: int in range(_map.get_width()):
			var tile: Vector2i = Vector2i(x, y)
			var ch: String = _map.get_tile_char(tile)
			if ch == "R":
				_add_prop("rift_gate", tile, 34.0)
			elif ch == "B":
				_add_prop("bagua_stele", tile, 24.0)
			elif ch == "h" or (TianxuMaps.FIELD_ARTS.has(ch) and ch != "s"):
				var world: Vector2i = _map.world_origin + tile
				var key: String = "%s_obstacle_%d_%d" % [_map.id, world.x, world.y]
				if not _picked_up.get(key, false):
					_add_prop("wayside_shrine" if ch == "h" else "bagua_stele", tile, 12.0)
	for pickup: Dictionary in _map.pickups:
		if not _picked_up.get(pickup.get("flag_id", ""), false):
			_add_prop("wayside_shrine", pickup["pos"], 18.0)


func _add_prop(id: String, tile: Vector2i, width: float) -> void:
	var frames: SpriteFrames = AssetRegistry.prop_frames(id)
	if frames == null:
		return
	var prop: AnimatedSprite2D = AnimatedSprite2D.new()
	prop.sprite_frames = frames
	var extent: Vector2 = frames.get_frame_texture(&"default", 0).get_size()
	prop.scale = Vector2.ONE * minf(width / extent.x, 1.0)
	prop.offset.y = -extent.y * 0.5
	prop.position = (Vector2(tile) + Vector2(0.5, 0.84)) * Config.TILE_SIZE
	_props.add_child(prop)
	prop.play()
