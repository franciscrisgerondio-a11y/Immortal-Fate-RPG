class_name DebugGridOverlay
extends Node2D

var _map_def: MapDef = null
var _player_tile: Vector2i = Vector2i.ZERO
var _npc_tiles: Array[Vector2i] = []
var _pickup_tiles: Array[Vector2i] = []
var _info_label: Label = null
var _hud_layer: CanvasLayer = null


func _ready() -> void:
	z_index = -1
	_hud_layer = CanvasLayer.new()
	_hud_layer.layer = 10
	add_child(_hud_layer)

	_info_label = Label.new()
	_info_label.position = Vector2(4, 3)
	_info_label.add_theme_font_size_override("font_size", 9)
	_info_label.add_theme_color_override("font_shadow_color", Color.BLACK)
	_info_label.add_theme_constant_override("shadow_offset_x", 1)
	_info_label.add_theme_constant_override("shadow_offset_y", 1)
	_hud_layer.add_child(_info_label)


func set_debug_visible(enabled: bool) -> void:
	visible = enabled
	if _hud_layer != null:
		_hud_layer.visible = enabled
	queue_redraw()


func update_state(
	map_def: MapDef,
	player_tile: Vector2i,
	npc_tiles: Array[Vector2i],
	pickup_tiles: Array[Vector2i],
	steps_since_encounter: int,
	defeated_flags: Dictionary
) -> void:
	_map_def = map_def
	_hud_layer.visible = visible
	_player_tile = player_tile
	_npc_tiles = npc_tiles.duplicate()
	_pickup_tiles = pickup_tiles.duplicate()
	if _info_label != null and _map_def != null:
		_info_label.text = "Map: %s | Tile: (%d,%d) | GrassSteps: %d | Flags: %s | [F3 Debug]" % [
			_map_def.id,
			player_tile.x,
			player_tile.y,
			steps_since_encounter,
			str(defeated_flags.keys()),
		]
	queue_redraw()


func _draw() -> void:
	if not visible or _map_def == null:
		return

	var ts: float = float(Config.TILE_SIZE)
	var camera := get_viewport().get_camera_2d()
	var zoom := camera.zoom.x if camera else Config.WORLD_CAMERA_ZOOM
	var half_view: Vector2i = Vector2i((get_viewport_rect().size / (ts * 2.0 * zoom)).ceil())
	var margin: Vector2i = half_view * 2 + Vector2i(3, 3)
	var first: Vector2i = (_player_tile - margin).clamp(Vector2i.ZERO, Vector2i(_map_def.get_width(), _map_def.get_height()))
	var last: Vector2i = (_player_tile + margin).clamp(Vector2i.ZERO, Vector2i(_map_def.get_width(), _map_def.get_height()))
	for y: int in range(first.y, last.y):
		for x: int in range(first.x, last.x):
			var tile: Vector2i = Vector2i(x, y)
			var ch: String = _map_def.get_tile_char(tile)
			var rect: Rect2 = Rect2(float(x) * ts, float(y) * ts, ts, ts)
			var color: Color = _color_for_tile(ch)
			if ch == "." and not _map_def.biome.is_empty() and TianxuMaps.BIOMES.has(_map_def.biome):
				color = Color(TianxuMaps.BIOMES[_map_def.biome][1])
			elif ch == "." and _map_def.id == TianxuMaps.WORLD_ID:
				var school: String = TianxuMaps.dominion_at(_map_def.world_origin + Vector2i(x, y))
				color = Color(TianxuMaps.BIOMES[school][1])
			draw_rect(rect, color * MapDef.ELEVATION_TINTS[_map_def.elevation_band(tile)], true)
			draw_rect(rect, Color(0.0, 0.0, 0.0, 0.2), false, 1.0)

	for p_tile: Vector2i in _pickup_tiles:
		var p_rect: Rect2 = Rect2(float(p_tile.x) * ts + ts * 0.25, float(p_tile.y) * ts + ts * 0.25, ts * 0.5, ts * 0.5)
		draw_rect(p_rect, Color(1.0, 0.85, 0.1, 1.0), true)




func _color_for_tile(ch: String) -> Color:
	if ch.is_valid_int():
		var zone: int = ch.to_int() - 1
		return Color(0.31 + zone * 0.026, 0.14 + (zone % 3) * 0.055, 0.23 + (zone % 2) * 0.10)
	match ch:
		":":
			return Color(0.34, 0.46, 0.37)
		"v":
			return Color(0.71, 0.68, 0.39)
		"m":
			return Color(0.38, 0.24, 0.49)
		"s":
			return Color(0.24, 0.58, 0.64)
		"W":
			return Color(0.85, 0.69, 0.30)
		"h":
			return Color(0.51, 0.70, 0.33)
		"R":
			return Color(0.46, 0.28, 0.71)
		"#":
			return Color(0.28, 0.28, 0.32, 1.0)
		".":
			return Color(0.58, 0.56, 0.48, 1.0)
		"g":
			return Color(0.22, 0.62, 0.25, 1.0)
		"~":
			return Color(0.18, 0.45, 0.82, 1.0)
		"T":
			return Color(0.12, 0.36, 0.16, 1.0)
		"F":
			return Color(0.27, 0.47, 0.24, 1.0)
		"D":
			return Color(0.75, 0.48, 0.20, 1.0)
		"L":
			return Color(0.45, 0.36, 0.24, 1.0)
		"O":
			return Color(0.40, 0.39, 0.42, 1.0)
		"B":
			return Color(0.65, 0.20, 0.72, 1.0)
		"I":
			return Color(0.20, 0.68, 0.65, 1.0)
		"M":
			return Color(0.82, 0.65, 0.22, 1.0)
		_:
			return Color(0.5, 0.5, 0.5, 1.0)
