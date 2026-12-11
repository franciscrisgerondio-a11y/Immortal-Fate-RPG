extends Node

func _ready() -> void:
	GalehavenPixels.build_batches()
	var total := 0
	for y in range(0, GalehavenPixels.HEIGHT, GalehavenPixels.CHUNK):
		for x in range(0, GalehavenPixels.WIDTH, GalehavenPixels.CHUNK):
			var area := GalehavenPixels.chunk_area(Vector2i(x, y))
			var region := GalehavenPixels.padded(area)
			var page := GalehavenPixels.reconstruct(area)
			if page.get_size() != region.size * 15:
				push_error("Incorrect detail dimensions at %s" % area)
				get_tree().quit(1)
				return
			total += (area.size * 15).x * (area.size * 15).y
	if total != 21720 * 16290:
		get_tree().quit(1)
		return
	print("PASS: reconstructed ", total, " city texels, excluding guard pixels.")
	# Exercise page binding and eviction through the same mount used in play.
	var target := SubViewport.new()
	target.size = Vector2i(180, 180)
	add_child(target)
	var stage := Node2D.new()
	target.add_child(stage)
	var layers: Array[Node2D] = []
	for i in 3:
		var layer := Node2D.new()
		stage.add_child(layer)
		layers.append(layer)
	GalehavenPixels.mount({"bounds": Rect2i(), "art_offset": Vector2i.ZERO, "streets": PackedStringArray()}, layers[0], layers[1], layers[2])
	var floor_node := layers[0].get_child(0) as GalehavenPixels
	stage.scale = Vector2.ONE * 15.0 / GalehavenPixels.SCALE
	for corner in [Vector2i.ZERO, Vector2i(1408, 1024)]:
		stage.position = -Vector2(corner) * 15.0
		var deadline := Time.get_ticks_msec() + 15000
		while not floor_node.resident.has(corner) and Time.get_ticks_msec() < deadline:
			await get_tree().process_frame
		if not floor_node.resident.has(corner):
			push_error("Visible chunk was never installed at %s" % corner)
			get_tree().quit(1)
			return
		for part: MultiMeshInstance2D in floor_node.chunk_parts[corner]:
			var material := part.material as ShaderMaterial
			var page: Texture2D = material.get_shader_parameter("page")
			if page == null or page.get_size() != Vector2(GalehavenPixels.padded(GalehavenPixels.chunk_area(corner)).size * 15):
				get_tree().quit(1)
				return
	if floor_node.resident.has(Vector2i.ZERO):
		get_tree().quit(1)
		return
	print("PASS: visible detail pages mounted at opposite corners and released after scrolling.")
	get_tree().quit()
