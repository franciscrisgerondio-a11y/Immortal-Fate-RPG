class_name PlayerProfile
extends Resource

signal stats_changed()
signal position_changed(map_id: String, tile_pos: Vector2i)
signal deck_changed()
signal bag_changed()
signal flags_changed()
signal time_changed(month: int, day: int, time_slot: int)
signal profile_loaded()

const STAGE_NAMES: Array[String] = ["Early", "Mid", "Late"]

var realm: int = 0:
	set(value):
		realm = clampi(value, 0, Config.REALM_COUNT - 1)
		stats_changed.emit()

var stage: int = 0:
	set(value):
		stage = clampi(value, 0, Config.STAGES_PER_REALM - 1)
		stats_changed.emit()

var xp: int = 0:
	set(value):
		xp = maxi(0, value)
		stats_changed.emit()

var stones: int = Config.STARTING_STONES:
	set(value):
		stones = maxi(0, value)
		stats_changed.emit()

var hp: int = 800:
	set(value):
		hp = clampi(value, 0, get_max_hp())
		stats_changed.emit()

var deck: Array[String] = []:
	set(value):
		deck = value.duplicate()
		deck_changed.emit()

var defeated_flags: Dictionary = {}:
	set(value):
		defeated_flags = value.duplicate()
		flags_changed.emit()

var picked_up_flags: Dictionary = {}:
	set(value):
		picked_up_flags = value.duplicate()
		flags_changed.emit()

var map_id: String = "hamlet":
	set(value):
		map_id = value
		position_changed.emit(map_id, tile_pos)

var tile_pos: Vector2i = Vector2i(9, 8):
	set(value):
		tile_pos = value
		position_changed.emit(map_id, tile_pos)

var bag: Dictionary = {}:
	set(value):
		bag = value.duplicate()
		bag_changed.emit()

var bottleneck: bool = false:
	set(value):
		bottleneck = value
		stats_changed.emit()

var breakthrough_fail_count: int = 0:
	set(value):
		breakthrough_fail_count = maxi(0, value)
		stats_changed.emit()

var month: int = 1:
	set(value):
		month = maxi(1, value)
		time_changed.emit(month, day, time_slot)

var day: int = 1:
	set(value):
		day = clampi(value, 1, Config.DAYS_PER_MONTH)
		time_changed.emit(month, day, time_slot)

var time_slot: int = 0:
	set(value):
		time_slot = clampi(value, 0, Config.SLOTS_PER_DAY - 1)
		time_changed.emit(month, day, time_slot)

var total_days: int = 1
var respawn_map_id: String = "hamlet"
var respawn_tile_pos: Vector2i = Vector2i(5, 5)
var tribulation_cooldown_until_day: int = 0


func get_stage_index() -> int:
	return realm * Config.STAGES_PER_REALM + stage + 1


func get_base_b() -> float:
	var k: int = get_stage_index()
	return Config.STAT_BASE_COEFF * pow(Config.STAT_STAGE_EXP, float(k - 1))


func get_max_hp() -> int:
	return maxi(1, int(round(Config.STAT_HP_MULT * get_base_b() * Config.DEFAULT_SHARE_A)))


func get_atk() -> int:
	return maxi(1, int(round(Config.STAT_ATK_MULT * get_base_b() * Config.DEFAULT_SHARE_B)))


func get_def() -> int:
	return maxi(0, int(round(Config.STAT_DEF_MULT * get_base_b() * Config.DEFAULT_SHARE_C)))


func get_qi_regen() -> int:
	return Config.QI_REGEN_BASE + int(floor(Config.QI_REGEN_D_SCALE * (Config.DEFAULT_SHARE_D - Config.QI_REGEN_D_BASE) + 0.5))


func get_max_qi() -> int:
	return Config.MAX_QI_BASE + (realm + 1)


func get_stage_max_xp() -> int:
	var k: int = get_stage_index()
	return int(round(float(Config.BASE_STAGE_XP) * pow(Config.STAGE_XP_GROWTH, float(k - 1))))


func get_stage_label() -> String:
	return STAGE_NAMES[stage]


func set_defeated(flag_id: String, value: bool = true) -> void:
	var next_flags: Dictionary = defeated_flags.duplicate()
	next_flags[flag_id] = value
	defeated_flags = next_flags


func is_defeated(flag_id: String) -> bool:
	return bool(defeated_flags.get(flag_id, false))


func set_picked_up(flag_id: String, value: bool = true) -> void:
	var next_flags: Dictionary = picked_up_flags.duplicate()
	next_flags[flag_id] = value
	picked_up_flags = next_flags


func is_picked_up(flag_id: String) -> bool:
	return bool(picked_up_flags.get(flag_id, false))


func add_item(item_id: String, count: int) -> void:
	var next_bag: Dictionary = bag.duplicate()
	var current: int = int(next_bag.get(item_id, 0))
	var updated: int = current + count
	if updated <= 0:
		next_bag.erase(item_id)
	else:
		next_bag[item_id] = updated
	bag = next_bag


func get_item_count(item_id: String) -> int:
	return int(bag.get(item_id, 0))


func create_default() -> void:
	realm = 0
	stage = 0
	xp = 0
	stones = Config.STARTING_STONES
	hp = get_max_hp()
	deck = [
		"sword_a1",
		"sword_a1",
		"sword_a2",
		"sword_a2",
		"sword_a3",
		"sword_m",
		"universal_qi_shield",
		"universal_qi_shield",
	]
	defeated_flags = {}
	picked_up_flags = {}
	map_id = "hamlet"
	tile_pos = Vector2i(9, 8)
	bag = {"stage_pill": Config.STARTING_PILLS}
	bottleneck = false
	breakthrough_fail_count = 0
	month = 1
	day = 1
	time_slot = 0
	total_days = 1
	respawn_map_id = "hamlet"
	respawn_tile_pos = Vector2i(5, 5)
	tribulation_cooldown_until_day = 0


func to_dict() -> Dictionary:
	return {
		"version": Config.SAVE_VERSION,
		"realm": realm,
		"stage": stage,
		"xp": xp,
		"stones": stones,
		"hp": hp,
		"deck": deck.duplicate(),
		"defeated_flags": defeated_flags.duplicate(),
		"picked_up_flags": picked_up_flags.duplicate(),
		"map_id": map_id,
		"tile_pos": {"x": tile_pos.x, "y": tile_pos.y},
		"bag": bag.duplicate(),
		"bottleneck": bottleneck,
		"breakthrough_fail_count": breakthrough_fail_count,
		"month": month,
		"day": day,
		"time_slot": time_slot,
		"total_days": total_days,
		"respawn_map_id": respawn_map_id,
		"respawn_tile_pos": {"x": respawn_tile_pos.x, "y": respawn_tile_pos.y},
		"tribulation_cooldown_until_day": tribulation_cooldown_until_day,
	}


func from_dict(data: Dictionary) -> void:
	realm = int(data.get("realm", 0))
	stage = int(data.get("stage", 0))
	xp = int(data.get("xp", 0))
	stones = int(data.get("stones", Config.STARTING_STONES))
	hp = int(data.get("hp", get_max_hp()))
	var loaded_deck: Array[String] = []
	var raw_deck: Variant = data.get("deck", [])
	if raw_deck is Array:
		for entry: Variant in raw_deck:
			loaded_deck.append(str(entry))
	deck = loaded_deck
	var raw_defeated: Variant = data.get("defeated_flags", {})
	defeated_flags = raw_defeated.duplicate() if raw_defeated is Dictionary else {}
	var raw_picked: Variant = data.get("picked_up_flags", {})
	picked_up_flags = raw_picked.duplicate() if raw_picked is Dictionary else {}
	map_id = str(data.get("map_id", "hamlet"))
	var raw_pos: Variant = data.get("tile_pos", {"x": 9, "y": 8})
	if raw_pos is Dictionary:
		tile_pos = Vector2i(int(raw_pos.get("x", 9)), int(raw_pos.get("y", 8)))
	var raw_bag: Variant = data.get("bag", {})
	bag = raw_bag.duplicate() if raw_bag is Dictionary else {}
	bottleneck = bool(data.get("bottleneck", false))
	breakthrough_fail_count = int(data.get("breakthrough_fail_count", 0))
	month = int(data.get("month", 1))
	day = int(data.get("day", 1))
	time_slot = int(data.get("time_slot", 0))
	total_days = int(data.get("total_days", 1))
	respawn_map_id = str(data.get("respawn_map_id", "hamlet"))
	var raw_respawn: Variant = data.get("respawn_tile_pos", {"x": 5, "y": 5})
	if raw_respawn is Dictionary:
		respawn_tile_pos = Vector2i(int(raw_respawn.get("x", 5)), int(raw_respawn.get("y", 5)))
	tribulation_cooldown_until_day = int(data.get("tribulation_cooldown_until_day", 0))
	profile_loaded.emit()
