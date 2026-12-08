class_name NpcActor
extends ActorBase

const SERVICE_ART: Dictionary = {
	"world_guard": "city_guard", "world_duelist": "mentor", "campaign_village": "village_task_giver",
	"campaign_shop": "general_shop_merchant", "campaign_rest": "inn_keeper",
	"campaign_instructor": "mentor", "campaign_meditation": "village_elder",
	"campaign_altar": "village_elder", "campaign_sparring": "city_guard",
	"shopkeeper": "general_shop_merchant", "innkeeper": "su_lanqing",
}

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
var _alert_sprite: Sprite2D


func _ready() -> void:
	super._ready()
	alert_label = Label.new()
	alert_label.text = "!"
	alert_label.position = Vector2(4, -35)
	alert_label.visible = false
	add_child(alert_label)
	_alert_sprite = Sprite2D.new()
	_alert_sprite.position = Vector2(0.0, -35.0)
	_alert_sprite.hide()
	add_child(_alert_sprite)


func configure(data: Dictionary) -> void:
	npc_id = str(data.get("id", ""))
	npc_name = TianxuCast.rename_legacy(str(data.get("name", "Cultivator")))
	role = str(data.get("role", ""))
	var alert_id: String = "beast" if role.begins_with("maw_") else "duelist"
	_alert_sprite.texture = AssetRegistry.get_texture("sprite_marker_" + alert_id + "_alert")
	if _alert_sprite.texture != null:
		_alert_sprite.scale = Vector2.ONE * (14.0 / _alert_sprite.texture.get_size().x)
	var named_art: String = TianxuCast.asset_for_name(npc_name)
	asset_id = str(data.get("asset_id", named_art))
	var resident: String = AssetRegistry.resident_sprite(int(data.get("portrait_serial", npc_id.hash())))
	fallback_asset_id = SERVICE_ART.get(role, resident)
	portrait = AssetRegistry.sprite_preview(asset_id)
	if portrait == null:
		portrait = AssetRegistry.sprite_preview(fallback_asset_id)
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
			dialogue_lines.append(TianxuCast.rename_legacy(str(line)))
	refresh_sprite_frames()
	home_tile = tile_pos
	place_at_tile(tile_pos)


func show_alert(show_it: bool) -> void:
	if alert_label != null:
		_alert_sprite.visible = show_it and _alert_sprite.texture != null
		alert_label.visible = show_it and _alert_sprite.texture == null
