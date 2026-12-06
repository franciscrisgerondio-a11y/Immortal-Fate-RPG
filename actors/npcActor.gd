class_name NpcActor
extends ActorBase

var npc_id: String = ""
var npc_name: String = ""
var role: String = ""
var is_trainer: bool = false
var is_tribulation_boss: bool = false
var flag_id: String = ""
var enemy_id: String = ""
var beast_roll: int = 0
var home_tile: Vector2i = Vector2i.ZERO
var dialogue_lines: Array[String] = []
var alert_label: Label = null


func _ready() -> void:
	super._ready()
	alert_label = Label.new()
	alert_label.text = "!"
	alert_label.position = Vector2(12, -20)
	alert_label.visible = false
	add_child(alert_label)


func configure(data: Dictionary, azure: bool = false) -> void:
	npc_id = str(data.get("id", ""))
	npc_name = str(data.get("name", "Cultivator"))
	role = str(data.get("role", ""))
	asset_id = str(data.get("asset_id", ""))
	match role:
		"world_notice":
			fallback_asset_id = "notice_board"
		"world_lantern":
			fallback_asset_id = "lantern_tower"
		_:
			fallback_asset_id = AssetRegistry.disciple_sprite(npc_id, role, azure)
	portrait = AssetRegistry.sprite_preview(asset_id if not asset_id.is_empty() else fallback_asset_id)
	is_trainer = bool(data.get("is_trainer", false))
	is_tribulation_boss = bool(data.get("is_tribulation_boss", false))
	flag_id = str(data.get("flag_id", ""))
	enemy_id = str(data.get("enemy_id", ""))
	beast_roll = int(data.get("beast_roll", 0))
	var raw_pos: Variant = data.get("pos", Vector2i.ZERO)
	if raw_pos is Vector2i:
		tile_pos = raw_pos
	var raw_facing: Variant = data.get("facing", Vector2i(0, 1))
	if raw_facing is Vector2i:
		facing_dir = raw_facing
	dialogue_lines = []
	var raw_dialogue: Variant = data.get("dialogue", [])
	if raw_dialogue is Array:
		for line: Variant in raw_dialogue:
			dialogue_lines.append(str(line))
	refresh_sprite_frames()
	home_tile = tile_pos
	place_at_tile(tile_pos)


func show_alert(show_it: bool) -> void:
	if alert_label != null:
		alert_label.visible = show_it
