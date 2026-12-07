class_name MapView
extends Node2D

const SOURCE_TILE_SIZE: Vector2i = Vector2i(32, 32)
# These indices follow the row order of tileset_tianxu.png.
enum Tile {
	DEEP_WATER = 16, SHALLOW_WATER = 39, PLAZA = 28, WOOD_FLOOR = 29,
	BRIDGE = 30, TEMPLE_FLOOR = 31, ROCK_FACE = 33, PATH_EAST_WEST = 36,
	PATH_NORTH_SOUTH = 37, PATH_JUNCTION = 38, STONE_WALL = 40, TEMPLE_WALL = 41,
	BAMBOO = 46,
}
const GROUND: Dictionary = {
	"blade": [0, 1], "spear": [2, 3], "sword": [4, 5], "fist": [6, 7],
	"palm": [8, 9], "finger": [10, 11], "fire": [12, 13], "earth": [14, 15],
	"water": [18, 19], "thunder": [20, 21], "wind": [22, 23], "wood": [24, 25, 26],
	"maw": [27, 47],
}
const CLIFFS: Dictionary = {"thunder": 32, "earth": 33, "fire": 34, "maw": 35}
const PROP_ASSETS: Dictionary = {
	"lotus_sword_shrine": "altar", "bagua_stele": "stone_stele",
	"fountain": "healing_spring", "wayside_shrine": "building_lantern_shrine",
	"incense_censer": "scroll_pedestal",
}

var ground_layer: TileMapLayer
var _miasma_layer: TileMapLayer
var _props: Node2D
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
	var tileset: TileSet = _build_tileset()
	for layer: TileMapLayer in [ground_layer, _miasma_layer]:
		layer.tile_set = tileset
		layer.scale = Vector2.ONE * Config.TILE_SIZE / Vector2(SOURCE_TILE_SIZE)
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
	if map == null or ground_layer.tile_set == null:
		_render_props()
		return false
	var lots: Dictionary = {}
	for building: Dictionary in map.landmarks:
		var footprint: Rect2i = building["lot"]
		for y: int in range(footprint.position.y, footprint.end.y):
			for x: int in range(footprint.position.x, footprint.end.x):
				lots[Vector2i(x, y)] = true
	for y: int in range(map.get_height()):
		for x: int in range(map.get_width()):
			var tile: Vector2i = Vector2i(x, y)
			var atlas: Vector2i = _atlas_cell(_terrain_index(tile, lots))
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


func _build_tileset() -> TileSet:
	var texture: Texture2D = AssetRegistry.get_texture("tileset_tianxu")
	if texture == null:
		return null
	var source: TileSetAtlasSource = TileSetAtlasSource.new()
	source.texture = texture
	source.texture_region_size = SOURCE_TILE_SIZE
	for index: int in range(48):
		source.create_tile(_atlas_cell(index))
	var tileset: TileSet = TileSet.new()
	tileset.tile_size = SOURCE_TILE_SIZE
	tileset.add_source(source, 0)
	return tileset


func _atlas_cell(index: int) -> Vector2i:
	@warning_ignore("integer_division")
	return Vector2i(index % 8, index / 8)


func _terrain_index(tile: Vector2i, lots: Dictionary) -> int:
	var code: String = _map.get_tile_char(tile)
	var world_tile: Vector2i = _map.world_origin + tile
	var biome: String = _map.biome
	if _map.id == TianxuMaps.WORLD_ID:
		biome = TianxuMaps.dominion_at(world_tile)
	elif not _map.exit_biome.is_empty() and tile.y < _map.get_height() * 0.5:
		biome = _map.exit_biome
	if code == "~":
		return Tile.DEEP_WATER + (posmod(world_tile.x, 2) if biome == "water" else 0)
	if _map.id.contains("@") or _map.id in ["inn", "market", "sect_hall", "tribulation_hall"]:
		var temple: bool = "Hall" in _map.display_name
		if code == "#":
			return Tile.TEMPLE_WALL if temple else Tile.STONE_WALL
		return Tile.TEMPLE_FLOOR if temple else Tile.WOOD_FLOOR
	match code:
		"s": return Tile.SHALLOW_WATER
		"=": return Tile.BRIDGE
		"g", "T": return Tile.BAMBOO
		":", "D", "R":
			if _map.id.ends_with("_city") or code == "R":
				return Tile.PLAZA
			var across: bool = _map.get_tile_char(tile + Vector2i.LEFT) in [":", "D"]
			across = across or _map.get_tile_char(tile + Vector2i.RIGHT) in [":", "D"]
			var along: bool = _map.get_tile_char(tile + Vector2i.UP) in [":", "D"]
			along = along or _map.get_tile_char(tile + Vector2i.DOWN) in [":", "D"]
			return Tile.PATH_JUNCTION if across and along else (Tile.PATH_EAST_WEST if across else Tile.PATH_NORTH_SOUTH)
		"#", "L":
			if not lots.has(tile):
				return int(CLIFFS.get(biome, Tile.ROCK_FACE))
	var variants: Array = GROUND.get(biome, GROUND["sword"])
	var secondary: int = posmod(hash(world_tile), 12)
	return variants[secondary % variants.size()] if secondary < variants.size() else variants[0]


func update_pickups(flags: Dictionary) -> void:
	if _picked_up != flags:
		_picked_up = flags
		_render_props()


func _render_props() -> void:
	if _props == null:
		return
	for child: Node in _props.get_children():
		_props.remove_child(child)
		child.queue_free()
	if _map == null:
		return
	for building: Dictionary in _map.landmarks:
		_add_prop(building["asset"], building["tile"], float(building["width"]) * Config.TILE_SIZE)
	for prop: Dictionary in _map.props:
		var asset: String = prop["asset"]
		_add_prop(PROP_ASSETS.get(asset, asset), prop["tile"], 32.0)
	for warp_key: String in _map.warps:
		var warp: Dictionary = _map.warps[warp_key]
		var tile: Vector2i = Vector2i(warp_key.get_slice(",", 0).to_int(), warp_key.get_slice(",", 1).to_int())
		if warp["target_spawn"] != "interior_exit" and not warp["target_map"].contains("@"):
			var legacy_buildings: Dictionary = {"inn": "inn", "market": "market_stall", "sect_hall": "building_sword"}
			var gate: String = "city_gate" if _map.id.ends_with("_city") else "paifang_gate"
			_add_prop(legacy_buildings.get(warp["target_map"], gate), tile, 40.0)
	for y: int in range(_map.get_height()):
		for x: int in range(_map.get_width()):
			var tile: Vector2i = Vector2i(x, y)
			var ch: String = _map.get_tile_char(tile)
			if ch == "R":
				_add_prop("rift_gate_glowing", tile, 34.0)
			elif ch == "B":
				_add_prop("stone_stele", tile, 24.0)
			elif ch == "T" and posmod(hash(_map.world_origin + tile), 11) == 0:
				_add_prop("tree_pine", tile, 32.0)
			elif ch == "h" or (TianxuMaps.FIELD_ARTS.has(ch) and ch != "s"):
				var world: Vector2i = _map.world_origin + tile
				var key: String = "%s_obstacle_%d_%d" % [_map.id, world.x, world.y]
				if not _picked_up.get(key, false):
					var asset: String = "chest_closed" if ch == "h" else "stone_stele"
					if ch in ["f", "j", "v"]:
						asset = "bamboo_clump"
					elif ch in ["b", "c"]:
						asset = "ore_vein"
					_add_prop(asset, tile, 14.0)
	for pickup: Dictionary in _map.pickups:
		if not _picked_up.get(pickup.get("flag_id", ""), false):
			_add_prop("chest_closed", pickup["pos"], 18.0)


func _add_prop(id: String, tile: Vector2i, width: float) -> void:
	var texture: Texture2D = AssetRegistry.get_texture("sprite_" + id)
	if texture == null:
		return
	var prop: Sprite2D = Sprite2D.new()
	prop.texture = texture
	var extent: Vector2 = texture.get_size()
	prop.scale = Vector2.ONE * minf(width / extent.x, 1.0)
	prop.offset.y = -extent.y * 0.5
	prop.position = (Vector2(tile) + Vector2(0.5, 0.84)) * Config.TILE_SIZE
	_props.add_child(prop)
