extends Node2D

const BRIDGE := Vector2i(32, 53)
const COURT := Vector2i(32, 41)
const SOURCE_SIZE := Vector2(1263, 1245)
const LANDMARKS := {
	"Northwest waterfall": Rect2(168, 0, 92, 195),
	"Waterfall basin": Rect2(171, 154, 105, 42),
	"Shrine court": Rect2(171, 312, 57, 61),
	"Training arena": Rect2(1004, 251, 142, 128),
	"Upper sect stairs": Rect2(573, 273, 113, 105),
	"Middle sect stairs": Rect2(574, 395, 111, 44),
	"Lower civic stairs": Rect2(573, 704, 112, 70),
	"Wind compass": Rect2(565, 489, 133, 134),
	"Market lotus pond": Rect2(157, 842, 160, 103),
	"Market pond willow": Rect2(244, 845, 68, 69),
	"Workshop lotus pond": Rect2(1082, 814, 117, 69),
	"South ceremonial gate": Rect2(428, 844, 405, 220),
	"South bridge deck": Rect2(558, 1001, 155, 244),
	"West bridge rail": Rect2(554, 1041, 31, 204),
	"East bridge rail": Rect2(686, 1041, 28, 204),
	"West river reach": Rect2(76, 1068, 481, 177),
	"East river reach": Rect2(712, 1068, 456, 177),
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
	var art := Rect2(map.exterior_art[0]["bounds"])
	for title: String in LANDMARKS:
		var source: Rect2 = LANDMARKS[title]
		_anchors[title] = Rect2(art.position + source.position * art.size / SOURCE_SIZE,
			source.size * art.size / SOURCE_SIZE)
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
	elif _progress == 1 and Rect2(_map.exterior_art[0]["roof"]).has_point(Vector2(tile) + Vector2(0.5, 0.5)):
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
