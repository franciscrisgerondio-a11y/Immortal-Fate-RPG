class_name MainlandLandscape
extends RefCounted

enum Form { GROVE, MEADOW, RIDGE, POND, MARSH, MOOR }

# Region-local sites alongside the four settlement roads in each dominion.
const SITES: Dictionary = {
	"wind": [[Form.MOOR, 168, 167], [Form.MARSH, 65, 80], [Form.RIDGE, 251, 76], [Form.MEADOW, 116, 210]],
	"thunder": [[Form.RIDGE, 144, 118], [Form.MARSH, 52, 91], [Form.GROVE, 268, 178], [Form.RIDGE, 205, 252]],
	"spear": [[Form.GROVE, 151, 133], [Form.MEADOW, 109, 106], [Form.POND, 252, 92], [Form.GROVE, 242, 229]],
	"blade": [[Form.RIDGE, 154, 135], [Form.MEADOW, 106, 91], [Form.RIDGE, 235, 191], [Form.POND, 108, 249]],
	"wood": [[Form.GROVE, 145, 168], [Form.POND, 94, 101], [Form.GROVE, 216, 122], [Form.MEADOW, 213, 255]],
	"palm": [[Form.POND, 131, 139], [Form.GROVE, 97, 94], [Form.MEADOW, 218, 103], [Form.POND, 179, 254]],
	"sword": [[Form.GROVE, 147, 113], [Form.MEADOW, 70, 93], [Form.RIDGE, 225, 102], [Form.POND, 198, 240]],
	"fist": [[Form.RIDGE, 144, 124], [Form.GROVE, 58, 84], [Form.RIDGE, 242, 124], [Form.MEADOW, 194, 263]],
	"water": [[Form.POND, 157, 136], [Form.GROVE, 54, 105], [Form.POND, 225, 87], [Form.POND, 222, 206]],
	"earth": [[Form.RIDGE, 153, 148], [Form.MEADOW, 96, 104], [Form.RIDGE, 244, 105], [Form.GROVE, 200, 245]],
	"finger": [[Form.GROVE, 135, 157], [Form.POND, 55, 108], [Form.GROVE, 240, 129], [Form.RIDGE, 185, 241]],
	"fire": [[Form.RIDGE, 141, 145], [Form.GROVE, 60, 113], [Form.RIDGE, 239, 127], [Form.MEADOW, 168, 261]],
}
# Longer views between settlements use larger formations beyond the town approaches.
const CONNECTOR_SITES: Dictionary = {
	"wind": [[Form.GROVE, 128, 190], [Form.RIDGE, 154, 146], [Form.GROVE, 160, 174], [Form.POND, 136, 110]],
	"thunder": [[Form.RIDGE, 122, 112], [Form.GROVE, 180, 106], [Form.RIDGE, 180, 196], [Form.GROVE, 220, 148]],
	"spear": [[Form.GROVE, 170, 158], [Form.POND, 196, 134], [Form.GROVE, 298, 114], [Form.RIDGE, 120, 112]],
	"blade": [[Form.RIDGE, 140, 240], [Form.GROVE, 130, 102], [Form.RIDGE, 190, 126], [Form.GROVE, 188, 152]],
	"wood": [[Form.GROVE, 226, 226], [Form.POND, 182, 120], [Form.GROVE, 200, 270], [Form.GROVE, 156, 182]],
	"palm": [[Form.GROVE, 214, 260], [Form.POND, 172, 136], [Form.GROVE, 182, 244], [Form.POND, 116, 106]],
	"sword": [[Form.GROVE, 116, 126], [Form.RIDGE, 206, 124], [Form.GROVE, 188, 268], [Form.POND, 212, 82]],
	"fist": [[Form.RIDGE, 160, 156], [Form.GROVE, 174, 242], [Form.RIDGE, 180, 266], [Form.POND, 28, 118]],
	"water": [[Form.POND, 248, 98], [Form.GROVE, 288, 100], [Form.POND, 212, 100], [Form.GROVE, 132, 178]],
	"earth": [[Form.RIDGE, 118, 132], [Form.GROVE, 212, 106], [Form.RIDGE, 204, 232], [Form.POND, 172, 178]],
	"finger": [[Form.GROVE, 160, 136], [Form.POND, 148, 174], [Form.GROVE, 36, 126], [Form.RIDGE, 294, 130]],
	"fire": [[Form.RIDGE, 172, 158], [Form.GROVE, 66, 102], [Form.RIDGE, 152, 128], [Form.GROVE, 222, 132]],
}
# Each pass has two smaller landforms alongside its through-road.
const PASS_SITES: Dictionary = {
	"pass_wind_thunder": [[Form.RIDGE, 13, 15], [Form.MOOR, 7, 27]],
	"pass_wind_wood": [[Form.MOOR, 13, 12], [Form.GROVE, 6, 26]],
	"pass_thunder_spear": [[Form.RIDGE, 15, 14], [Form.GROVE, 6, 25]],
	"pass_thunder_palm": [[Form.MARSH, 15, 16], [Form.RIDGE, 7, 25]],
	"pass_spear_blade": [[Form.GROVE, 15, 9], [Form.RIDGE, 6, 30]],
	"pass_spear_sword": [[Form.GROVE, 15, 7], [Form.MEADOW, 7, 32]],
	"pass_blade_fist": [[Form.RIDGE, 13, 15], [Form.RIDGE, 6, 31]],
	"pass_wood_palm": [[Form.GROVE, 15, 12], [Form.MARSH, 6, 31]],
	"pass_wood_water": [[Form.GROVE, 15, 11], [Form.POND, 7, 28]],
	"pass_palm_sword": [[Form.MARSH, 13, 9], [Form.GROVE, 7, 27]],
	"pass_palm_earth": [[Form.MARSH, 15, 15], [Form.RIDGE, 7, 32]],
	"pass_sword_fist": [[Form.MEADOW, 13, 15], [Form.RIDGE, 6, 32]],
	"pass_sword_finger": [[Form.GROVE, 5, 14], [Form.POND, 7, 31]],
	"pass_fist_fire": [[Form.RIDGE, 13, 15], [Form.MOOR, 6, 23]],
	"pass_water_earth": [[Form.POND, 15, 14], [Form.RIDGE, 14, 32]],
	"pass_earth_finger": [[Form.RIDGE, 15, 13], [Form.GROVE, 6, 24]],
	"pass_finger_fire": [[Form.GROVE, 5, 16], [Form.RIDGE, 6, 28]],
}
const RADII: Array[Vector2i] = [Vector2i(9, 6), Vector2i(11, 5), Vector2i(7, 5),
	Vector2i(8, 5), Vector2i(8, 5), Vector2i(11, 6)]
const NATURAL_FLOOR: String = ".gF"
const PASS_HALF_WIDTH: int = 3


static func compose(school: String, terrain: Array[PackedStringArray], placements: Array) -> void:
	var protected: Dictionary = {}
	for placement: Dictionary in placements:
		var tile: Vector2i = FixedMapAdapter.point(placement["tile"])
		for y: int in range(tile.y - 2, tile.y + 3):
			for x: int in range(tile.x - 2, tile.x + 3):
				protected[Vector2i(x, y)] = true
	for site: Array in SITES[school]:
		_shape_site(terrain, Vector2i(site[1], site[2]), site[0], RADII[site[0]], protected)
	for site: Array in CONNECTOR_SITES[school]:
		var form: int = site[0]
		var radius := Vector2i(12, 7) if form == Form.GROVE else Vector2i(10, 6)
		_shape_site(terrain, Vector2i(site[1], site[2]), form, radius, protected)

	var spread: int = 6 if school in ["blade", "earth", "fire"] else (5 if school in ["wind", "thunder"] else 3)
	for y: int in range(3, terrain.size() - 3, 3):
		var offset: int = floori(y / 3.0) % spread
		for slot: int in range(3 + offset, terrain[y].size() - 3, spread):
			var x: int = slot + (floori(slot / 11.0) + floori(y / 7.0)) % 3 - 1
			if terrain[y][x] != "F" or protected.has(Vector2i(x, y)):
				continue
			if terrain[y - 1][x] in NATURAL_FLOOR and terrain[y + 1][x] in NATURAL_FLOOR \
				and terrain[y][x - 1] in NATURAL_FLOOR and terrain[y][x + 1] in NATURAL_FLOOR:
				terrain[y][x] = "T"


static func dress_pass(id: String, terrain: Array[PackedStringArray], placements: Array, reserved: Dictionary) -> void:
	var protected: Dictionary = reserved.duplicate()
	for placement: Dictionary in placements:
		var tile: Vector2i = FixedMapAdapter.point(placement["tile"])
		for y: int in range(tile.y - 1, tile.y + 2):
			for x: int in range(tile.x - 1, tile.x + 2):
				protected[Vector2i(x, y)] = true
	for site: Array in PASS_SITES[id]:
		var center := Vector2i(site[1], site[2])
		var form: int = site[0]
		var radius := Vector2i(3, 4) if form in [Form.RIDGE, Form.GROVE] else Vector2i(3, 3)
		_shape_site(terrain, center, form, radius, protected)
		if form == Form.GROVE:
			for offset: Vector2i in [Vector2i(-1, -1), Vector2i(1, 0), Vector2i(0, 2)]:
				var tile: Vector2i = center + offset
				if terrain[tile.y][tile.x] == "F" and not protected.has(tile):
					terrain[tile.y][tile.x] = "T"


static func plant_roadside_gardens(terrain: Array[PackedStringArray], center: Vector2i, city: bool, placements: Array) -> void:
	var size := Vector2i(5, 3) if city else Vector2i(3, 3)
	var nearby: Array[Vector2i] = []
	for placement: Dictionary in placements:
		var tile: Vector2i = FixedMapAdapter.point(placement["tile"])
		if absi(tile.x - center.x) <= 22 and absi(tile.y - center.y) <= 22:
			nearby.append(tile)
	for corner: Vector2i in [Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(1, 1)]:
		var garden: Rect2i = _garden_at(terrain, center, corner, size)
		if not garden.has_area():
			continue
		MapBuilder.fill_rect(terrain, garden, "F")
		var tree: Vector2i = garden.get_center()
		if not nearby.any(func(tile: Vector2i) -> bool: return tile.distance_squared_to(tree) <= 4):
			terrain[tree.y][tree.x] = "T"


static func frame_region_edges(school: String, terrain: Array[PackedStringArray], mouths: Array[Vector2i]) -> void:
	var size: int = terrain.size()
	var outer: int = size - 1
	var stony: bool = school in ["blade", "fist", "earth", "fire", "thunder", "wind"]
	for side: int in range(TianxuMaps.CARDINAL.size()):
		var outward: Vector2i = TianxuMaps.CARDINAL[side]
		var horizontal: bool = outward.y != 0
		var edge_start := Vector2i(0 if horizontal or outward.x < 0 else outer, 0 if not horizontal or outward.y < 0 else outer)
		var alongside := Vector2i.RIGHT if horizontal else Vector2i.DOWN
		var side_axis: int = 1 if horizontal else 0
		var openings: Array[int] = []
		for mouth: Vector2i in mouths:
			if mouth[side_axis] == edge_start[side_axis]:
				openings.append(mouth[1 - side_axis])
		for offset: int in size:
			var edge: Vector2i = edge_start + alongside * offset
			var grade: int = (floori(offset / 8.0) + side) % 4
			var depth: int = [3, 5, 4, 2][grade]
			for inset: int in depth:
				var tile: Vector2i = edge - outward * inset
				var code: String = terrain[tile.y][tile.x]
				var width: int = PASS_HALF_WIDTH + (1 if inset >= 2 else 0)
				if inset > 0 and openings.any(func(mouth: int) -> bool: return absi(offset - mouth) <= width):
					continue
				if not code in NATURAL_FLOOR + ",":
					continue
				if stony:
					terrain[tile.y][tile.x] = "#"
				else:
					terrain[tile.y][tile.x] = "T" if inset == 0 or (inset == 2 and offset % 3 == 0) else "F"


static func _garden_at(terrain: Array[PackedStringArray], center: Vector2i, corner: Vector2i, size: Vector2i) -> Rect2i:
	var bounds := Rect2i(Vector2i.ZERO, Vector2i(terrain[0].size(), terrain.size()))
	for distance: int in [6, 9, 12, 15]:
		for altitude: int in [3, 5, 8, 11, 14]:
			var midpoint: Vector2i = center + corner * Vector2i(distance, altitude)
			var half_size := Vector2i(floori(size.x * 0.5), floori(size.y * 0.5))
			var plot := Rect2i(midpoint - half_size, size)
			var circuit: Rect2i = plot.grow(1)
			if not bounds.encloses(circuit):
				continue
			# An unbroken loop of street remains around each reclaimed patch.
			var clear: bool = true
			for y: int in range(circuit.position.y, circuit.end.y):
				for x: int in range(circuit.position.x, circuit.end.x):
					if terrain[y][x] != ":":
						clear = false
						break
				if not clear:
					break
			if clear:
				return plot
	return Rect2i()


static func _shape_site(terrain: Array[PackedStringArray], center: Vector2i, form: int, radius: Vector2i, protected: Dictionary) -> void:
	var shallows: Array[Vector2i] = []
	for y: int in range(-radius.y, radius.y + 1):
		var width: int = radius.x - maxi(0, absi(y) - 2) * 2
		for x: int in range(-width, width + 1):
			var tile: Vector2i = center + Vector2i(x, y)
			if protected.has(tile) or terrain[tile.y][tile.x] not in NATURAL_FLOOR:
				continue
			var rim: bool = absi(y) == radius.y or absi(x) >= width - 1
			match form:
				Form.GROVE: terrain[tile.y][tile.x] = "F"
				Form.RIDGE: terrain[tile.y][tile.x] = "g" if rim else "#"
				Form.POND:
					terrain[tile.y][tile.x] = "s" if rim else "~"
					if rim:
						shallows.append(tile)
				Form.MARSH: terrain[tile.y][tile.x] = "s" if absi(y) < 2 and absi(x) <= width - 3 else "F"
				Form.MOOR: terrain[tile.y][tile.x] = "F" if absi(x) % 5 == 0 else "g"
				_: terrain[tile.y][tile.x] = "g"
	for tile: Vector2i in shallows:
		if not TianxuMaps.CARDINAL.any(func(step: Vector2i) -> bool: return terrain[tile.y + step.y][tile.x + step.x] == "~"):
			terrain[tile.y][tile.x] = "g"
