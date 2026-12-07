class_name MapView
extends Node2D

const SOURCE_TILE_SIZE: Vector2i = Vector2i(32, 32)
# These indices follow the row order of tileset_tianxu.png.
enum Tile {
	FIRE_MAGMA = 13, DEEP_WATER = 16, SHALLOW_WATER = 17, PLAZA = 28, WOOD_FLOOR = 29,
	BRIDGE = 30, TEMPLE_FLOOR = 31, ROCK_FACE = 33, STONE_WALL = 40, TEMPLE_WALL = 41,
	BAMBOO = 46,
}
const GROUND: Dictionary = {
	"blade": [0, 1], "spear": [2, 3], "sword": [2, 4], "fist": [6, 7],
	"palm": [8, 9], "finger": [10, 11], "fire": [12, 47], "earth": [14, 15],
	"water": [18, 19], "thunder": [20, 21], "wind": [22, 23], "wood": [24, 25, 26],
	"maw": [27, 47],
}
const CLIFFS: Dictionary = {"thunder": 32, "earth": 33, "fire": 34, "maw": 35}
const SETTLEMENT_GROUND: Dictionary = {"sword": 2, "fist": 14, "water": 2, "finger": 22}
const SETTLEMENT_GARDEN: Dictionary = {"sword": 3, "spear": 3, "water": 3, "palm": 3, "wood": 25}
const SURFACE_TONES: Dictionary = {
	2: Color(0.77, 0.83, 1.0), 3: Color(0.88, 0.91, 1.0),
	Tile.SHALLOW_WATER: Color(0.83, 0.89, 0.94), Tile.PLAZA: Color(0.94, 0.94, 0.97),
}
const DOOR_CENTER: Vector2 = OverworldArt.CELL_CONTACT
const PROP_ASSETS: Dictionary = {
	"lotus_sword_shrine": "altar", "bagua_stele": "stone_stele",
	"fountain": "healing_spring", "wayside_shrine": "building_lantern_shrine",
	"incense_censer": "scroll_pedestal",
}

var ground_layer: TileMapLayer
var _miasma_layer: TileMapLayer
var _props: Node2D
var _shadows: Node2D
var _prop_textures: Dictionary[String, AtlasTexture] = {}
var _fixture_bounds: Dictionary[Vector2i, Rect2] = {}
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
	_shadows = Node2D.new()
	_shadows.z_index = 1
	add_child(_shadows)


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
			var code: String = map.terrain_underlays.get(tile, map.rows[y][x])
			var index: int = _terrain_index(tile, code, lots)
			var layer: TileMapLayer = _miasma_layer if code == "m" else ground_layer
			var band: int = map.elevation_band(tile)
			if map.id == TianxuMaps.WORLD_ID and code in ["F", "T"]:
				band = MapDef.Elevation.HIGH
			layer.set_cell(tile, 0, _atlas_cell(index), band)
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
		var cell: Vector2i = _atlas_cell(index)
		source.create_tile(cell)
		var tone: Color = SURFACE_TONES.get(index, Color.WHITE)
		source.get_tile_data(cell, 0).modulate = tone
		for band: int in [MapDef.Elevation.LOW, MapDef.Elevation.HIGH]:
			source.create_alternative_tile(cell, band)
			source.get_tile_data(cell, band).modulate = tone * MapDef.ELEVATION_TINTS[band]
	var tileset: TileSet = TileSet.new()
	tileset.tile_size = SOURCE_TILE_SIZE
	tileset.add_source(source, 0)
	return tileset


func _atlas_cell(index: int) -> Vector2i:
	@warning_ignore("integer_division")
	return Vector2i(index % 8, index / 8)


func _terrain_index(tile: Vector2i, code: String, lots: Dictionary) -> int:
	var biome: String = _map.biome
	if _map.id == TianxuMaps.WORLD_ID:
		biome = TianxuMaps.dominion_at(_map.world_origin + tile)
	elif not _map.exit_biome.is_empty() and tile.y < _map.get_height() * 0.5:
		biome = _map.exit_biome
	if code == "~":
		if _map.id == TianxuMaps.WORLD_ID and biome == "fire":
			return Tile.FIRE_MAGMA
		return Tile.DEEP_WATER
	if _map.id.contains("@") or _map.id in ["inn", "market", "sect_hall", "tribulation_hall"]:
		var temple: bool = "Hall" in _map.display_name
		if code == "#":
			return Tile.TEMPLE_WALL if temple else Tile.STONE_WALL
		return Tile.TEMPLE_FLOOR if temple else Tile.WOOD_FLOOR
	match code:
		"s": return Tile.SHALLOW_WATER
		"=": return Tile.BRIDGE
		"T":
			if _map.id != TianxuMaps.WORLD_ID:
				return Tile.BAMBOO
		"g":
			var ground: Array = GROUND.get(biome, GROUND["sword"])
			if not _map.landmarks.is_empty():
				return SETTLEMENT_GARDEN.get(biome, ground[1])
			return ground[1] if _map.id == TianxuMaps.WORLD_ID else Tile.BAMBOO
		"O":
			if _map.id == TianxuMaps.WORLD_ID:
				return Tile.ROCK_FACE
		":", "D", "R": return Tile.PLAZA
		"#", "L":
			if not lots.has(tile):
				return Tile.STONE_WALL if not _map.landmarks.is_empty() else int(CLIFFS.get(biome, Tile.ROCK_FACE))
	var variants: Array = GROUND.get(biome, GROUND["sword"])
	return SETTLEMENT_GROUND.get(biome, variants[0]) if not _map.landmarks.is_empty() else variants[0]


func update_pickups(flags: Dictionary) -> void:
	if _picked_up != flags:
		_picked_up = flags
		_render_props()


func fixture_at(tile: Vector2i) -> Vector2i:
	if _map.get_tile_char(tile) in ["D", "R"] or _fixture_bounds.has(tile):
		return tile
	var center: Vector2 = (Vector2(tile) + Vector2.ONE * 0.5) * Config.TILE_SIZE
	for foot: Vector2i in _fixture_bounds:
		if _fixture_bounds[foot].has_point(center):
			return foot
	return tile


func _render_props() -> void:
	if _props == null:
		return
	_fixture_bounds.clear()
	for child: Node in _props.get_children():
		_props.remove_child(child)
		child.queue_free()
	for child: Node in _shadows.get_children():
		_shadows.remove_child(child)
		child.queue_free()
	if _map == null:
		return
	for building: Dictionary in _map.landmarks:
		_add_prop(building["asset"], building["tile"], float(building["width"]) * Config.TILE_SIZE,
			building["threshold"])
	for prop: Dictionary in _map.props:
		var asset: String = prop["asset"]
		_add_prop(PROP_ASSETS.get(asset, asset), prop["tile"], prop.get("width", 0.0))
	for warp_key: String in _map.warps:
		var warp: Dictionary = _map.warps[warp_key]
		var tile: Vector2i = Vector2i(warp_key.get_slice(",", 0).to_int(), warp_key.get_slice(",", 1).to_int())
		if _map.id == TianxuMaps.WORLD_ID or warp["target_map"] in ["inn", "market", "sect_hall"]:
			var legacy_buildings: Dictionary = {"inn": "inn", "market": "market_stall", "sect_hall": "building_sword"}
			var gate: String = "city_gate" if str(warp["target_map"]).ends_with("_city") else "paifang_frontal"
			_add_prop(legacy_buildings.get(warp["target_map"], gate), tile)
	for y: int in range(_map.get_height()):
		for x: int in range(_map.get_width()):
			var tile: Vector2i = Vector2i(x, y)
			var ch: String = _map.get_tile_char(tile)
			if ch == "R":
				_add_prop("rift_gate_glowing", tile)
			elif ch == "B":
				_add_prop("stone_stele", tile)
			elif ch == "T" and (_map.id == TianxuMaps.WORLD_ID or posmod(hash(tile), 11) == 0):
				_add_prop("tree_pine", tile)
			elif ch == "h" or (TianxuMaps.FIELD_ARTS.has(ch) and ch != "s"):
				var world: Vector2i = _map.world_origin + tile
				var key: String = "%s_obstacle_%d_%d" % [_map.id, world.x, world.y]
				if not _picked_up.get(key, false):
					var asset: String = "herbs" if ch == "h" else "stone_stele"
					if ch in ["f", "j", "v"]:
						asset = "bamboo_clump"
					elif ch in ["b", "c"]:
						asset = "ore_vein"
					_add_prop(asset, tile)
	for pickup: Dictionary in _map.pickups:
		var opened: bool = _picked_up.get(pickup.get("flag_id", ""), false)
		_add_prop("chest_open" if opened else "chest_closed", pickup["pos"])


func _add_prop(id: String, tile: Vector2i, width: float = 0.0, threshold: Vector2 = Vector2.INF) -> void:
	var profile: Array = OverworldArt.PROFILES.get(id, [])
	if profile.is_empty():
		return
	if not _prop_textures.has(id):
		var source: Texture2D = AssetRegistry.get_texture("sprite_" + id)
		if source == null:
			return
		var cropped: AtlasTexture = AtlasTexture.new()
		cropped.atlas = source
		cropped.region = profile[0]
		cropped.filter_clip = true
		_prop_textures[id] = cropped
	var prop: Sprite2D = Sprite2D.new()
	prop.texture = _prop_textures[id]
	var crop: Rect2i = profile[0]
	var extent: Vector2 = Vector2(crop.size)
	var contact: Vector2 = Vector2(profile[1] - crop.position) if threshold == Vector2.INF else threshold * extent
	var render_width: float = width if width > 0.0 else float(profile[2])
	prop.scale = Vector2.ONE * minf(render_width / extent.x, 1.0)
	prop.offset = extent * 0.5 - contact
	prop.position = (Vector2(tile) + DOOR_CENTER) * Config.TILE_SIZE
	_props.add_child(prop)
	if _map.interactables.has(tile):
		var painted: Rect2 = prop.get_rect()
		_fixture_bounds[tile] = Rect2(prop.position + painted.position * prop.scale, painted.size * prop.scale)
	if id == "paifang_frontal":
		var post: Vector2 = Vector2(render_width * 0.27, 0)
		_add_contact_shadow(prop.position - post, float(profile[3]))
		_add_contact_shadow(prop.position + post, float(profile[3]))
	elif int(profile[3]) > 0:
		_add_contact_shadow(prop.position, float(profile[3]) * render_width / float(profile[2]))


func _add_contact_shadow(contact: Vector2, width: float) -> void:
	var shadow: Polygon2D = Polygon2D.new()
	var half_width: float = floorf(width * 0.5)
	shadow.position = contact
	shadow.color = Color(0.08, 0.08, 0.10, 0.29)
	shadow.polygon = PackedVector2Array([
		Vector2(-half_width + 2, -4), Vector2(half_width - 2, -4),
		Vector2(half_width - 2, -3), Vector2(half_width, -3),
		Vector2(half_width, 0), Vector2(half_width - 2, 0),
		Vector2(half_width - 2, 1), Vector2(-half_width + 2, 1),
		Vector2(-half_width + 2, 0), Vector2(-half_width, 0),
		Vector2(-half_width, -3), Vector2(-half_width + 2, -3),
	])
	_shadows.add_child(shadow)
