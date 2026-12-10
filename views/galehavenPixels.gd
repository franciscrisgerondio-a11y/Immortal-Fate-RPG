class_name GalehavenPixels
extends Node2D

const COLORS = preload("res://data/galehavenColors.res")
const WIDTH := 1448
const HEIGHT := 1086
const SCALE := 1024.0 / WIDTH
const CHUNK := 64
static var batches: Dictionary = {}
static var square: QuadMesh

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
		build_batches(layer["sites"])
	var parents: Array[Node2D] = [floor_node]
	for site: Dictionary in layer["sites"]:
		for parent: Node2D in [world, overhead]:
			var section := Node2D.new()
			section.position = origin + Vector2(site["feet"]) * magnification
			section.scale = Vector2.ONE * magnification
			parent.add_child(section)
			parents.append(section)
	for key: Vector3i in batches:
		var part := MultiMeshInstance2D.new()
		part.multimesh = batches[key]
		var parent := parents[key.z]
		part.position = Vector2(key.x, key.y) * SCALE
		if key.z > 0:
			part.position -= (parent.position - origin) / magnification
		part.scale = Vector2.ONE * SCALE
		parent.add_child(part)


static func build_batches(sites: Array[Dictionary]) -> void:
	# Assign each colored square to exactly one depth pass. Walk-through
	# gateways keep the center of the passage on the floor.
	var owners := PackedByteArray()
	owners.resize(WIDTH * HEIGHT)
	for i in sites.size():
		var site := sites[i]
		if site["style"] in ["landmark", "open"]:
			continue
		var feet := Vector2i(Vector2(site["feet"]) / SCALE)
		var half := roundi(site["width"] / (2.0 * SCALE))
		var height := 85 if site["style"] == "tower" else 48
		if site["style"] == "gate":
			height = 60
		for y in range(maxi(0, feet.y - height), mini(HEIGHT, feet.y)):
			var start := maxi(0, feet.x - half)
			var end := mini(WIDTH, feet.x + half)
			for x in range(start, end):
				var roof := y < feet.y - 23
				if site["style"] == "gate" and not roof and absi(x - feet.x) < half / 2:
					continue
				owners[y * WIDTH + x] = 1 + 2 * i + int(roof)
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
					# followed by the instance's four color components.
					var p := index * 3
					data.append_array(PackedFloat32Array([
						1, 0, 0, x - left + 0.5, 0, 1, 0, y - top + 0.5,
						rgb[p] / 255.0, rgb[p + 1] / 255.0, rgb[p + 2] / 255.0, 1]))
			for owner: int in groups:
				var mesh := MultiMesh.new()
				mesh.transform_format = MultiMesh.TRANSFORM_2D
				mesh.use_colors = true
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
			var color := Color("#ded0ad") if streets[y][x] == ":" else Color("#627b42")
			draw_rect(Rect2(x * 16, local_y * 16, 16, 16), color)
