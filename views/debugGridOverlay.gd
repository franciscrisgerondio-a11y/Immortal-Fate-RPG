class_name DebugGridOverlay
extends Node2D

var _map_def: MapDef = null
var _player_tile: Vector2i = Vector2i.ZERO
var _npc_tiles: Array[Vector2i] = []
var _pickup_tiles: Array[Vector2i] = []
var _info_label: Label = null
var _hud_layer: CanvasLayer = null


func _ready() -> void:
	z_index = 50
	_hud_layer = CanvasLayer.new()
	_hud_layer.layer = 10
	add_child(_hud_layer)

	_info_label = Label.new()
	_info_label.position = Vector2(8, 8)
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
	for y: int in range(_map_def.get_height()):
		for x: int in range(_map_def.get_width()):
			var ch: String = _map_def.get_tile_char(Vector2i(x, y))
			var rect: Rect2 = Rect2(float(x) * ts, float(y) * ts, ts, ts)
			draw_rect(rect, _color_for_tile(ch), true)
			draw_rect(rect, Color(0.0, 0.0, 0.0, 0.2), false, 1.0)

	for p_tile: Vector2i in _pickup_tiles:
		var p_rect: Rect2 = Rect2(float(p_tile.x) * ts + 8.0, float(p_tile.y) * ts + 8.0, ts - 16.0, ts - 16.0)
		draw_rect(p_rect, Color(1.0, 0.85, 0.1, 1.0), true)

	for n_tile: Vector2i in _npc_tiles:
		var n_rect: Rect2 = Rect2(float(n_tile.x) * ts + 5.0, float(n_tile.y) * ts + 5.0, ts - 10.0, ts - 10.0)
		draw_rect(n_rect, Color(0.9, 0.25, 0.25, 1.0), true)

	var player_rect: Rect2 = Rect2(float(_player_tile.x) * ts + 4.0, float(_player_tile.y) * ts + 4.0, ts - 8.0, ts - 8.0)
	draw_rect(player_rect, Color(0.95, 0.95, 0.95, 1.0), true)


func _color_for_tile(ch: String) -> Color:
	match ch:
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
		"D":
			return Color(0.75, 0.48, 0.20, 1.0)
		"L":
			return Color(0.45, 0.36, 0.24, 1.0)
		"B":
			return Color(0.65, 0.20, 0.72, 1.0)
		"I":
			return Color(0.20, 0.68, 0.65, 1.0)
		"M":
			return Color(0.82, 0.65, 0.22, 1.0)
		_:
			return Color(0.5, 0.5, 0.5, 1.0)
