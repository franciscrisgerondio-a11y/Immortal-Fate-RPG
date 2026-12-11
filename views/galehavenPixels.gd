class_name GalehavenPixels
extends Node2D

const COLORS = preload("res://data/galehavenColors.res")
const WIDTH := 1448
const HEIGHT := 1086
const SCALE := 1024.0 / WIDTH
const CHUNK := 64
const BASE_DENSITY := 5
const DETAIL_FACTOR := 3
const SOURCE_TEXTURE := preload("res://data/galehavenDetail.webp")

static var batches: Dictionary = {}
static var square: QuadMesh
static var detail_material: ShaderMaterial
static var source_image: Image
static var approach_textures: Array[Texture2D] = []

# Each visible chunk shares one high-density texture across all its depth layers.
var chunk_parts: Dictionary = {}
var resident: Dictionary = {}
var pending_task := -1
var pending_chunk := Vector2i.ZERO
var pending_image: Image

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
		var corner := Vector2i(key.x, key.y)
		if not floor_node.chunk_parts.has(corner):
			floor_node.chunk_parts[corner] = []
		floor_node.chunk_parts[corner].append(part)


static func build_batches() -> void:
	var mask: Image = preload("res://data/galehavenDepth.png").get_image()
	mask.convert(Image.FORMAT_L8)
	var owners := mask.get_data()
	detail_material = ShaderMaterial.new()
	detail_material.shader = preload("res://views/galehavenDetail.gdshader")
	var native := Image.create_from_data(WIDTH, HEIGHT, false, Image.FORMAT_RGB8, COLORS.pixels)
	detail_material.set_shader_parameter("overview", ImageTexture.create_from_image(native))
	detail_material.set_shader_parameter("detail", SOURCE_TEXTURE)
	source_image = SOURCE_TEXTURE.get_image()
	for swatch in [Rect2i(350, 8, 8, 8), Rect2i(716, 734, 12, 12)]:
		var enlarged := reconstruct(swatch)
		var center := Rect2i((swatch.position - padded(swatch).position) * BASE_DENSITY * DETAIL_FACTOR,
			swatch.size * BASE_DENSITY * DETAIL_FACTOR)
		approach_textures.append(ImageTexture.create_from_image(enlarged.get_region(center)))
	detail_material.set_shader_parameter("garden_art", preload("res://data/galehavenGardenStudy.webp"))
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


# The guard pixels supply the Lanczos filter on both sides of a chunk edge.
static func padded(area: Rect2i) -> Rect2i:
	return area.grow(1).intersection(Rect2i(0, 0, WIDTH, HEIGHT))


static func reconstruct(area: Rect2i) -> Image:
	var region := padded(area)
	var patch := source_image.get_region(Rect2i(region.position * BASE_DENSITY, region.size * BASE_DENSITY))
	patch.resize(patch.get_width() * DETAIL_FACTOR, patch.get_height() * DETAIL_FACTOR, Image.INTERPOLATE_LANCZOS)
	return patch


static func chunk_area(corner: Vector2i) -> Rect2i:
	return Rect2i(corner, Vector2i(CHUNK, CHUNK)).intersection(Rect2i(0, 0, WIDTH, HEIGHT))


func _prepare_chunk(corner: Vector2i) -> void:
	pending_image = reconstruct(chunk_area(corner))


func _process(_delta: float) -> void:
	var transform_to_screen := get_global_transform_with_canvas()
	var inverse := transform_to_screen.affine_inverse()
	var local_rect := (inverse * get_viewport_rect()).grow(CHUNK * SCALE)
	var visible_area := Rect2i(Rect2(local_rect.position / SCALE, local_rect.size / SCALE))
	var center := visible_area.get_center()
	var close_view := transform_to_screen.x.length() * SCALE > BASE_DENSITY
	for corner: Vector2i in resident.keys():
		if not close_view or not visible_area.intersects(chunk_area(corner)):
			for part: MultiMeshInstance2D in chunk_parts[corner]:
				part.material = detail_material
			resident.erase(corner)
	if pending_task >= 0:
		if not WorkerThreadPool.is_task_completed(pending_task):
			return
		WorkerThreadPool.wait_for_task_completion(pending_task)
		pending_task = -1
		var area := chunk_area(pending_chunk)
		if close_view and visible_area.intersects(area):
			var material := detail_material.duplicate() as ShaderMaterial
			var region := padded(area)
			material.set_shader_parameter("page", ImageTexture.create_from_image(pending_image))
			material.set_shader_parameter("page_bounds", Vector4(region.position.x, region.position.y, region.size.x, region.size.y))
			for part: MultiMeshInstance2D in chunk_parts[pending_chunk]:
				part.material = material
			resident[pending_chunk] = true
		pending_image = null
	if not close_view:
		return
	var first := visible_area.position.clampi(0, maxi(WIDTH, HEIGHT)) / CHUNK * CHUNK
	var best_distance := INF
	for y in range(first.y, mini(visible_area.end.y, HEIGHT), CHUNK):
		for x in range(first.x, mini(visible_area.end.x, WIDTH), CHUNK):
			var corner := Vector2i(x, y)
			if resident.has(corner):
				continue
			var distance := float(center.distance_squared_to(chunk_area(corner).get_center()))
			if distance < best_distance:
				best_distance = distance
				pending_chunk = corner
	if best_distance < INF:
		pending_task = WorkerThreadPool.add_task(_prepare_chunk.bind(pending_chunk))


func _exit_tree() -> void:
	if pending_task >= 0:
		WorkerThreadPool.wait_for_task_completion(pending_task)
		pending_task = -1


func _draw() -> void:
	# Only the mainland approach strips are outside the authored city.
	for y in streets.size():
		var local_y := y - offset.y
		if local_y >= 0 and local_y < GalehavenReference.ART_BOUNDS.size.y:
			continue
		for x in streets[y].length():
			# Extend the painted stone and greenery across the approach tiles.
			var road := streets[y][x] == ":"
			draw_texture_rect(approach_textures[int(road)], Rect2(x * 16, local_y * 16, 16, 16), false)
