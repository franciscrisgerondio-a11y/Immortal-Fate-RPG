class_name TownDirectoryMap
extends Control

signal building_selected(service: String)

var _map: MapDef
var _player_tile: Vector2i
var _pins: Dictionary[Vector2i, String] = {}
var _floor_cache: ImageTexture


func _ready() -> void:
	custom_minimum_size = Vector2(430, 430)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	gui_input.connect(_on_map_input)
	resized.connect(queue_redraw)


func present(map: MapDef, player_tile: Vector2i, pins: Dictionary[Vector2i, String]) -> void:
	_map = map
	_player_tile = player_tile
	_pins = pins
	var image := Image.create_empty(map.get_width(), map.get_height(), false, Image.FORMAT_RGB8)
	var colors: Dictionary = {
		"#": Color("#322d2c"), ":": Color("#a59b79"), "D": Color("#c6a36b"), "R": Color("#8b6bb3"),
		"~": Color("#3c6376"), "=": Color("#856749"), "l": Color("#984d40"), "g": Color("#566345"), "F": Color("#354b3e"),
	}
	for y: int in range(map.get_height()):
		for x: int in range(map.get_width()):
			image.set_pixel(x, y, colors.get(map.get_tile_char(Vector2i(x, y)), Color("#454f3b")))
	_floor_cache = ImageTexture.create_from_image(image)
	queue_redraw()


func _map_rect() -> Rect2:
	var yard: float = minf(size.x, size.y) - 24.0
	return Rect2((size - Vector2.ONE * yard) * 0.5, Vector2.ONE * yard)


func _center_for(tile: Vector2i, area: Rect2) -> Vector2:
	return area.position + (Vector2(tile) + Vector2.ONE * 0.5) * area.size / Vector2(_map.get_width(), _map.get_height())


func _draw() -> void:
	if _map == null or _floor_cache == null:
		return
	var area: Rect2 = _map_rect()
	draw_rect(Rect2(Vector2.ZERO, size), StoryUi.INK)
	draw_texture_rect(_floor_cache, area, false)
	draw_rect(area.grow(2.0), StoryUi.BRASS, false, 2.0)
	for tile: Vector2i in _pins:
		var point: Vector2 = _center_for(tile, area)
		draw_circle(point, 6.5, StoryUi.INK)
		draw_circle(point, 4.5, StoryUi.GOLD)
	if _map.is_in_bounds(_player_tile):
		var player: Vector2 = _center_for(_player_tile, area)
		draw_circle(player, 7.0, StoryUi.INK)
		draw_circle(player, 4.5, StoryUi.JADE)


func _on_map_input(event: InputEvent) -> void:
	if _map == null or not event is InputEventMouseButton or not event.pressed or event.button_index != MOUSE_BUTTON_LEFT:
		return
	var label_text: String = _pin_at(event.position)
	if not label_text.is_empty():
		building_selected.emit(label_text)
		accept_event()


func _get_tooltip(at_position: Vector2) -> String:
	if _map == null:
		return ""
	if _map.is_in_bounds(_player_tile) and at_position.distance_squared_to(_center_for(_player_tile, _map_rect())) < 64.0:
		return "You are here"
	return _pin_at(at_position)


func _pin_at(position: Vector2) -> String:
	var area: Rect2 = _map_rect()
	var closest: float = 15.0 * 15.0
	var label_text: String = ""
	for tile: Vector2i in _pins:
		var distance: float = position.distance_squared_to(_center_for(tile, area))
		if distance < closest:
			closest = distance
			label_text = _pins[tile]
	return label_text
