class_name RockRelief
extends RefCounted

const REACH: int = 5


static func heights(map: MapDef) -> PackedByteArray:
	# Two passes measure how far each rock tile sits from walkable ground or water.
	# Padding includes real neighbors in a streamed window so the same cliff joins at every camera seam.
	var width: int = map.get_width() + REACH * 2
	var height: int = map.get_height() + REACH * 2
	var distance := PackedByteArray()
	distance.resize(width * height)
	for y: int in height:
		for x: int in width:
			var index: int = y * width + x
			var tile := Vector2i(x - REACH, y - REACH)
			if map.get_terrain_char(tile) != "#":
				continue
			var step: int = REACH
			if x > 0:
				step = mini(step, distance[index - 1] + 1)
			if y > 0:
				step = mini(step, distance[index - width] + 1)
			distance[index] = step
	for y: int in range(height - 1, -1, -1):
		for x: int in range(width - 1, -1, -1):
			var index: int = y * width + x
			var step: int = distance[index]
			if x < width - 1:
				step = mini(step, distance[index + 1] + 1)
			if y < height - 1:
				step = mini(step, distance[index + width] + 1)
			distance[index] = step
	return distance


static func height_at(heights_with_fringe: PackedByteArray, map_width: int, tile: Vector2i) -> int:
	var index: int = (tile.y + REACH) * (map_width + REACH * 2) + tile.x + REACH
	var distance: int = heights_with_fringe[index]
	if distance == 0:
		return 0
	if distance == REACH:
		return 3
	return 2 if distance >= 3 else 1
