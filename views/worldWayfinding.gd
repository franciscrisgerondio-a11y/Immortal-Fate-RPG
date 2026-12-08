class_name WorldWayfinding
extends Control

const LABEL_RANGE_SQUARED: int = 169
const NO_TILE: Vector2i = Vector2i(-1, -1)

var entries: Array[Dictionary] = []
var hud_panels: Array[Control] = []
var target_tile: Vector2i = NO_TILE
var target_text: String = ""
var _target_is_object: bool = false
var _target_is_road: bool = false
var _world: Node2D
var _world_viewport: SubViewport
var _player_tile: Vector2i
var _player_screen: Vector2
var _view_frames: Transform2D
var _screen_scale: Vector2
var _hud_rects: Array[Rect2] = []


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	theme = StoryUi.menu_theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hide()


func bind_camera(world: Node2D, viewport: SubViewport) -> void:
	_world = world
	_world_viewport = viewport


func present(tile: Vector2i, label_text: String, is_object: bool = false, is_road: bool = false) -> void:
	target_tile = tile
	target_text = label_text
	_target_is_object = is_object
	_target_is_road = is_road
	queue_redraw()


func update_view(player: Vector2i) -> void:
	if not visible or not is_instance_valid(_world) or _world_viewport.size.x == 0:
		return
	var frames: Transform2D = _world.get_global_transform_with_canvas()
	var screen_scale: Vector2 = size / Vector2(_world_viewport.size)
	var hud_rects: Array[Rect2] = []
	for panel: Control in hud_panels:
		if panel.visible:
			hud_rects.append(panel.get_global_rect().grow(8))
	if _view_frames == frames and _screen_scale == screen_scale and _player_tile == player and _hud_rects == hud_rects:
		return
	_view_frames = frames
	_screen_scale = screen_scale
	_player_tile = player
	_player_screen = _project(player)
	_hud_rects = hud_rects
	queue_redraw()


func _project(tile: Vector2i, offset: Vector2 = Vector2.ZERO) -> Vector2:
	var point: Vector2 = (Vector2(tile) + OverworldArt.CELL_CONTACT) * Config.TILE_SIZE + offset
	return (_view_frames * point) * _screen_scale


func _draw() -> void:
	if size.x < 320.0 or _screen_scale == Vector2.ZERO:
		return
	var safe_area := Rect2(Vector2(102, 126), size - Vector2(204, 244))
	if not safe_area.has_area():
		return
	var font: Font = get_theme_default_font()
	var occupied: Array[Rect2] = _hud_rects.duplicate()
	var nearest: Dictionary[String, Vector2i] = {}
	for entry: Dictionary in entries:
		var group: String = entry.get("group", "")
		if group.is_empty():
			continue
		var tile: Vector2i = entry["tile"]
		if not nearest.has(group) or tile.distance_squared_to(_player_tile) < nearest[group].distance_squared_to(_player_tile):
			nearest[group] = tile
	var at_road: bool = _target_is_road and target_tile.distance_squared_to(_player_tile) <= 36
	if not target_text.is_empty() and not at_road:
		var offset := Vector2(0, -26 if _target_is_object else -7)
		var target: Vector2 = _project(target_tile, offset)
		var outside: bool = not safe_area.has_point(target)
		var marker: Vector2 = target.clamp(safe_area.position, safe_area.end)
		for panel: Rect2 in _hud_rects:
			if panel.grow(20).has_point(marker):
				marker.y = minf(safe_area.end.y, panel.end.y + 28.0)
				outside = true
		if outside:
			_draw_arrow(marker, (target - safe_area.get_center()).normalized())
		else:
			_draw_diamond(marker)
		var caption: String = target_text
		if outside:
			var gap: Vector2i = (target_tile - _player_tile).abs()
			caption += "  ·  %d tiles" % (gap.x + gap.y)
		var position: Vector2 = marker + Vector2(0, -26 if marker.y >= _player_screen.y else 27)
		var badge: Rect2 = _label_rect(font, caption, position, 21, 360.0)
		var actor := Rect2(_player_screen - Vector2(22, 72), Vector2(44, 72))
		if badge.intersects(actor):
			var side: float = -1.0 if marker.x < _player_screen.x else 1.0
			position.x = _player_screen.x + side * (badge.size.x * 0.5 + 30.0)
			badge = _label_rect(font, caption, position, 21, 360.0)
		if _overlaps(badge, occupied):
			badge = _label_rect(font, caption, marker + Vector2.DOWN * 28.0, 21, 360.0)
		_draw_label(font, caption, badge, StoryUi.GOLD, 21, true)
		occupied.append(badge.grow(3))
	for entry: Dictionary in entries:
		var tile: Vector2i = entry["tile"]
		if nearest.get(entry.get("group", ""), tile) != tile:
			continue
		if tile == target_tile or tile.distance_squared_to(_player_tile) > LABEL_RANGE_SQUARED:
			continue
		var point: Vector2 = _project(tile, Vector2(0, 5))
		if not safe_area.has_point(point):
			continue
		var caption: String = entry["label"]
		var plate: Rect2 = _label_rect(font, caption, point, 18, 232.0)
		if _overlaps(plate, occupied):
			continue
		_draw_label(font, caption, plate, StoryUi.PAPER, 18)
		occupied.append(plate.grow(3))


func _label_rect(font: Font, caption: String, point: Vector2, font_size: int, limit: float) -> Rect2:
	var width: float = minf(limit, font.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x + 16.0)
	var height: float = font.get_height(font_size) + 8.0
	var x: float = clampf(point.x - width * 0.5, 12.0, maxf(12.0, size.x - width - 12.0))
	return Rect2(Vector2(x, point.y - height * 0.5).floor(), Vector2(ceilf(width), ceilf(height)))


func _draw_label(font: Font, caption: String, plate: Rect2, ink: Color, font_size: int, active: bool = false) -> void:
	draw_rect(plate, Color("#12201fee"))
	draw_rect(plate, StoryUi.GOLD if active else Color("#716148"), false, 1.0)
	draw_string(font, plate.position + Vector2(8, 4 + font.get_ascent(font_size)), caption,
		HORIZONTAL_ALIGNMENT_CENTER, plate.size.x - 16.0, font_size, ink)


func _draw_diamond(center: Vector2) -> void:
	var points := PackedVector2Array([center + Vector2.UP * 13.0, center + Vector2.RIGHT * 10.0,
		center + Vector2.DOWN * 13.0, center + Vector2.LEFT * 10.0])
	draw_colored_polygon(points, StoryUi.GOLD)
	draw_line(center + Vector2.UP * 5.0, center + Vector2.DOWN * 2.0, StoryUi.INK, 2.0)
	draw_circle(center + Vector2.DOWN * 5.0, 1.25, StoryUi.INK)


func _draw_arrow(center: Vector2, direction: Vector2) -> void:
	var across := Vector2(-direction.y, direction.x)
	var points := PackedVector2Array([center + direction * 14.0, center - direction * 8.0 + across * 8.0,
		center - direction * 3.0, center - direction * 8.0 - across * 8.0])
	draw_colored_polygon(points, StoryUi.GOLD)


func _overlaps(plate: Rect2, occupied: Array[Rect2]) -> bool:
	for frame: Rect2 in occupied:
		if frame.intersects(plate):
			return true
	return false
