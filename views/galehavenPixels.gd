class_name GalehavenPixels
extends Node2D
## All artwork here is assembled from integer-coordinate pixel spans.
const GRASS := Color("#627b42")
const LEAF_DARK := Color("#354f33")
const LEAF := Color("#7f9849")
const LEAF_LIGHT := Color("#a8b85d")
const PAVING := Color("#ded0ad")
const MORTAR := Color("#bdae90")
const STONE := Color("#a29982")
const STONE_LIGHT := Color("#d5c8a7")
const STONE_DARK := Color("#695f50")
const WOOD := Color("#765035")
const GOLD := Color("#bc944e")
const WATER := Color("#337c83")

var rows: PackedStringArray
var art_offset: Vector2i
var sites: Array[Dictionary]
var pass_name: String
var form: Dictionary


static func mount(layer: Dictionary, ground: Node2D, world: Node2D, overhead: Node2D) -> void:
	var origin := Vector2((layer["bounds"].position + layer["art_offset"]) * Config.TILE_SIZE)
	var floor_node := GalehavenPixels.new()
	floor_node.pass_name = "ground"
	floor_node.rows = layer["streets"]
	floor_node.art_offset = layer["art_offset"]
	floor_node.sites = layer["sites"]
	floor_node.position = origin
	ground.add_child(floor_node)
	for block: Dictionary in layer["sites"]:
		var base := GalehavenPixels.new()
		base.form = block
		base.pass_name = "base"
		base.position = origin + Vector2(block["feet"])
		world.add_child(base)
		var roof := GalehavenPixels.new()
		roof.form = block
		roof.pass_name = "roof"
		roof.position = base.position
		overhead.add_child(roof)


func _draw() -> void:
	match pass_name:
		"ground": draw_ground()
		"base": draw_structure(false)
		"roof": draw_structure(true)


func span(x: int, y: int, w: int, h: int, color: Color) -> void:
	draw_rect(Rect2(x, y, w, h), color)


func draw_ground() -> void:
	span(0, -art_offset.y * 16, 1024, rows.size() * 16, GRASS)
	for y: int in range(1, 768, 5):
		for x: int in range(1, 1024, 7):
			var n := posmod(hash(Vector2i(x, y)), 19)
			if n < 5:
				span(x, y, n + 1, 1, LEAF if n % 2 == 0 else LEAF_DARK)
	for y: int in range(440, 768):
		var left := 1024
		if y >= 657:
			left = 0
		elif y >= 495:
			left = 1010 - mini((y - 495) * 2, 244)
		if left == 1024:
			continue
		span(left, y, 1024 - left, 1, WATER.lightened(float(y % 9) * 0.005))
		if y % 7 == 0:
			for x: int in range(left + 3 + y % 17, 1015, 29):
				span(x, y, 6 + (x + y) % 9, 1, Color("#64aea8"))
	for row in rows.size():
		for col in rows[row].length():
			var tile := Vector2i(col, row) - art_offset
			if is_paved(tile):
				pave(tile)
	var plaza := Vector2(GalehavenLayout.PLAZA - GalehavenReference.ART_BOUNDS.position) * 16 + Vector2(8, 8)
	for radius: int in [47, 43, 36, 32, 23, 18]:
		draw_circle(plaza, radius, STONE_DARK if radius % 2 != 0 else PAVING, false, 2.0)
	span(int(plaza.x) - 13, int(plaza.y) - 13, 26, 26, Color("#60a58e"))
	draw_wall(34, 37, 462, false)
	draw_wall(551, 37, 439, false)
	draw_wall(34, 654, 449, false)
	draw_wall(548, 654, 442, false)
	draw_wall(34, 44, 318, true)
	draw_wall(34, 400, 257, true)
	draw_wall(980, 44, 310, true)
	draw_wall(980, 400, 254, true)
	draw_landmarks()
	for row: int in range(1, 47):
		for col: int in range(1, 63):
			var tile := Vector2i(col, row)
			var n := posmod(hash(tile), 31)
			if rows[row + art_offset.y][col] != "#" or n > 6 or is_water(tile):
				continue
			var p := tile * 16 + Vector2i(n, n % 4)
			if near_building(p):
				continue
			if col < 12 and row >= 12 and row < 23 and n < 4:
				rock(p)
			else:
				tree(p, n == 5)


func draw_landmarks() -> void:
	# Crop rows, stone terraces and docks trace the reference districts.
	for bed: Vector2i in [Vector2i(802, 204), Vector2i(842, 204), Vector2i(890, 200)]:
		span(bed.x, bed.y, 29, 22, WOOD)
		for y: int in range(bed.y + 3, bed.y + 21, 5):
			span(bed.x + 2, y, 25, 2, LEAF)
			for x: int in range(bed.x + 3, bed.x + 27, 5):
				span(x, y - 1, 2, 2, LEAF_LIGHT)
	for step: Vector2i in [Vector2i(106, 230), Vector2i(143, 257), Vector2i(166, 277),
			Vector2i(108, 294), Vector2i(137, 310), Vector2i(159, 335)]:
		for dy: int in range(0, 12, 3):
			span(step.x, step.y + dy, 13, 2, STONE_LIGHT)
			span(step.x, step.y + dy + 2, 13, 1, STONE_DARK)
	# Flying boat made from stepped timber, mast and canvas blocks.
	for y: int in range(0, 12):
		span(851 + y, 522 + y, 72 - y * 2, 1, WOOD)
	span(850, 520, 74, 3, GOLD)
	span(878, 488, 2, 33, STONE_DARK)
	for y: int in range(0, 25):
		span(881, 490 + y, 22 - absi(y - 15) / 2, 1, STONE_LIGHT)
	span(875, 515, 14, 2, GOLD)


func is_paved(tile: Vector2i) -> bool:
	var cell := tile + art_offset
	return cell.y >= 0 and cell.y < rows.size() and cell.x >= 0 and cell.x < rows[cell.y].length() \
		and rows[cell.y][cell.x] in [":", "g", "D", "R", "=", "O"]


func is_water(tile: Vector2i) -> bool:
	return (tile.y >= 42 and tile.y < 48) or (tile.y >= 31 and tile.y < 42
		and tile.x * 16 >= 1010 - mini((tile.y * 16 - 495) * 2, 244))


func pave(tile: Vector2i) -> void:
	var p := tile * 16
	var water := is_water(tile)
	var edge := Color("#87ab9e") if water else MORTAR
	var top := Color("#c4dac3") if water else PAVING
	span(p.x, p.y, 16, 16, edge)
	var left := 0 if is_paved(tile + Vector2i.LEFT) else 2
	var upper := 0 if is_paved(tile + Vector2i.UP) else 2
	var right := 0 if is_paved(tile + Vector2i.RIGHT) else 2
	var lower := 0 if is_paved(tile + Vector2i.DOWN) else 2
	span(p.x + left, p.y + upper, 16 - left - right, 16 - upper - lower, top)
	span(p.x + 2, p.y + 7, 12, 1, edge.lightened(0.12))
	span(p.x + (10 if tile.y % 2 == 0 else 5), p.y + 2, 1, 5, edge.lightened(0.12))
	span(p.x + (5 if tile.y % 2 == 0 else 10), p.y + 8, 1, 6, edge.lightened(0.12))


func near_building(pixel: Vector2i) -> bool:
	for site: Dictionary in sites:
		var anchor: Vector2i = site["feet"]
		var width: int = site["width"]
		if absi(anchor.x - pixel.x) <= width / 2 + 4 and pixel.y >= anchor.y - 39 and pixel.y <= anchor.y + 3:
			return true
	return false


func draw_wall(x: int, y: int, length: int, vertical: bool) -> void:
	if vertical:
		span(x, y, 11, length, STONE_DARK)
		span(x + 2, y, 6, length, STONE)
		for at: int in range(y, y + length, 12):
			span(x + 1, at, 9, 3, STONE_LIGHT)
	else:
		span(x, y, length, 14, STONE_DARK)
		span(x, y + 2, length, 9, STONE)
		for at: int in range(x, x + length, 12):
			span(at, y, mini(9, x + length - at), 4, STONE_LIGHT)
			span(at, y + 8, 1, 4, STONE_DARK)


func rock(p: Vector2i) -> void:
	span(p.x - 9, p.y - 14, 16, 15, STONE_DARK)
	span(p.x - 12, p.y - 7, 26, 9, STONE_DARK)
	span(p.x - 7, p.y - 15, 11, 11, STONE)
	span(p.x - 5, p.y - 16, 6, 5, STONE_LIGHT)
	span(p.x + 4, p.y - 9, 8, 7, STONE)


func tree(p: Vector2i, blossom: bool) -> void:
	span(p.x - 4, p.y, 10, 3, LEAF_DARK)
	span(p.x - 1, p.y - 7, 3, 9, WOOD)
	var crown := Color("#a76f89") if blossom else LEAF_DARK
	var top := Color("#dfa2b5") if blossom else LEAF
	var light := Color("#f3c8c7") if blossom else LEAF_LIGHT
	span(p.x - 7, p.y - 14, 15, 12, crown)
	span(p.x - 10, p.y - 11, 21, 6, crown)
	span(p.x - 6, p.y - 16, 11, 10, top)
	span(p.x - 4, p.y - 16, 7, 3, light)
	span(p.x - 9, p.y - 11, 5, 3, top)
	span(p.x + 3, p.y - 11, 5, 3, top)


func draw_structure(roof: bool) -> void:
	var width: int = form["width"]
	var style: String = form["style"]
	var x := -width / 2
	var tall := style == "tower"
	var gate := style == "gate"
	var roof_y := -35 if tall else -26
	var green := Color("#476960") if style != "market" else Color("#687052")
	if roof:
		if style == "open":
			return
		roof_span(x, roof_y, width, green)
		if tall:
			roof_span(x + 5, roof_y - 13, width - 10, green)
		return
	if style == "open":
		span(x, -14, width, 15, STONE_DARK)
		span(x + 2, -12, width - 4, 12, STONE_LIGHT)
		for at: int in range(x + 6, x + width - 4, 8):
			span(at, -10, 4, 7, Color("#6c975e"))
		return
	if not gate:
		span(x + 2, -4, width - 4, 5, STONE_DARK)
		span(x + 4, -6, width - 8, 4, STONE_LIGHT)
		span(x + 5, roof_y + 9, width - 10, -roof_y - 14, Color("#bc905b"))
		span(-6, -19, 12, 14, WOOD)
		span(-4, -17, 8, 12, Color("#3f3931"))
		span(3, -12, 1, 1, GOLD)
		for at: int in range(x + 7, -7, 9):
			span(at, -16, 5, 7, WOOD)
			span(-at - 5, -16, 5, 7, WOOD)
			span(at + 1, -15, 3, 4, GOLD)
			span(-at - 4, -15, 3, 4, GOLD)
	var pier := 8 if gate else 3
	for at: int in [x + 3, -x - pier - 3]:
		span(at - 1, -4, pier + 2, 4, STONE_LIGHT)
		span(at, roof_y + 9, pier, -roof_y - 13, WOOD)
		span(at + 1, roof_y + 10, 1, -roof_y - 15, GOLD)


func roof_span(x: int, y: int, width: int, color: Color) -> void:
	span(x + 9, y, width - 18, 2, GOLD)
	span(x + 8, y + 2, width - 16, 3, color.lightened(0.18))
	span(x + 5, y + 5, width - 10, 4, color)
	span(x + 2, y + 9, width - 4, 3, color.darkened(0.12))
	for at: int in range(x + 9, x + width - 8, 4):
		span(at, y + 3, 1, 9, color.lightened(0.12))
	span(x, y + 12, width, 2, Color("#283f39"))
	span(x, y + 10, 3, 2, GOLD)
	span(x + width - 3, y + 10, 3, 2, GOLD)
