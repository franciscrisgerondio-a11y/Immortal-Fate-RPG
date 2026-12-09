extends Node


func _ready() -> void:
	var builder := MapView.new()
	var tiles: TileSet = builder.build_tileset()
	builder.free()
	var result: Error = ResourceSaver.save(tiles, MapView.SHARED_TILESET)
	if result != OK:
		push_error("Could not write the shared Tianxu TileSet (%s)" % result)
	get_tree().quit(0 if result == OK else 1)
