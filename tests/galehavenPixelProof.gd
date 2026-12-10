extends Node

func _ready() -> void:
	var geography := TianxuMaps.new(0, TianxuWorld.settlements())
	var city := GalehavenLayout.local_map(TianxuExterior.new(geography).area("wind_city"))
	var target := SubViewport.new()
	target.size = Vector2i(1448, 1086)
	target.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(target)
	var stage := Node2D.new()
	target.add_child(stage)
	stage.scale = Vector2.ONE / (GalehavenPixels.SCALE * GalehavenLayout.LOCAL_SCALE)
	stage.position.y = -GalehavenReference.ART_BOUNDS.position.y * Config.TILE_SIZE * GalehavenLayout.LOCAL_SCALE * stage.scale.y
	var layers: Array[Node2D] = []
	for i in 3:
		var layer := Node2D.new()
		stage.add_child(layer)
		layers.append(layer)
	GalehavenPixels.mount(city.exterior_art[0], layers[0], layers[1], layers[2])
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var image := target.get_texture().get_image()
	image.save_png("../Galehaven_Native_Godot.png")
	image.convert(Image.FORMAT_RGB8)
	var pixels := image.get_data()
	var source: PackedByteArray = GalehavenPixels.COLORS.pixels
	var errors := 0
	for i in pixels.size():
		if pixels[i] != source[i]:
			errors += 1
	print("Channel mismatches ", errors)
	get_tree().quit(0 if errors == 0 else 1)
