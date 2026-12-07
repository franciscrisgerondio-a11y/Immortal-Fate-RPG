class_name TianxuAtlas
extends Control

signal dominion_selected(school: String)

const MARGIN: float = 16.0
const INK: Color = Color("#ecddbd")
const MUTED: Color = Color("#a1afaf")
const GOLD: Color = Color("#ffd48e")

var world: TianxuMaps
var visited: Dictionary
var selected: String
var player_tile: Vector2i


func _ready() -> void:
	custom_minimum_size = Vector2(720, 480)
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	resized.connect(queue_redraw)


func _map_rect() -> Rect2:
	return Rect2(Vector2.ONE * MARGIN, size - Vector2.ONE * MARGIN * 2.0)


func _screen_point(tile: Vector2) -> Vector2:
	var area: Rect2 = _map_rect()
	return area.position + area.size * tile / Vector2(TianxuMaps.WORLD_SIZE)


func _draw() -> void:
	if world == null:
		return
	draw_rect(Rect2(Vector2.ZERO, size), Color("#171f28"))
	var font: Font = get_theme_default_font()
	for school: String in TianxuWorld.GRID:
		var origin: Vector2i = TianxuMaps._origin(TianxuWorld.GRID.find(school))
		var top: Vector2 = _screen_point(Vector2(origin))
		var bottom: Vector2 = _screen_point(Vector2(origin + Vector2i.ONE * TianxuMaps.REGION_SIZE))
		var region: Rect2 = Rect2(top + Vector2.ONE * 2.0, bottom - top - Vector2.ONE * 4.0)
		var pigment: Color = Color(TianxuMaps.BIOMES[school][1])
		var active: bool = school == selected
		draw_rect(region, pigment.lerp(Color("#192a32"), 0.42 if active else 0.75))
		draw_rect(region, GOLD if active else pigment.darkened(0.25), false, 2.0)
		draw_string(font, region.position + Vector2(12, 29), school.capitalize(),
			HORIZONTAL_ALIGNMENT_LEFT, -1, 24, INK if active else MUTED)
	for pass_data: Dictionary in world.passes.values():
		var position: Vector2 = _screen_point((Vector2(pass_data["a"]) + Vector2(pass_data["b"])) * 0.5)
		var crossing: Vector2 = Vector2(Vector2i(pass_data["b"] - pass_data["a"]).sign()) * 12.0
		draw_line(position - crossing, position + crossing, Color("#d2bd94"), 4.0)
		draw_circle(position, 3.0, Color("#182128"))
	for id: String in world.anchors:
		var point: Vector2 = _screen_point(Vector2(world.anchors[id]))
		var light: Color = INK if visited.has(id) else Color("#899493")
		if id.ends_with("_city"):
			draw_rect(Rect2(point - Vector2(6, 6), Vector2(12, 12)), light)
		else:
			draw_circle(point, 4.5, light)
	if Rect2i(Vector2i.ZERO, TianxuMaps.WORLD_SIZE).has_point(player_tile):
		var player: Vector2 = _screen_point(Vector2(player_tile))
		draw_arc(player, 11.0, 0.0, TAU, 24, GOLD, 3.0, true)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var area: Rect2 = _map_rect()
		if area.has_point(event.position):
			var tile: Vector2i = Vector2i((event.position - area.position) * Vector2(TianxuMaps.WORLD_SIZE) / area.size)
			dominion_selected.emit(TianxuMaps.dominion_at(tile))
			accept_event()
