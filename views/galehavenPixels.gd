class_name GalehavenPixels
extends Node2D

const COLORS = preload("res://data/galehavenColors.res")
const WIDTH := 1448
const HEIGHT := 1086
const SCALE := 1024.0 / WIDTH
const CHUNK := 64
static var batches: Dictionary = {}
static var square: QuadMesh
static var detail_material: ShaderMaterial

var streets: PackedStringArray
var offset: Vector2i


static func mount(layer: Dictionary, ground: Node2D, world: Node2D, overhead: Node2D) -> void:
	var origin := Vector2((layer["bounds"].position + layer["art_offset"]) * Config.TILE_SIZE)
	var magnification: int = layer.get("magnification", 1)
	var floor_node := GalehavenPixels.new()
	floor_node.streets = layer["streets"]
	floor_node.offset = layer["art_offset"] / magnification
	floor_node.scale = Vector2.ONE * magnification
	floor_node.position = origin
	ground.add_child(floor_node)
	if batches.is_empty():
		build_batches()
	var parents: Array[Node2D] = [floor_node]
	for site: Dictionary in GalehavenLayout.SITES.data:
		for parent: Node2D in [world, overhead]:
			var section := Node2D.new()
			section.position = origin + Vector2(site.x, site.y) * SCALE * magnification
			section.scale = Vector2.ONE * magnification
			parent.add_child(section)
			parents.append(section)
	# Additional foliage and smaller structures share eight-source-pixel
	# baseline bands. Each band sorts against the real character feet.
	for band in 136:
		var section := Node2D.new()
		section.position = origin + Vector2(0, band * 8 + 4) * SCALE * magnification
		section.scale = Vector2.ONE * magnification
		world.add_child(section)
		parents.append(section)
	for key: Vector3i in batches:
		var part := MultiMeshInstance2D.new()
		part.multimesh = batches[key]
		part.material = detail_material
		var parent := parents[key.z]
		part.position = Vector2(key.x, key.y) * SCALE
		if key.z > 0:
			part.position -= (parent.position - origin) / magnification
		part.scale = Vector2.ONE * SCALE
		parent.add_child(part)


static func build_batches() -> void:
	var mask: Image = preload("res://data/galehavenDepth.png").get_image()
	mask.convert(Image.FORMAT_L8)
	var owners := mask.get_data()
	detail_material = ShaderMaterial.new()
	detail_material.shader = preload("res://views/galehavenDetail.gdshader")
	var native := Image.create_from_data(WIDTH, HEIGHT, false, Image.FORMAT_RGB8, COLORS.pixels)
	detail_material.set_shader_parameter("overview", ImageTexture.create_from_image(native))
	detail_material.set_shader_parameter("detail", preload("res://data/galehavenDetail.webp"))
	detail_material.set_shader_parameter("cottage_art", preload("res://data/galehavenCottageFinish.png"))
	square = QuadMesh.new()
	square.size = Vector2.ONE
	for top in range(0, HEIGHT, CHUNK):
		for left in range(0, WIDTH, CHUNK):
			var groups := {}
			var right := mini(WIDTH, left + CHUNK)
			for y in range(top, mini(HEIGHT, top + CHUNK)):
				var x: int = left
				while x < right:
					var owner := owners[y * WIDTH + x]
					var end := x + 1
					while end < right and owners[y * WIDTH + end] == owner:
						end += 1
					var length := end - x
					if not groups.has(owner):
						groups[owner] = PackedFloat32Array()
					var data: PackedFloat32Array = groups[owner]
					# Exactly represent a row of adjoining pixels with one
					# instance. Runs end at every depth or chunk boundary.
					var roof := owner > 0 and owner <= 118 and owner % 2 == 0
					var packed_x := (x >> 8) | (((length - 1) & 15) << 3)
					var packed_y := (y >> 8) | (((length - 1) >> 4) << 3)
					if owner > 0 and owner <= 118:
						packed_y |= 32
					if roof:
						packed_x |= 128
					data.append_array(PackedFloat32Array([
						length, 0, 0, x - left + length * 0.5, 0, 1, 0, y - top + 0.5,
						(x & 255) / 255.0, (y & 255) / 255.0, packed_x / 255.0, packed_y / 255.0]))
					x = end
			for owner: int in groups:
				var mesh := MultiMesh.new()
				mesh.transform_format = MultiMesh.TRANSFORM_2D
				mesh.use_custom_data = true
				mesh.mesh = square
				mesh.instance_count = groups[owner].size() / 12
				mesh.buffer = groups[owner]
				batches[Vector3i(left, top, owner)] = mesh


func _draw() -> void:
	# Only the mainland approach strips are outside the authored city.
	for y in streets.size():
		var local_y := y - offset.y
		if local_y >= 0 and local_y < GalehavenReference.ART_BOUNDS.size.y:
			continue
		for x in streets[y].length():
			# Extend the painted stone and greenery across the approach tiles.
			var road := streets[y][x] == ":"
			var source := Vector2(716, 734) if road else Vector2(350, 8)
			var side := 12 if road else 8
			draw_texture_rect_region(preload("res://data/galehavenDetail.webp"),
				Rect2(x * 16, local_y * 16, 16, 16), Rect2(source * 5, Vector2.ONE * side * 5))
