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
	# Sample the actual magnified rendering path through a market roof and alley.
	var region := Rect2i(556, 733, 120, 64)
	var detail: Image = preload("res://data/galehavenDetail.png").get_image()
	detail.convert(Image.FORMAT_RGB8)
	var expected := detail.get_region(Rect2i(region.position * 3, region.size * 3)).get_data()
	target.size = region.size * 3
	stage.scale *= 3.0
	stage.position = stage.position * 3.0 - Vector2(region.position * 3)
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var close_view := target.get_texture().get_image()
	close_view.convert(Image.FORMAT_RGB8)
	var result := close_view.get_data()
	var worst := 0
	for index in result.size():
		worst = maxi(worst, absi(result[index] - expected[index]))
	print("Magnified roof and lane: maximum RGB channel error ", worst)
	get_tree().quit(0 if errors == 0 and worst <= 2 else 1)
