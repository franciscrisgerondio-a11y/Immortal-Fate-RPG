class_name WillowfordWalk
extends Control

signal closed()

const MAP_SIZE := Vector2i(68, 42)
const START := Vector2i(22, 25)
const TOWN: String = "Willowford"
const TRAIL: String = "Reedbank Trail"

# The lower walls and posts occupy these footprints. Roofs and canopies sort
# by their ground contact so the grass behind them remains usable.
const BUILDINGS: Array = [
	["facade_inn", Vector2i(13, 22), 78.0, Rect2i(11, 21, 5, 2)],
	["building_wood", Vector2i(13, 32), 100.0, Rect2i(10, 31, 7, 2)],
	["facade_house", Vector2i(21, 32), 66.0, Rect2i(19, 31, 5, 2)],
	["facade_house", Vector2i(28, 31), 61.0, Rect2i(26, 30, 5, 2)],
	["building_lantern_shrine", Vector2i(22, 10), 34.0, Rect2i(21, 10, 3, 1)],
]
const SOUTH_WINDBREAK: Array[Vector2i] = [
	Vector2i(29, 35), Vector2i(32, 34), Vector2i(35, 34), Vector2i(38, 34),
	Vector2i(41, 34), Vector2i(44, 34), Vector2i(47, 35), Vector2i(50, 36),
]
const GROVES: Array[Vector2i] = [
	Vector2i(2, 12), Vector2i(5, 12), Vector2i(7, 12), Vector2i(28, 10), Vector2i(32, 9),
	Vector2i(35, 9), Vector2i(45, 13), Vector2i(48, 12), Vector2i(56, 10), Vector2i(59, 10),
	Vector2i(63, 19), Vector2i(65, 20), Vector2i(64, 28), Vector2i(63, 29),
	Vector2i(5, 28), Vector2i(6, 34), Vector2i(17, 34), Vector2i(24, 35),
	Vector2i(43, 31), Vector2i(46, 32), Vector2i(48, 32), Vector2i(51, 33),
	Vector2i(54, 35), Vector2i(56, 36), Vector2i(59, 37), Vector2i(65, 37),
]
const TOWNSFOLK: Array = [
	["fisherman", "Uncle Yun", Vector2i(15, 20), "The flood stripped the old piles. We rebuilt the span where the two banks are closest."],
	["inn_keeper", "Keeper Mei", Vector2i(14, 24), "Take the river road east. The lantern by the reeds marks the path up to the lookout."],
	["farmer", "Lin Qiao", Vector2i(29, 28), "The pines shelter our seed beds. We left the strip between the road and the river open for fishers."],
	["city_guard", "Warden Cai", Vector2i(57, 23), "Cross the narrow bridge and follow the north bank west. You can see both crossings from the ridge."],
]

@onready var landscape: Node2D = %Landscape
@onready var ground: TileMapLayer = %Landscape.get_node("Ground")
@onready var river: TileMapLayer = %Landscape.get_node("River")
@onready var cliffs: TileMapLayer = %Landscape.get_node("Cliffs")
@onready var decks: TileMapLayer = %Landscape.get_node("Decks")
@onready var foliage: TileMapLayer = %Landscape.get_node("Foliage")
@onready var props: Node2D = %Props
@onready var overhead: Node2D = %Overhead
@onready var player: PlayerActor = %Walker
@onready var camera: Camera2D = %Camera
@onready var _area_name: Label = %AreaName
@onready var _interact_hint: Label = %InteractHint
@onready var _dialogue: DialogueBox = %Dialogue
var _occupied: Dictionary[Vector2i, bool] = {}
var _signs: Dictionary[Vector2i, Array] = {}
var _residents: Dictionary[Vector2i, NpcActor] = {}


func _ready() -> void:
	theme = StoryUi.menu_theme()
	camera.limit_right = MAP_SIZE.x * Config.TILE_SIZE
	camera.limit_bottom = MAP_SIZE.y * Config.TILE_SIZE
	player.place_at_tile(START)
	player.turned.connect(func(_dir: Vector2i) -> void: _refresh_interact())
	player.step_finished.connect(func(_tile: Vector2i) -> void: _refresh_interact())
	%Town.area_entered.connect(func(_foot: Area2D) -> void: _area_name.text = TOWN)
	%Trail.area_entered.connect(func(_foot: Area2D) -> void: _area_name.text = TRAIL)
	%ExitWalk.pressed.connect(_close)
	%TouchControls.visible = DisplayServer.is_touchscreen_available()
	_dialogue.dialogue_finished.connect(_refresh_interact)
	_dress_map()
	_refresh_interact()


func _physics_process(_delta: float) -> void:
	var motion: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if motion != Vector2.ZERO:
		var axis: Vector2 = Vector2(0, motion.y) if absf(motion.y) >= absf(motion.x) else Vector2(motion.x, 0)
		request_step(Vector2i(axis.sign()))


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("menu"):
		if _dialogue.visible:
			_dialogue.cancel()
		else:
			_close()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("interact"):
		if _dialogue.visible:
			_dialogue.advance()
		elif not player.is_moving:
			_interact()
		get_viewport().set_input_as_handled()


func request_step(direction: Vector2i) -> bool:
	if player.is_moving or _dialogue.visible or absi(direction.x) + absi(direction.y) != 1:
		return false
	player.face_direction(direction, false)
	var target: Vector2i = player.tile_pos + direction
	if not can_walk(target):
		return false
	player.is_running = Input.is_action_pressed("run")
	player.step_to_tile(target, Config.RUN_STEP_SEC if player.is_running else Config.WALK_STEP_SEC)
	return true


func can_walk(tile: Vector2i) -> bool:
	if not Rect2i(Vector2i.ZERO, MAP_SIZE).has_point(tile) or _occupied.has(tile):
		return false
	var rock: TileData = cliffs.get_cell_tile_data(tile)
	if rock != null and rock.get_custom_data("blocked"):
		return false
	var brush: TileData = foliage.get_cell_tile_data(tile)
	if brush != null and brush.get_custom_data("blocked"):
		return false
	var water: TileData = river.get_cell_tile_data(tile)
	if water == null or not water.get_custom_data("blocked"):
		return true
	var deck: TileData = decks.get_cell_tile_data(tile)
	return deck != null and deck.get_custom_data("bridge")


func _close() -> void:
	if closed.get_connections().is_empty():
		get_tree().change_scene_to_file("res://scenes/main.tscn")
	else:
		closed.emit()


func _refresh_interact() -> void:
	var target: Vector2i = player.tile_pos + player.facing_dir
	_interact_hint.visible = not _dialogue.visible and (_signs.has(target) or _residents.has(target))


func _interact() -> void:
	var target: Vector2i = player.tile_pos + player.facing_dir
	if _residents.has(target):
		var resident: NpcActor = _residents[target]
		resident.face_direction(-player.facing_dir, false)
		_dialogue.start_dialogue(resident.dialogue_lines, resident.npc_name, "", resident.portrait)
	elif _signs.has(target):
		var sign_text: Array = _signs[target]
		_dialogue.start_dialogue([sign_text[1]], sign_text[0])
	_refresh_interact()


func _dress_map() -> void:
	for entry: Array in BUILDINGS:
		_prop(entry[0], entry[1], entry[2])
		var body: Rect2i = entry[3]
		for y: int in range(body.position.y, body.end.y):
			for x: int in range(body.position.x, body.end.x):
				_occupied[Vector2i(x, y)] = true
	for tile: Vector2i in SOUTH_WINDBREAK + GROVES:
		_prop("tree_pine", tile, 29.0)
		_occupied[tile] = true
	for x: int in range(1, 68, 2):
		_prop("tree_pine", Vector2i(x, 39 if x % 4 == 1 else 38), 38.0)
	for tile: Vector2i in [
		Vector2i(1, 12), Vector2i(1, 23), Vector2i(0, 26), Vector2i(1, 30), Vector2i(0, 34),
		Vector2i(67, 19), Vector2i(66, 22), Vector2i(67, 25), Vector2i(66, 28),
		Vector2i(4, 7), Vector2i(7, 7), Vector2i(12, 5), Vector2i(16, 5), Vector2i(21, 4),
		Vector2i(26, 4), Vector2i(31, 5), Vector2i(35, 5), Vector2i(39, 5),
		Vector2i(45, 4), Vector2i(47, 4), Vector2i(51, 4), Vector2i(57, 6), Vector2i(60, 6),
	]:
		_prop("tree_pine", tile, 35.0)
	for tile: Vector2i in [Vector2i(10, 32), Vector2i(16, 29), Vector2i(24, 32), Vector2i(33, 29), Vector2i(39, 23)]:
		if not _occupied.has(tile):
			_prop("tree_blossom", tile, 34.0)
			_occupied[tile] = true
	for tile: Vector2i in [Vector2i(8, 20), Vector2i(23, 21), Vector2i(29, 21), Vector2i(35, 21), Vector2i(42, 21), Vector2i(47, 19), Vector2i(59, 18)]:
		_prop("reeds", tile)
	for tile: Vector2i in [Vector2i(16, 20), Vector2i(20, 14), Vector2i(50, 20), Vector2i(54, 12)]:
		_prop("lantern_tower_lit", tile)
		_occupied[tile] = true
	for entry: Array in [
		["market_stall", Vector2i(8, 22)], ["well_courtyard", Vector2i(20, 28)],
		["crate_intact", Vector2i(12, 20)], ["crate_intact", Vector2i(10, 22)],
		["stone_stele", Vector2i(37, 8)], ["boulder", Vector2i(56, 27)],
	]:
		_prop(entry[0], entry[1])
		_occupied[entry[1]] = true
	_add_sign(Vector2i(30, 23), "River Road", "Willowford lies west. Follow the pines east to the Reedbank footbridge.")
	_add_sign(Vector2i(41, 8), "Flood Mark", "This stone once marked the height of the spring floods. Both bridges are visible below.")
	for family: Array in TOWNSFOLK:
		var resident := NpcActor.new()
		props.add_child(resident)
		resident.configure({"id": family[0], "asset_id": family[0], "name": family[1], "pos": family[2], "dialogue": [family[3]]})
		_residents[resident.tile_pos] = resident
		_occupied[resident.tile_pos] = true
	_add_bridge_rails(Rect2i(17, 14, 3, 7))
	_add_bridge_rails(Rect2i(51, 13, 4, 7))


func _add_sign(tile: Vector2i, title: String, content: String) -> void:
	_signs[tile] = [title, content]
	_occupied[tile] = true
	_prop("bamboo_signpost", tile)


func _prop(key: String, tile: Vector2i, width: float = 0.0) -> void:
	var spec: Array = OverworldArt.PROFILES[key]
	var atlas := AtlasTexture.new()
	atlas.atlas = AssetRegistry.get_texture("sprite_" + key)
	if atlas.atlas == null:
		return
	var crop: Rect2i = spec[0]
	atlas.region = crop
	atlas.filter_clip = true
	var sprite := Sprite2D.new()
	sprite.texture = atlas
	var contact: Vector2i = spec[1] - crop.position
	sprite.offset = Vector2(crop.size) * 0.5 - Vector2(contact)
	sprite.scale = Vector2.ONE * minf((width if width > 0.0 else float(spec[2])) / crop.size.x, 1.0)
	sprite.position = (Vector2(tile) + OverworldArt.CELL_CONTACT) * Config.TILE_SIZE
	props.add_child(sprite)


func _add_bridge_rails(deck: Rect2i) -> void:
	for x: int in [deck.position.x * Config.TILE_SIZE + 2, deck.end.x * Config.TILE_SIZE - 2]:
		var rail := Line2D.new()
		rail.default_color = Color("#4d392e")
		rail.width = 2.0
		rail.add_point(Vector2(x, deck.position.y * Config.TILE_SIZE + 3))
		rail.add_point(Vector2(x, deck.end.y * Config.TILE_SIZE - 3))
		overhead.add_child(rail)
