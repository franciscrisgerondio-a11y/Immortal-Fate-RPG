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
const RADII: Array[Vector2i] = [Vector2i(9, 6), Vector2i(11, 5), Vector2i(7, 5),
	Vector2i(8, 5), Vector2i(8, 5), Vector2i(11, 6)]
const NATURAL_FLOOR: String = ".gF"


static func compose(school: String, terrain: Array[PackedStringArray], placements: Array) -> void:
	var protected: Dictionary = {}
	for placement: Dictionary in placements:
		var tile: Vector2i = FixedMapAdapter.point(placement["tile"])
		for y: int in range(tile.y - 2, tile.y + 3):
			for x: int in range(tile.x - 2, tile.x + 3):
				protected[Vector2i(x, y)] = true
	for site: Array in SITES[school]:
		_shape_site(terrain, Vector2i(site[1], site[2]), site[0], protected)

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


static func _shape_site(terrain: Array[PackedStringArray], center: Vector2i, form: int, protected: Dictionary) -> void:
	var radius: Vector2i = RADII[form]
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
