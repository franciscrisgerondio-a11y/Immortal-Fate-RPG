class_name MapBuilder
extends RefCounted


static func blank(size: Vector2i, tile: String) -> Array[PackedStringArray]:
	var grid: Array[PackedStringArray] = []
	for y: int in range(size.y):
		var row: PackedStringArray = []
		row.resize(size.x)
		row.fill(tile)
		grid.append(row)
	return grid


static func set_tile(grid: Array[PackedStringArray], position: Vector2i, tile: String) -> void:
	grid[position.y][position.x] = tile


static func fill_rect(grid: Array[PackedStringArray], rect: Rect2i, tile: String) -> void:
	for y: int in range(rect.position.y, rect.end.y):
		for x: int in range(rect.position.x, rect.end.x):
			set_tile(grid, Vector2i(x, y), tile)


static func outline_rect(grid: Array[PackedStringArray], rect: Rect2i, tile: String) -> void:
	var top_left: Vector2i = rect.position
	var bottom_right: Vector2i = rect.end - Vector2i.ONE
	for x: int in range(top_left.x, rect.end.x):
		set_tile(grid, Vector2i(x, top_left.y), tile)
		set_tile(grid, Vector2i(x, bottom_right.y), tile)
	for y: int in range(top_left.y + 1, bottom_right.y):
		set_tile(grid, Vector2i(top_left.x, y), tile)
		set_tile(grid, Vector2i(bottom_right.x, y), tile)


static func to_rows(grid: Array[PackedStringArray]) -> Array[String]:
	var rows: Array[String] = []
	for row: PackedStringArray in grid:
		rows.append("".join(row))
	return rows
