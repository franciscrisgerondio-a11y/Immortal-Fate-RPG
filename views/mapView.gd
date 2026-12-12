class_name MapView
extends Node2D

const SOURCE_TILE_SIZE: Vector2i = Vector2i(32, 32)
const SHARED_TILESET: String = "res://data/tianxu_tiles.tres"
const EDGE_SOURCE: int = 100
const GROUND_DEPTH: int = -2
const WORLD_DEPTH: int = 0
const OVERHEAD_DEPTH: int = 1
const GATE_ROOF_HEIGHT: int = 21
# These indices follow the row order of tileset_tianxu.png.
enum Tile {
	FIRE_MAGMA = 13, DEEP_WATER = 16, SHALLOW_WATER = 17, PLAZA = 28, WOOD_FLOOR = 29,
	BRIDGE = 30, TEMPLE_FLOOR = 31, ROCK_FACE = 33, STONE_WALL = 40, TEMPLE_WALL = 41,
	YARD_SAND = 15, FARM_SOIL = 44, BAMBOO = 46,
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
const MAW_KITS: Array[String] = ["maw_ashgrass", "maw_hollowroot", "maw_glasshide", "maw_cinder",
	"maw_drowned", "maw_fangspine", "maw_whisper", "maw_voidtooth", "maw_throne"]
const PROP_ASSETS: Dictionary = {
	"lotus_sword_shrine": "altar", "bagua_stele": "stone_stele",
	"fountain": "healing_spring", "wayside_shrine": "building_lantern_shrine",
	"incense_censer": "scroll_pedestal", "crate_open": "chest_open",
}
const FIELD_PROPS: Dictionary = {
	"f": "world_vines_intact", "x": "world_vault_fence", "b": "world_rock_cracked",
	"k": "stone_stele", "j": "world_brush_intact", "i": "world_ice_bridge",
	"p": "world_lightning_stone", "u": "world_updraft", "c": "world_mountain_stone",
	"v": "world_sprout_bridge_unbuilt", "w": "stone_stele", "h": "herbs",
}
const CANOPY: Dictionary = {
	"blade": "dead_tree", "fire": "dead_tree", "finger": "tree_blossom",
	"palm": "tree_blossom", "spear": "bamboo_clump", "water": "tree_blossom", "wood": "tree_blossom",
}

var ground_layer: TileMapLayer
var _surface_layer: TileMapLayer
var _miasma_layer: TileMapLayer
var _props: Node2D
var _shadows: Node2D
var _terrain_edges: Node2D
var _exterior_ground: Node2D
var _exterior_fixtures: Node2D
var _pixel_structures: Node2D
var _pixel_regions: Array[Rect2i] = []
var _illustrated_villages: Array[Rect2i] = []
var _exterior_roofs: Node2D
var _solid_edges: Node2D
var _overhead: Node2D
var _town_walls: Array[Vector2i] = []
var _water_cells: Array[Vector2i] = []
var _bridge_cells: Array[Vector2i] = []
var _rock_steps: PackedByteArray
var _prop_textures: Dictionary[String, AtlasTexture] = {}
var _fixture_bounds: Dictionary[Vector2i, Rect2] = {}
var _map: MapDef
var _picked_up: Dictionary = {}
var _terrain_sources: Dictionary[String, int] = {}
var _liquid_sources: Dictionary[String, int] = {}
var _interior_sources: Dictionary[String, Vector2i] = {}
var _view_offset: Vector2i
var _edge_cells: Dictionary


func _ready() -> void:
	z_index = GROUND_DEPTH
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ground_layer = TileMapLayer.new()
	ground_layer.collision_enabled = false
	add_child(ground_layer)
	_surface_layer = TileMapLayer.new()
	_surface_layer.name = "PathsAndWater"
	_surface_layer.collision_enabled = false
	add_child(_surface_layer)
	_miasma_layer = TileMapLayer.new()
	_miasma_layer.collision_enabled = false
	_miasma_layer.modulate = Color("#bd737c")
	add_child(_miasma_layer)
	var tileset: TileSet = load(SHARED_TILESET) if ResourceLoader.exists(SHARED_TILESET) else build_tileset()
	if tileset != null:
		_terrain_sources.assign(tileset.get_meta("terrain_sources", {}))
		_liquid_sources.assign(tileset.get_meta("liquid_sources", {}))
		_interior_sources.assign(tileset.get_meta("interior_sources", {}))
		_edge_cells = tileset.get_meta("edge_cells", {})
	for layer: TileMapLayer in [ground_layer, _surface_layer, _miasma_layer]:
		layer.tile_set = tileset
		layer.scale = Vector2.ONE * Config.TILE_SIZE / Vector2(SOURCE_TILE_SIZE)
	_props = Node2D.new()
	_props.name = "WorldObjects"
	_props.z_index = WORLD_DEPTH
	_props.y_sort_enabled = true
	_props.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_pixel_structures = Node2D.new()
	_pixel_structures.name = "PixelStructures"
	_pixel_structures.y_sort_enabled = true
	_props.add_child(_pixel_structures)
	get_parent().add_child.call_deferred(_props)
	_shadows = Node2D.new()
	_shadows.z_index = 1
	add_child(_shadows)
	_terrain_edges = Node2D.new()
	_terrain_edges.draw.connect(_draw_terrain_edges)
	add_child(_terrain_edges)
	_solid_edges = Node2D.new()
	_solid_edges.name = "WallsAndRails"
	_solid_edges.z_as_relative = false
	_solid_edges.z_index = WORLD_DEPTH
	_solid_edges.draw.connect(_draw_solid_edges)
	add_child(_solid_edges)
	_overhead = Node2D.new()
	_overhead.name = "Overhead"
	_overhead.z_as_relative = false
	_overhead.z_index = OVERHEAD_DEPTH
	add_child(_overhead)
	_exterior_ground = _make_art_layer("PaintedCityGround", GROUND_DEPTH)
	_exterior_fixtures = _make_art_layer("PaintedCityFixtures", WORLD_DEPTH)
	_exterior_roofs = _make_art_layer("PaintedCityRoofs", OVERHEAD_DEPTH)


func _make_art_layer(layer_name: String, depth: int) -> Node2D:
	var layer := Node2D.new()
	layer.name = layer_name
	layer.z_as_relative = false
	layer.z_index = depth
	add_child(layer)
	return layer


func render_map(map: MapDef, offset: Vector2i = Vector2i.ZERO) -> bool:
	_view_offset = offset
	position = Vector2(offset * Config.TILE_SIZE)
	_props.position = position
	if map != null and map.connected_exterior and _map == map:
		return ground_layer.tile_set != null
	_map = map
	_pixel_regions.clear()
	_illustrated_villages.clear()
	if map != null:
		for art: Dictionary in map.exterior_art:
			if art.has("streets"):
				_pixel_regions.append(art["bounds"])
			elif art.get("illustrated_village", false):
				var bounds: Rect2i = art["bounds"]
				var village := bounds.grow(-3)
				_illustrated_villages.append(village)
				_pixel_regions.append(village)
	ground_layer.clear()
	_surface_layer.clear()
	_miasma_layer.clear()
	_town_walls.clear()
	_water_cells.clear()
	_bridge_cells.clear()
	_rock_steps.clear()
	_terrain_edges.queue_redraw()
	_solid_edges.queue_redraw()
	queue_redraw()
	if map == null or ground_layer.tile_set == null:
		_render_props()
		_render_exterior_art()
		return false
	var town: bool = map.fixed_geography and not map.locations.is_empty()
	if map.id == TianxuMaps.WORLD_ID or not map.exit_biome.is_empty():
		_rock_steps = RockRelief.heights(map)
	for y: int in range(map.get_height()):
		for x: int in range(map.get_width()):
			var tile: Vector2i = Vector2i(x, y)
			if _uses_pixel_art(tile):
				continue
			var code: String = map.terrain_underlays.get(tile, map.rows[y][x])
			if (town and code == "#") or code == "town_wall":
				_town_walls.append(tile)
			if code == "~" and map.fixed_geography:
				_water_cells.append(tile)
			elif code == "=" and map.fixed_geography:
				_bridge_cells.append(tile)
			var layer: TileMapLayer = _miasma_layer if code == "m" else ground_layer
			if map.connected_exterior and code in [":", "approach_road", "town_paving", "=", "s", "~"]:
				layer = _surface_layer
				var base: Vector3i = _painted_cell(tile, ".")
				ground_layer.set_cell(tile, base.x, Vector2i(base.y, base.z))
			var band: int = map.elevation_band(tile)
			if code == "approach_road":
				band = MapDef.Elevation.LOW
			elif code == "=" and map.fixed_geography:
				band = MapDef.Elevation.HIGH
			elif code == "yard_sand" or (map.id == TianxuMaps.WORLD_ID and code in ["F", "T"]):
				band = MapDef.Elevation.HIGH
			var choice: Vector3i = _painted_cell(tile, code)
			if map.connected_exterior and not _edge_cells.is_empty():
				var edge: Vector2i = _exterior_edge(tile, code)
				if edge.x >= 0:
					choice = Vector3i(EDGE_SOURCE, edge.x, edge.y)
					band = 0
			if code == "#" and not _rock_steps.is_empty():
				var height: int = _rock_height(tile)
				band = [MapDef.Elevation.MID, MapDef.Elevation.HIGH, MapDef.Elevation.MID, MapDef.Elevation.LOW][height]
			if code == "s" and band == MapDef.Elevation.MID:
				band = MapDef.Elevation.LOW
			layer.set_cell(tile, choice.x, Vector2i(choice.y, choice.z), band)
	_render_props()
	_render_exterior_art()
	return true



func _uses_pixel_art(tile: Vector2i) -> bool:
	for region: Rect2i in _pixel_regions:
		if region.has_point(tile):
			return true
	return false


func _uses_village_illustration(tile: Vector2i) -> bool:
	for village: Rect2i in _illustrated_villages:
		if village.has_point(tile):
			return true
	return false


func _render_exterior_art() -> void:
	var parents: Array[Node2D] = [_exterior_ground, _exterior_fixtures, _exterior_roofs, _pixel_structures]
	for parent: Node2D in parents:
		for child: Node in parent.get_children():
			parent.remove_child(child)
			child.queue_free()
	if _map == null:
		return
	for layer: Dictionary in _map.exterior_art:
		if layer.has("streets"):
			GalehavenPixels.mount(layer, _exterior_ground, _pixel_structures, _exterior_roofs)
			continue
		var paths: Array = layer["layers"] if layer.has("layers") else [layer["path"]]
		var rect: Rect2i = layer["bounds"]
		for i: int in paths.size():
			var art := Sprite2D.new()
			art.texture = load(paths[i])
			if layer.get("linear_filter", false) or paths[i].ends_with("_detail.webp"):
				art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			art.centered = false
			art.position = Vector2(rect.position * Config.TILE_SIZE)
			art.scale = Vector2(rect.size * Config.TILE_SIZE) / art.texture.get_size()
			parents[i].add_child(art)


func _draw() -> void:
	if _map != null and (_map.id.contains("@") or not _map.interior_theme.is_empty() or not _map.exit_biome.is_empty()):
		var margin: Vector2 = Vector2.ONE * 512.0
		var extent: Vector2 = Vector2(_map.get_width(), _map.get_height()) * Config.TILE_SIZE
		draw_rect(Rect2(-margin, extent + margin * 2.0), Color("#20292e"))


func _draw_terrain_edges() -> void:
	var edge: float = Config.TILE_SIZE
	_draw_water_banks(edge)
	if _rock_steps.is_empty():
		return
	var rock_textures: Dictionary = {}
	for biome: String in TianxuWorld.GRID:
		if _terrain_sources.has(biome):
			var source: TileSetAtlasSource = ground_layer.tile_set.get_source(_terrain_sources[biome])
			rock_textures[biome] = source.texture
	for y: int in _map.get_height():
		for x: int in _map.get_width():
			var tile := Vector2i(x, y)
			if _uses_pixel_art(tile):
				continue
			var height: int = _rock_height(tile)
			if height == 0:
				continue
			_draw_rock_face(tile, height, edge, rock_textures)


func _draw_solid_edges() -> void:
	const COPING: Color = Color("#c0b095")
	const OUTLINE: Color = Color("#413830")
	var edge: float = Config.TILE_SIZE
	for tile: Vector2i in _town_walls:
		var base: Vector2 = Vector2(tile) * edge
		if _map.get_tile_char(tile + Vector2i.UP) != "#":
			_solid_edges.draw_rect(Rect2(base, Vector2(edge, 1.0)), OUTLINE)
			_solid_edges.draw_rect(Rect2(base + Vector2.DOWN, Vector2(edge, 2.0)), COPING)
		if _map.get_tile_char(tile + Vector2i.DOWN) != "#":
			_solid_edges.draw_rect(Rect2(base + Vector2(0, edge - 3.0), Vector2(edge, 2.0)), COPING)
			_solid_edges.draw_rect(Rect2(base + Vector2(0, edge - 1.0), Vector2(edge, 1.0)), OUTLINE)
		if _map.get_tile_char(tile + Vector2i.LEFT) != "#":
			_solid_edges.draw_rect(Rect2(base, Vector2(1.0, edge)), OUTLINE)
		if _map.get_tile_char(tile + Vector2i.RIGHT) != "#":
			_solid_edges.draw_rect(Rect2(base + Vector2(edge - 1.0, 0), Vector2(1.0, edge)), OUTLINE)
	_draw_bridge_rails(edge)

func _draw_water_banks(edge: float) -> void:
	const WET_EDGE := Color(0.52, 0.78, 0.75, 0.42)
	for tile: Vector2i in _water_cells:
		var base: Vector2 = Vector2(tile) * edge
		for direction: Vector2i in TianxuMaps.CARDINAL:
			var ground: String = _map.get_terrain_char(tile + direction)
			if ground in ["~", "s", "=", "l"]:
				continue
			_terrain_edges.draw_rect(_edge_strip(base, direction, edge, 2.0), WET_EDGE)


func _draw_bridge_rails(edge: float) -> void:
	const RAIL_SHADE := Color("#4a2c20")
	const RAIL_TOP := Color("#be9062")
	for tile: Vector2i in _bridge_cells:
		var base: Vector2 = Vector2(tile) * edge
		for direction: Vector2i in TianxuMaps.CARDINAL:
			if _map.get_terrain_char(tile + direction) not in ["~", "s", "l", "W"]:
				continue
			_solid_edges.draw_rect(_edge_strip(base, direction, edge, 3.0), RAIL_SHADE)
			var coping: Rect2 = _edge_strip(base, direction, edge, 1.0)
			coping.position -= Vector2(direction)
			_solid_edges.draw_rect(coping, RAIL_TOP)


func _edge_strip(base: Vector2, direction: Vector2i, edge: float, depth: float) -> Rect2:
	var start := base + Vector2(maxi(0, direction.x), maxi(0, direction.y)) * (edge - depth)
	return Rect2(start, Vector2(depth, edge) if direction.x != 0 else Vector2(edge, depth))


func _draw_rock_face(tile: Vector2i, height: int, edge: float, rock_textures: Dictionary) -> void:
	var kit: String = _biome_at(tile)
	var rock: Color = Color(TianxuMaps.BIOMES[kit][1])
	var base: Vector2 = Vector2(tile) * edge
	if _rock_height(tile + Vector2i.DOWN) < height:
		const CLIFF_FACE := Rect2(32, 128, 32, 32)
		var face := Rect2(base + Vector2.DOWN * 5.0, Vector2(edge, edge - 5.0))
		var texture: Texture2D = rock_textures.get(kit)
		if texture != null:
			_terrain_edges.draw_texture_rect_region(texture, face, CLIFF_FACE)
		else:
			_terrain_edges.draw_rect(face, rock.darkened(0.30))
		_terrain_edges.draw_rect(Rect2(base + Vector2.DOWN * 4.0, Vector2(edge, 1.0)), rock.lightened(0.32))
		_terrain_edges.draw_rect(Rect2(base + Vector2(0, edge - 1.0), Vector2(edge, 1.0)), rock.darkened(0.48))
	if _rock_height(tile + Vector2i.LEFT) < height:
		_terrain_edges.draw_rect(Rect2(base, Vector2(1.0, edge)), rock.darkened(0.32))
	if _rock_height(tile + Vector2i.RIGHT) < height:
		_terrain_edges.draw_rect(Rect2(base + Vector2(edge - 2.0, 0), Vector2(2.0, edge)), rock.darkened(0.41))


func _rock_height(tile: Vector2i) -> int:
	return RockRelief.height_at(_rock_steps, _map.get_width(), tile)


func build_tileset() -> TileSet:
	var texture: Texture2D = AssetRegistry.get_texture("tileset_tianxu")
	if texture == null:
		return null
	var source: TileSetAtlasSource = TileSetAtlasSource.new()
	source.texture = texture
	source.texture_region_size = SOURCE_TILE_SIZE
	for index: int in range(48):
		var cell: Vector2i = _atlas_cell(index)
		_add_cell(source, cell, SURFACE_TONES.get(index, Color.WHITE))
	var tileset: TileSet = TileSet.new()
	tileset.tile_size = SOURCE_TILE_SIZE
	tileset.add_source(source, 0)
	for kit: String in TianxuWorld.GRID + MAW_KITS:
		var land: TileSetAtlasSource = _add_atlas(tileset, "world_" + kit + "_terrain")
		if land != null:
			_terrain_sources[kit] = tileset.get_source_id(tileset.get_source_count() - 1)
			for y: int in range(5):
				for x: int in range(5):
					_add_cell(land, Vector2i(x, y))
		var liquid: TileSetAtlasSource = _add_atlas(tileset, "world_" + kit + "_water")
		if liquid != null:
			_liquid_sources[kit] = tileset.get_source_id(tileset.get_source_count() - 1)
			_add_cell(liquid, Vector2i.ZERO)
			liquid.set_tile_animation_columns(Vector2i.ZERO, 4)
			liquid.set_tile_animation_frames_count(Vector2i.ZERO, 4)
			for frame: int in range(4):
				liquid.set_tile_animation_frame_duration(Vector2i.ZERO, frame, 0.5)
	for theme: String in ["home", "school", "clinic", "alchemy", "library", "market"]:
		var sources := Vector2i(-1, -1)
		for kind: int in range(2):
			var material: String = "floor" if kind == 0 else "wall"
			var room: TileSetAtlasSource = _add_atlas(tileset, "world_%s_%s" % [theme, material])
			if room != null:
				sources[kind] = tileset.get_source_id(tileset.get_source_count() - 1)
				_add_cell(room, Vector2i.ZERO)
		_interior_sources[theme] = sources
	if ResourceLoader.exists("res://data/willowford_tiles.tres"):
		var reference: TileSet = load("res://data/willowford_tiles.tres")
		for slot: int in reference.get_terrain_sets_count():
			tileset.add_terrain_set()
			tileset.set_terrain_set_mode(slot, reference.get_terrain_set_mode(slot))
			tileset.add_terrain(slot)
			tileset.set_terrain_name(slot, 0, reference.get_terrain_name(slot, 0))
			tileset.set_terrain_color(slot, 0, reference.get_terrain_color(slot, 0))
		var edge_source: TileSetAtlasSource = reference.get_source(2).duplicate()
		tileset.add_source(edge_source, EDGE_SOURCE)
		var cells: Dictionary = {}
		for index: int in edge_source.get_tiles_count():
			var cell: Vector2i = edge_source.get_tile_id(index)
			var data: TileData = edge_source.get_tile_data(cell, 0)
			var sides: int = 0
			var corners: int = 0
			for side: int in 4:
				if data.get_terrain_peering_bit(_side_bit(side)) == 0:
					sides |= 1 << side
				if data.get_terrain_peering_bit(_corner_bit(side)) == 0:
					corners |= 1 << side
			cells[Vector3i(sides, corners, data.terrain_set)] = cell
		tileset.set_meta("edge_cells", cells)
	tileset.set_meta("terrain_sources", _terrain_sources)
	tileset.set_meta("liquid_sources", _liquid_sources)
	tileset.set_meta("interior_sources", _interior_sources)
	return tileset


static func _side_bit(index: int) -> int:
	return [TileSet.CELL_NEIGHBOR_TOP_SIDE, TileSet.CELL_NEIGHBOR_RIGHT_SIDE,
		TileSet.CELL_NEIGHBOR_BOTTOM_SIDE, TileSet.CELL_NEIGHBOR_LEFT_SIDE][index]


static func _corner_bit(index: int) -> int:
	return [TileSet.CELL_NEIGHBOR_TOP_RIGHT_CORNER, TileSet.CELL_NEIGHBOR_BOTTOM_RIGHT_CORNER,
		TileSet.CELL_NEIGHBOR_BOTTOM_LEFT_CORNER, TileSet.CELL_NEIGHBOR_TOP_LEFT_CORNER][index]


func _exterior_edge(tile: Vector2i, code: String) -> Vector2i:
	var terrain: int = 1 if code == "~" else (0 if code == ":" or code == "approach_road" else -1)
	if terrain < 0:
		return Vector2i(-1, -1)
	var matching: Array = ["~"] if terrain == 1 else [":", "approach_road", "town_paving", "=", "D", "R"]
	var sides: int = 0
	var corners: int = 0
	for index: int in 4:
		var cardinal: Vector2i = TianxuMaps.CARDINAL[index]
		if _map.get_terrain_char(tile + cardinal) in matching:
			sides |= 1 << index
	for index: int in 4:
		var next: int = (index + 1) % 4
		var offset: Vector2i = TianxuMaps.CARDINAL[index] + TianxuMaps.CARDINAL[next]
		if (sides & (1 << index)) != 0 and (sides & (1 << next)) != 0 and _map.get_terrain_char(tile + offset) in matching:
			corners |= 1 << index
	return _edge_cells.get(Vector3i(sides, corners, terrain), Vector2i(-1, -1))


func _add_atlas(tileset: TileSet, asset: String) -> TileSetAtlasSource:
	var texture: Texture2D = AssetRegistry.get_texture(asset)
	if texture == null:
		return null
	var source := TileSetAtlasSource.new()
	source.texture = texture
	source.texture_region_size = SOURCE_TILE_SIZE
	tileset.add_source(source)
	return source


func _add_cell(source: TileSetAtlasSource, cell: Vector2i, tone: Color = Color.WHITE) -> void:
	source.create_tile(cell)
	source.get_tile_data(cell, 0).modulate = tone
	for band: int in [MapDef.Elevation.LOW, MapDef.Elevation.HIGH]:
		source.create_alternative_tile(cell, band)
		source.get_tile_data(cell, band).modulate = tone * MapDef.ELEVATION_TINTS[band]


func _painted_cell(tile: Vector2i, code: String) -> Vector3i:
	if not _map.interior_theme.is_empty() or _map.id.contains("@") or _map.id in ["inn", "market", "sect_hall", "tribulation_hall"]:
		var theme_name: String = _map.interior_theme if not _map.interior_theme.is_empty() else OverworldArt.room_theme(_map.display_name)
		var materials: Vector2i = _interior_sources.get(theme_name, Vector2i(-1, -1))
		var source: int = materials.y if code == "#" else materials.x
		if source >= 0 and code != "g" and code != "~":
			return Vector3i(source, 0, 0)
	else:
		var kit: String = _biome_at(tile)
		if kit == "maw" and _map.id.begins_with("maw_"):
			kit = MAW_KITS[clampi(_map.id.get_slice("_", 1).to_int(), 0, MAW_KITS.size() - 1)]
		var liquid: String = "water" if _map.fixed_geography and code in ["~", "s"] else kit
		if _terrain_sources.has(kit):
			var index: int = -1
			match code:
				".", "m": index = 0
				":":
					if _map.id == TianxuMaps.WORLD_ID:
						index = 3 if kit == "water" else 1
				"g", "F", "T": index = 4
				"#", "L":
					if code == "#" and not _rock_steps.is_empty():
						index = 2
					elif _map.landmarks.is_empty():
						index = 21
				"s": index = _shore_index(tile)
			if index >= 0:
				return Vector3i(_terrain_sources.get(liquid, _terrain_sources[kit]), index % 5, floori(index / 5.0))
			if code in ["~", "s", "l"]:
				if _liquid_sources.has(liquid):
					return Vector3i(_liquid_sources[liquid], 0, 0)
	var fallback: Vector2i = _atlas_cell(_terrain_index(tile, code))
	return Vector3i(0, fallback.x, fallback.y)


func _shore_index(tile: Vector2i) -> int:
	var edges: int = 0
	for i: int in range(TianxuMaps.CARDINAL.size()):
		if _map.get_terrain_char(tile + TianxuMaps.CARDINAL[i]) not in ["~", "s"]:
			edges |= 1 << i
	return {1: 10, 2: 11, 4: 12, 8: 13, 3: 14, 6: 24, 9: 9, 12: 19}.get(edges, -1)


func _biome_at(tile: Vector2i) -> String:
	if _map.id == TianxuMaps.WORLD_ID:
		return TianxuMaps.dominion_at(_map.world_origin + tile)
	if not _map.exit_biome.is_empty() and tile.y < _map.get_height() * 0.5:
		return _map.exit_biome
	return _map.biome


func _atlas_cell(index: int) -> Vector2i:
	@warning_ignore("integer_division")
	return Vector2i(index % 8, index / 8)


func _terrain_index(tile: Vector2i, code: String) -> int:
	var biome: String = _biome_at(tile)
	if code == "l":
		return Tile.FIRE_MAGMA
	if code == "~":
		if not _map.fixed_geography and _map.id == TianxuMaps.WORLD_ID and biome == "fire":
			return Tile.FIRE_MAGMA
		return Tile.DEEP_WATER
	if not _map.interior_theme.is_empty() or _map.id.contains("@") or _map.id in ["inn", "market", "sect_hall", "tribulation_hall"]:
		var temple: bool = "Hall" in _map.display_name
		if code == "#":
			return Tile.TEMPLE_WALL if temple else Tile.STONE_WALL
		if code == "g":
			return Tile.WOOD_FLOOR if temple else Tile.TEMPLE_FLOOR
		return Tile.TEMPLE_FLOOR if temple else Tile.WOOD_FLOOR
	match code:
		"town_wall": return Tile.STONE_WALL
		"yard_sand", ",": return Tile.YARD_SAND
		"farm_soil", "q": return Tile.FARM_SOIL
		"s": return Tile.SHALLOW_WATER
		"=": return Tile.WOOD_FLOOR if _map.fixed_geography else Tile.BRIDGE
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
		":", "D", "R", "approach_road", "town_paving": return Tile.PLAZA
		"#", "L":
			return Tile.STONE_WALL if not _map.landmarks.is_empty() else int(CLIFFS.get(biome, Tile.ROCK_FACE))
	var variants: Array = GROUND.get(biome, GROUND["sword"])
	return SETTLEMENT_GROUND.get(biome, variants[0]) if not _map.landmarks.is_empty() else variants[0]


func update_pickups(flags: Dictionary) -> void:
	if _picked_up != flags:
		_picked_up = flags
		_render_props()


func fixture_at(tile: Vector2i) -> Vector2i:
	tile -= _view_offset
	if _map.warps.has(_map.pos_key(tile)) or _map.get_tile_char(tile) == "R" or _fixture_bounds.has(tile):
		return tile + _view_offset
	var center: Vector2 = (Vector2(tile) + Vector2.ONE * 0.5) * Config.TILE_SIZE
	for foot: Vector2i in _fixture_bounds:
		if _fixture_bounds[foot].has_point(center):
			return foot + _view_offset
	return tile + _view_offset


func _render_props() -> void:
	if _props == null:
		return
	_fixture_bounds.clear()
	for child: Node in _props.get_children():
		if child != _pixel_structures:
			_props.remove_child(child)
			child.queue_free()
	for child: Node in _shadows.get_children():
		_shadows.remove_child(child)
		child.queue_free()
	for child: Node in _overhead.get_children():
		_overhead.remove_child(child)
		child.queue_free()
	if _map == null:
		return
	for layer: Dictionary in _map.exterior_art:
		if layer.has("path") and not layer.has("layers"):
			_add_painted_gate_roof(layer)
	for building: Dictionary in _map.landmarks:
		if building.get("painted", false):
			var door: Vector2i = building["tile"]
			var lot: Rect2i = building["lot"]
			var hit: Rect2i = lot.merge(Rect2i(door, Vector2i.ONE))
			_fixture_bounds[door] = Rect2(Vector2(hit.position * Config.TILE_SIZE), Vector2(hit.size * Config.TILE_SIZE))
			continue
		_add_prop(building["asset"], building["tile"], float(building["width"]) * Config.TILE_SIZE,
			building["threshold"], building.get("tint", Color.WHITE), true)
	for prop: Dictionary in _map.props:
		var tile: Vector2i = prop["tile"]
		if _uses_village_illustration(tile):
			if _map.interactables.has(tile):
				_fixture_bounds[tile] = Rect2(Vector2(tile * Config.TILE_SIZE), Vector2.ONE * Config.TILE_SIZE)
			continue
		var asset: String = prop["asset"]
		_add_prop(PROP_ASSETS.get(asset, asset), prop["tile"], prop.get("width", 0.0))
	for warp_key: String in _map.warps:
		var warp: Dictionary = _map.warps[warp_key]
		var tile: Vector2i = Vector2i(warp_key.get_slice(",", 0).to_int(), warp_key.get_slice(",", 1).to_int())
		if not _uses_village_illustration(tile) and warp["target_map"] in ["inn", "market", "sect_hall"]:
			var legacy_buildings: Dictionary = {"inn": "inn", "market": "market_stall", "sect_hall": "building_sword"}
			_add_prop(legacy_buildings[warp["target_map"]], tile)
	for y: int in range(_map.get_height()):
		for x: int in range(_map.get_width()):
			var tile: Vector2i = Vector2i(x, y)
			var ch: String = _map.get_tile_char(tile)
			if _uses_village_illustration(tile) and not FIELD_PROPS.has(ch):
				continue
			if ch == "R":
				_add_prop("rift_gate_glowing", tile)
			elif ch == "B":
				_add_prop("stone_stele", tile)
			elif ch == "T" and (_map.fixed_geography or posmod(hash(tile), 11) == 0):
				_add_prop(CANOPY.get(_biome_at(tile), "tree_pine"), tile)
			elif ch == "," and _map.id == TianxuMaps.WORLD_ID:
				var world: Vector2i = _map.world_origin + tile
				if posmod(world.x + world.y * 3, 11) in [1, 2] \
					and TianxuMaps.CARDINAL.any(func(step: Vector2i) -> bool: return _map.get_terrain_char(tile + step) == "~"):
					_add_prop("reeds", tile, 14.0)
			elif FIELD_PROPS.has(ch):
				var world: Vector2i = _map.world_origin + tile
				var key: String = "%s_obstacle_%d_%d" % [_map.id, world.x, world.y]
				if not _picked_up.get(key, false):
					_add_prop(FIELD_PROPS[ch], tile)
	for pickup: Dictionary in _map.pickups:
		var opened: bool = _picked_up.get(pickup.get("flag_id", ""), false)
		_add_prop("chest_open" if opened else "chest_closed", pickup["pos"])


func _add_painted_gate_roof(layer: Dictionary) -> void:
	var texture: Texture2D = load(layer["path"])
	var art: Rect2 = Rect2(layer["bounds"])
	var roof: Rect2 = layer["roof"]
	var source_per_tile: Vector2 = texture.get_size() / art.size
	var sprite := Sprite2D.new()
	sprite.texture = texture
	if str(layer["path"]).ends_with("_detail.webp"):
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	sprite.region_enabled = true
	sprite.region_rect = Rect2((roof.position - art.position) * source_per_tile, roof.size * source_per_tile)
	sprite.centered = false
	sprite.scale = Vector2.ONE * Config.TILE_SIZE / source_per_tile
	sprite.position = Vector2(roof.get_center().x, roof.end.y) * Config.TILE_SIZE
	sprite.offset = Vector2(-0.5, -1.0) * sprite.region_rect.size
	_overhead.add_child(sprite)


func _add_prop(
	id: String, tile: Vector2i, width: float = 0.0, threshold: Vector2 = Vector2.INF,
	tint: Color = Color.WHITE, clickable: bool = false
) -> void:
	var profile: Array = OverworldArt.PROFILES.get(id, [])
	if not _prop_textures.has(id):
		var source: Texture2D = AssetRegistry.get_texture(id if id.begins_with("world_") else "sprite_" + id)
		if source == null:
			return
		if profile.is_empty():
			if not id.begins_with("world_"):
				return
			var crop: Rect2i = source.get_image().get_used_rect()
			if not crop.has_area():
				return
			profile = [crop, Vector2i(crop.get_center().x, crop.end.y), 22, 12]
		var cropped: AtlasTexture = AtlasTexture.new()
		cropped.atlas = source
		cropped.region = profile[0]
		cropped.filter_clip = true
		_prop_textures[id] = cropped
	if profile.is_empty():
		var region := Rect2i(_prop_textures[id].region)
		profile = [region, Vector2i(region.get_center().x, region.end.y), 22, 12]
	var prop: Sprite2D = Sprite2D.new()
	prop.texture = _prop_textures[id]
	var crop: Rect2i = profile[0]
	var extent: Vector2 = Vector2(crop.size)
	var contact: Vector2 = Vector2(profile[1] - crop.position) if threshold == Vector2.INF else threshold * extent
	var render_width: float = width if width > 0.0 else float(profile[2])
	prop.scale = Vector2.ONE * minf(render_width / extent.x, 1.0)
	prop.offset = extent * 0.5 - contact
	prop.position = (Vector2(tile) + DOOR_CENTER) * Config.TILE_SIZE
	prop.modulate = tint
	_props.add_child(prop)
	if clickable or _map.interactables.has(tile):
		var painted: Rect2 = prop.get_rect()
		_fixture_bounds[tile] = Rect2(prop.position + painted.position * prop.scale, painted.size * prop.scale)
	if id == "paifang_frontal":
		_split_gate_roof(prop, crop)
		var post: Vector2 = Vector2(render_width * 0.27, 0)
		_add_contact_shadow(prop.position - post, float(profile[3]))
		_add_contact_shadow(prop.position + post, float(profile[3]))
	elif int(profile[3]) > 0:
		_add_contact_shadow(prop.position, float(profile[3]) * render_width / float(profile[2]))


func _split_gate_roof(body: Sprite2D, crop: Rect2i) -> void:
	var atlas: AtlasTexture = body.texture
	var roof_texture := AtlasTexture.new()
	roof_texture.atlas = atlas.atlas
	roof_texture.filter_clip = true
	roof_texture.region = Rect2(crop.position, Vector2i(crop.size.x, GATE_ROOF_HEIGHT))
	var roof := Sprite2D.new()
	roof.texture = roof_texture
	roof.centered = false
	roof.scale = body.scale
	roof.modulate = body.modulate
	roof.position = body.position
	roof.offset = body.get_rect().position
	_overhead.add_child(roof)

	var lower_texture := AtlasTexture.new()
	lower_texture.atlas = atlas.atlas
	lower_texture.filter_clip = true
	lower_texture.region = Rect2(crop.position + Vector2i(0, GATE_ROOF_HEIGHT),
		crop.size - Vector2i(0, GATE_ROOF_HEIGHT))
	body.texture = lower_texture
	body.centered = false
	body.offset = roof.offset + Vector2(0, GATE_ROOF_HEIGHT)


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
