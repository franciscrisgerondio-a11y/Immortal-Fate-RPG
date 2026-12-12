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
	var region := Rect2i(574, 735, 93, 60)
	var detail: Image = preload("res://data/galehavenDetail.webp").get_image()
	detail.convert(Image.FORMAT_RGB8)
	if detail.get_size() != Vector2i(7240, 5430):
		push_error("Galehaven detail texture must cover the full city at 5×.")
		get_tree().quit(1)
		return
	# At intermediate zoom the finish should be visible away from House 2.
	var overview_scale := stage.scale
	var overview_position := stage.position
	var districts := preload("res://tests/cityDetailReview.gd").DISTRICTS
	for district in districts:
		var corner := Vector2i(districts[district])
		target.size = Vector2i(90, 90)
		stage.scale = overview_scale * 3
		stage.position = overview_position * 3 - Vector2(corner * 3)
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		var rendered := target.get_texture().get_image()
		rendered.convert(Image.FORMAT_RGB8)
		var plain := detail.get_region(Rect2i(corner * 5, Vector2i(150, 150)))
		plain.resize(90, 90, Image.INTERPOLATE_BILINEAR)
		if rendered.compute_image_metrics(plain, false)["mean"] <= 0.001:
			push_error("Missing intermediate zoom finish in " + district)
			get_tree().quit(1)
			return
	stage.scale = overview_scale
	# Compare the fine gameplay finish with the previous linear enlargement
	# using the same roof, doorway and paving coordinates on both sides.
	var baseline := detail.get_region(Rect2i(region.position * 5, region.size * 5))
	baseline.resize(region.size.x * 12, region.size.y * 12, Image.INTERPOLATE_BILINEAR)
	target.size = region.size * 12
	stage.scale *= 12.0
	stage.position = -Vector2(region.position * 12) - Vector2(0, GalehavenReference.ART_BOUNDS.position.y * Config.TILE_SIZE * GalehavenLayout.LOCAL_SCALE) * stage.scale
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var finished := target.get_texture().get_image()
	finished.convert(Image.FORMAT_RGB8)
	var old_pixels := baseline.get_data()
	var new_pixels := finished.get_data()
	var changed := 0
	var total_difference := 0
	for index in new_pixels.size():
		var difference := absi(new_pixels[index] - old_pixels[index])
		total_difference += difference
		if difference > 2:
			changed += 1
	var fraction := float(changed) / new_pixels.size()
	var mean := float(total_difference) / new_pixels.size()
	print("Fine surface pass: changed channel fraction ", fraction, ", mean absolute difference ", mean)
	var args := OS.get_cmdline_user_args()
	if args.size() == 1:
		DirAccess.make_dir_recursive_absolute(args[0])
		baseline.save_png(args[0].path_join("previous.png"))
		finished.save_png(args[0].path_join("current.png"))
	# Validate the registered cottage independently of the city-wide detail.
	var approved: Image = preload("res://data/galehavenCottageFinish.png").get_image()
	approved.convert(Image.FORMAT_RGB8)
	var art_error := 0.0
	var samples := 0
	for y in range(12, region.size.y * 12, 11):
		for x in range(12, region.size.x * 12, 11):
			var pixel := Vector2(region.position) + (Vector2(x, y) + Vector2(0.5, 0.5)) / 12.0
			var uv := (pixel - Vector2(586, 741.5)) / Vector2(54.333333, 39.166667)
			if not Rect2(0.08, 0.08, 0.84, 0.84).has_point(uv):
				continue
			var src := approved.get_pixelv(Vector2i(uv * Vector2(approved.get_size())))
			var dst := finished.get_pixel(x, y)
			art_error += (absf(src.r - dst.r) + absf(src.g - dst.g) + absf(src.b - dst.b)) * 85.0
			samples += 1
	art_error /= maxi(samples, 1)
	print("Approved cottage interior crop: mean absolute RGB error ", art_error)
	get_tree().quit(0 if errors == 0 and fraction > 0.25 and samples > 100 and art_error < 10.0 else 1)
