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

var main_school: String = "sword"
var schools: Array[String] = ["sword"]
var stat_preset: String = "Balanced"
var collection: Dictionary = {}
var upgrades: Dictionary = {}
var path_bonus: float = 0.0
var next_gate_choice: String = ""
var realm_choices: Dictionary = {}
var gate_victories: int = 0
var given_name: String = TianxuCast.DEFAULT_PLAYER_NAME
var appearance: int = 0
var campaign: Dictionary = {}
var cooldown_card: String = ""
var last_respec_realm: int = -1
var core_qi_bonus: int = 0
var ending: String = ""
var meditations_today: int = 0
var total_days: int = 1
var respawn_map_id: String = "inn"
var respawn_tile_pos: Vector2i = Config.INTERIOR_DOOR_SPAWN
var tribulation_cooldown_until_day: int = 0


func is_campaign() -> bool:
	return not campaign.is_empty()


func get_stage_index() -> int:
	if is_campaign() and bool(campaign.get("sovereign", false)):
		return 28
	return realm * Config.STAGES_PER_REALM + stage + 1


func get_base_b() -> float:
	var k: int = get_stage_index()
	return Config.STAT_BASE_COEFF * pow(Config.STAT_STAGE_EXP, float(k - 1))


func get_max_hp() -> int:
	return maxi(1, int(round(Config.STAT_HP_MULT * get_base_b() * _share(0) * (1.0 + path_bonus + _void_bonus("HP")) * _heartmark_stats())))


func get_atk() -> int:
	return maxi(1, int(round(Config.STAT_ATK_MULT * get_base_b() * _share(1) * (1.0 + path_bonus + _void_bonus("ATK")) * _heartmark_stats())))


func get_def() -> int:
	return maxi(0, int(round(Config.STAT_DEF_MULT * get_base_b() * _share(2) * (1.0 + path_bonus + _void_bonus("DEF")) * _heartmark_stats())))


func get_qi_regen() -> int:
	return Config.QI_REGEN_BASE + int(floor(Config.QI_REGEN_D_SCALE * (_share(3) - Config.QI_REGEN_D_BASE) + 0.5))


func get_max_qi() -> int:
	return mini(Config.MAX_QI_CAP, Config.MAX_QI_BASE + realm + 1 + core_qi_bonus)


func _heartmark_stats() -> float:
	return 1.03 if is_campaign() else 1.0


func get_stage_max_xp() -> int:
	if is_campaign():
		return roundi(1200.0 * pow(1.22, get_stage_index() - 1))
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
	main_school = "sword"
	schools = ["sword"]
	stat_preset = "Balanced"
	path_bonus = 0.0
	next_gate_choice = ""
	realm_choices = {}
	gate_victories = 0
	given_name = TianxuCast.DEFAULT_PLAYER_NAME
	appearance = 0
	campaign = {}
	cooldown_card = ""
	last_respec_realm = -1
	core_qi_bonus = 0
	ending = ""
	meditations_today = 0
	upgrades = {}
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
	initialize_collection()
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
	respawn_map_id = "inn"
	respawn_tile_pos = Config.INTERIOR_DOOR_SPAWN
	tribulation_cooldown_until_day = 0


func _void_bonus(stat: String) -> float:
	var void_path: String = str(realm_choices.get("7", ""))
	return 0.08 if stat in void_path.split(" + ") else 0.0


func _share(index: int) -> float:
	match stat_preset:
		"Vanguard":
			return [0.25, 0.35, 0.20, 0.20][index]
		"Guardian":
			return [0.35, 0.20, 0.25, 0.20][index]
		"Mystic":
			return [0.20, 0.25, 0.20, 0.35][index]
	return 0.25


func initialize_collection() -> void:
	collection = {"universal_qi_shield": 2}
	for slot: String in ["a1", "a2", "a3", "m"]:
		collection[main_school + "_" + slot] = 2


func learn_copy(id: String) -> bool:
	var copies: int = int(collection.get(id, 0))
	if copies >= Config.MAX_OWNED_COPIES:
		return false
	collection[id] = copies + 1
	return true


func upgrade_card(id: String) -> bool:
	var level: int = int(upgrades.get(id, 0))
	var price: int = (level + 1) * Config.UPGRADE_STONE_PER_LEVEL
	if level >= Config.MAX_UPGRADE_LEVEL or int(collection.get(id, 0)) < Config.MAX_OWNED_COPIES or stones < price:
		return false
	collection[id] = int(collection[id]) - 1
	stones -= price
	upgrades[id] = level + 1
	return true


func to_dict() -> Dictionary:
	return {
		"version": Config.SAVE_VERSION,
		"main_school": main_school,
		"schools": schools.duplicate(),
		"stat_preset": stat_preset,
		"collection": collection.duplicate(),
		"upgrades": upgrades.duplicate(),
		"path_bonus": path_bonus,
		"next_gate_choice": next_gate_choice,
		"realm_choices": realm_choices.duplicate(),
		"gate_victories": gate_victories,
		"campaign": campaign.duplicate(true),
		"given_name": given_name,
		"appearance": appearance,
		"cooldown_card": cooldown_card,
		"last_respec_realm": last_respec_realm,
		"core_qi_bonus": core_qi_bonus,
		"ending": ending,
		"meditations_today": meditations_today,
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
	main_school = str(data.get("main_school", "sword"))
	var known_schools: Array = data.get("schools", [main_school])
	schools.assign(known_schools)
	stat_preset = str(data.get("stat_preset", "Balanced"))
	path_bonus = float(data.get("path_bonus", 0.0))
	next_gate_choice = str(data.get("next_gate_choice", ""))
	realm_choices = data.get("realm_choices", {})
	gate_victories = int(data.get("gate_victories", 0))
	var stored_campaign: Variant = data.get("campaign")
	campaign = stored_campaign.duplicate(true) if stored_campaign is Dictionary else {}
	given_name = str(data.get("given_name", TianxuCast.DEFAULT_PLAYER_NAME))
	appearance = int(data.get("appearance", 0))
	cooldown_card = str(data.get("cooldown_card", ""))
	last_respec_realm = int(data.get("last_respec_realm", -1))
	core_qi_bonus = int(data.get("core_qi_bonus", 0))
	ending = str(data.get("ending", ""))
	meditations_today = int(data.get("meditations_today", 0))
	hp = int(data.get("hp", get_max_hp()))
	var loaded_deck: Array[String] = []
	var raw_deck: Variant = data.get("deck", [])
	if raw_deck is Array:
		for entry: Variant in raw_deck:
			loaded_deck.append(str(entry))
	deck = loaded_deck
	initialize_collection()
	var stored_collection: Variant = data.get("collection")
	if stored_collection is Dictionary:
		collection = stored_collection.duplicate()
	else:
		var deck_counts: Dictionary = {}
		for id: String in deck:
			deck_counts[id] = int(deck_counts.get(id, 0)) + 1
			collection[id] = maxi(int(collection.get(id, 0)), int(deck_counts[id]))
	var stored_upgrades: Variant = data.get("upgrades", {})
	upgrades = stored_upgrades.duplicate() if stored_upgrades is Dictionary else {}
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
	respawn_map_id = str(data.get("respawn_map_id", "inn"))
	respawn_tile_pos = Config.INTERIOR_DOOR_SPAWN
	var raw_respawn: Variant = data.get("respawn_tile_pos")
	if raw_respawn is Dictionary:
		respawn_tile_pos = Vector2i(
			int(raw_respawn.get("x", Config.INTERIOR_DOOR_SPAWN.x)),
			int(raw_respawn.get("y", Config.INTERIOR_DOOR_SPAWN.y))
		)
	tribulation_cooldown_until_day = int(data.get("tribulation_cooldown_until_day", 0))
	ChapterProgress.normalize(self)
	profile_loaded.emit()
