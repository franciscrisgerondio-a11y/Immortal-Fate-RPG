extends Node2D

const BRIDGE := GalehavenLayout.BRIDGE_START * 4 + Vector2i(2, 2)
const COURT := GalehavenLayout.GATE_ARRIVAL * 4 + Vector2i(2, 2)
const LANDMARKS := {
	"Central Teleportation Plaza": Rect2(27, 29, 11, 9),
	"South Ceremonial Gate": Rect2(GalehavenLayout.SOUTH_GATE),
	"South Bridge": Rect2(31, 60, 3, 4),
}
const GOLD := Color("#ffd788")
const CYAN := Color("#76f2ee")

var _map: MapDef
var _anchors: Dictionary[String, Rect2] = {}
var _show_anchors := false
var _walkthrough := false
var _progress := 0
var _hovered := ""


func _ready() -> void:
	z_index = MapView.OVERHEAD_DEPTH + 1
	hide()


func bind_map(map: MapDef) -> void:
	if _map == map:
		return
	_map = map
	_anchors.clear()
	_show_anchors = false
	_walkthrough = false
	_progress = 0
	_hovered = ""
	hide()
	if map == null:
		return
	for title: String in LANDMARKS:
		var bounds: Rect2 = LANDMARKS[title]
		_anchors[title] = Rect2(bounds.position * GalehavenLayout.LOCAL_SCALE, bounds.size * GalehavenLayout.LOCAL_SCALE)
	for building: Dictionary in map.landmarks:
		_anchors[building["source_name"]] = Rect2(building["lot"])


func set_anchors(enabled: bool) -> void:
	_show_anchors = enabled
	_refresh()


func set_walkthrough(enabled: bool, tile: Vector2i) -> void:
	_walkthrough = enabled
	_progress = 0
	track_tile(tile)
	_refresh()


func track_tile(tile: Vector2i) -> void:
	if not _walkthrough:
		return
	if _progress == 0 and tile.y >= BRIDGE.y and absi(tile.x - BRIDGE.x) <= 1:
		_progress = 1
	elif _progress == 1 and GalehavenLayout.SOUTH_GATE.has_point(tile / GalehavenLayout.LOCAL_SCALE):
		_progress = 2
	elif _progress == 2 and tile.y <= COURT.y and absi(tile.x - COURT.x) <= 1:
		_progress = 3


func status() -> String:
	if _walkthrough:
		return [
			"Go to the marked tile on the south bridge.",
			"Walk north through the middle of the gate.",
			"Keep north to the marked tile on the avenue.",
			"Walkthrough complete. You crossed beneath the gate.",
		][_progress]
	return _hovered if not _hovered.is_empty() else "Point at an outline to see its name."


func _refresh() -> void:
	visible = _show_anchors or _walkthrough
	queue_redraw()


func _process(_delta: float) -> void:
	if not visible or not _show_anchors:
		return
	_hovered = ""
	var pointer := get_local_mouse_position() / Config.TILE_SIZE
	var smallest := INF
	for title: String in _anchors:
		var bounds := _anchors[title]
		if bounds.has_point(pointer) and bounds.get_area() < smallest:
			smallest = bounds.get_area()
			_hovered = title


func _draw() -> void:
	if _show_anchors:
		for bounds: Rect2 in _anchors.values():
			draw_rect(Rect2(bounds.position * Config.TILE_SIZE, bounds.size * Config.TILE_SIZE),
				GOLD, false, 0.35)
	if _walkthrough:
		var start := (Vector2(BRIDGE) + Vector2(0.5, 0.5)) * Config.TILE_SIZE
		var finish := (Vector2(COURT) + Vector2(0.5, 0.5)) * Config.TILE_SIZE
		for y: int in range(COURT.y, BRIDGE.y + 1):
			var center := Vector2(start.x, (y + 0.5) * Config.TILE_SIZE)
			draw_circle(center, 0.9, CYAN)
		draw_arc(start, 4.0, 0.0, TAU, 24, CYAN, 0.65)
		draw_arc(finish, 4.0, 0.0, TAU, 24, CYAN, 0.65)
