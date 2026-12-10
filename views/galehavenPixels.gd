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
	detail_material.set_shader_parameter("detail", preload("res://data/galehavenDetail.png"))
	square = QuadMesh.new()
	square.size = Vector2.ONE
	var rgb: PackedByteArray = COLORS.pixels
	assert(rgb.size() == WIDTH * HEIGHT * 3)
	for top in range(0, HEIGHT, CHUNK):
		for left in range(0, WIDTH, CHUNK):
			var groups := {}
			for y in range(top, mini(HEIGHT, top + CHUNK)):
				for x in range(left, mini(WIDTH, left + CHUNK)):
					var index := y * WIDTH + x
					var owner := owners[index]
					if not groups.has(owner):
						groups[owner] = PackedFloat32Array()
					var data: PackedFloat32Array = groups[owner]
					# Godot stores each 2D transform as two padded rows,
					# followed by color and four source-coordinate bytes.
					var p := index * 3
					data.append_array(PackedFloat32Array([
						1, 0, 0, x - left + 0.5, 0, 1, 0, y - top + 0.5,
						rgb[p] / 255.0, rgb[p + 1] / 255.0, rgb[p + 2] / 255.0, 1,
						(x & 255) / 255.0, (y & 255) / 255.0, (x >> 8) / 255.0, (y >> 8) / 255.0]))
			for owner: int in groups:
				var mesh := MultiMesh.new()
				mesh.transform_format = MultiMesh.TRANSFORM_2D
				mesh.use_colors = true
				mesh.use_custom_data = true
				mesh.mesh = square
				mesh.instance_count = groups[owner].size() / 16
				mesh.buffer = groups[owner]
				batches[Vector3i(left, top, owner)] = mesh


func _draw() -> void:
	# Only the mainland approach strips are outside the authored city.
	for y in streets.size():
		var local_y := y - offset.y
		if local_y >= 0 and local_y < GalehavenReference.ART_BOUNDS.size.y:
			continue
		for x in streets[y].length():
			var color := Color("#ded0ad") if streets[y][x] == ":" else Color("#627b42")
			draw_rect(Rect2(x * 16, local_y * 16, 16, 16), color)
