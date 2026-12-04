class_name MapView
extends Node2D

var ground_layer: TileMapLayer = null
var decoration_layer: TileMapLayer = null


func _ready() -> void:
	ground_layer = TileMapLayer.new()
	ground_layer.name = "GroundLayer"
	add_child(ground_layer)

	decoration_layer = TileMapLayer.new()
	decoration_layer.name = "DecorationLayer"
	add_child(decoration_layer)


func render_map(map_def: MapDef) -> bool:
	if map_def == null:
		ground_layer.tile_set = null
		decoration_layer.tile_set = null
		return false

	var key: String = map_def.asset_id if not map_def.asset_id.is_empty() else "tileset_" + map_def.id
	var ts: TileSet = AssetRegistry.get_tile_set(key)
	ground_layer.clear()
	decoration_layer.clear()
	ground_layer.tile_set = ts
	decoration_layer.tile_set = ts

	if ts == null:
		return false

	for y: int in range(map_def.get_height()):
		for x: int in range(map_def.get_width()):
			var pos: Vector2i = Vector2i(x, y)
			var ch: String = map_def.get_tile_char(pos)
			ground_layer.set_cell(pos, 0, Vector2i(0, 0))
			if ch != ".":
				var atlas: Vector2i = _char_to_atlas(ch)
				decoration_layer.set_cell(pos, 0, atlas)
	return true


func _char_to_atlas(ch: String) -> Vector2i:
	match ch:
		"#":
			return Vector2i(1, 0)
		"g":
			return Vector2i(2, 0)
		"~":
			return Vector2i(3, 0)
		"T":
			return Vector2i(4, 0)
		"D":
			return Vector2i(5, 0)
		"L":
			return Vector2i(6, 0)
		"B":
			return Vector2i(7, 0)
		"I":
			return Vector2i(8, 0)
		"M":
			return Vector2i(9, 0)
		_:
			return Vector2i(0, 0)
