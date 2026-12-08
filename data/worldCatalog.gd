class_name WorldCatalog
extends RefCounted


static func build_realms() -> Array[RealmDef]:
	var names: Array[String] = [
		"Qi Gathering",
		"Foundation",
		"Crystal Condensation",
		"Golden Core",
		"Nascent Soul",
		"Spirit Severing",
		"Dao Comprehension",
		"Void Refinement",
		"Ascension",
	]
	var gate_items: Array[String] = [
		"foundation_seal",
		"crystal_core",
		"golden_elixir",
		"nascent_talisman",
		"severing_blade_shard",
		"dao_bamboo_slip",
		"void_jade",
		"ascension_edict",
		"",
	]
	var gate_names: Array[String] = [
		"Foundation Gate Seal",
		"Crystal Core",
		"Golden Elixir",
		"Nascent Talisman",
		"Severing Blade Shard",
		"Dao Bamboo Slip",
		"Void Jade",
		"Ascension Edict",
		"",
	]
	var realms: Array[RealmDef] = []
	for i: int in range(names.size()):
		var r: RealmDef = RealmDef.new()
		r.index = i
		r.display_name = names[i]
		r.gate_item_id = gate_items[i]
		r.gate_item_name = gate_names[i]
		realms.append(r)
	return realms


static func build_items() -> Dictionary:
	return {
		"stage_pill": {
			"name": "Qi Condensation Pill",
			"desc": "Consumed during stage breakthrough attempts.",
		},
		"foundation_seal": {
			"name": "Foundation Gate Seal",
			"desc": "Required to challenge the Foundation Tribulation Guardian.",
		},
	}


static func build_enemies() -> Dictionary:
	var enemies: Dictionary = {}

	enemies["wild_spirit_wolf"] = _make_enemy(
		"wild_spirit_wolf", "Spirit Wolf", 0, 0,
		["beast_claw", "beast_claw", "beast_claw", "beast_pounce", "universal_qi_shield", "universal_qi_shield"],
		Config.WILD_XP_BASE, Config.WILD_STONES_BASE, false
	)
	enemies["wild_stone_ape"] = _make_enemy(
		"wild_stone_ape", "Ironfur Ape", 0, 1,
		["beast_claw", "beast_hide", "beast_hide", "universal_qi_shield", "universal_qi_shield", "beast_pounce"],
		Config.WILD_XP_BASE + 15, Config.WILD_STONES_BASE + 8, false
	)
	enemies["wild_mist_serpent"] = _make_enemy(
		"wild_mist_serpent", "Mist Serpent", 0, 0,
		["beast_claw", "beast_pounce", "beast_pounce", "beast_hide", "universal_qi_shield"],
		Config.WILD_XP_BASE, Config.WILD_STONES_BASE, false
	)
	enemies["rogue_cultivator_1"] = _make_enemy(
		"rogue_cultivator_1", "Bandit Wei", 0, 1,
		["bandit_slash", "bandit_slash", "bandit_guard", "bandit_flurry", "universal_qi_shield", "universal_qi_shield"],
		Config.TRAINER_XP_BASE, Config.TRAINER_STONES_BASE, false
	)
	enemies["rogue_cultivator_2"] = _make_enemy(
		"rogue_cultivator_2", "Bandit Qiao", 0, 2,
		["bandit_slash", "bandit_guard", "bandit_flurry", "bandit_flurry", "bandit_guard", "universal_qi_shield"],
		Config.TRAINER_XP_BASE + 25, Config.TRAINER_STONES_BASE + 15, false
	)
	enemies["foundation_tribulation_boss"] = _make_enemy(
		"foundation_tribulation_boss", "Tribulation Guardian", 1, 0,
		["sword_a1", "sword_a1", "sword_a2", "sword_a3", "sword_a3", "sword_m", "universal_qi_shield", "universal_qi_shield"],
		Config.BOSS_XP_BASE, Config.BOSS_STONES_BASE, true
	)
	var art: Dictionary = {
		"wild_spirit_wolf": "gashfang_wolf", "wild_stone_ape": "ironhide_ape",
		"wild_mist_serpent": "tidescale_serpent", "foundation_tribulation_boss": "echo_hollow_disciple",
	}
	for id: String in enemies:
		var enemy: EnemyGenome = enemies[id]
		enemy.asset_id = art.get(id, "mentor")
		if enemy.is_boss:
			enemy.xp_mult = Config.BOSS_XP_MULT
		elif id.begins_with("rogue_cultivator_"):
			enemy.xp_mult = Config.TRAINER_XP_MULT
		else:
			enemy.xp_mult = Config.WILD_XP_MULT
	return enemies


static func build_maps() -> Dictionary:
	var maps: Dictionary = {}
	maps["hamlet"] = _build_hamlet()
	maps["route_one"] = _build_route_one()
	maps["tribulation_hall"] = _build_tribulation_hall()
	maps["inn"] = _build_interior("inn", "Azure Inn", "inn_front", "innkeeper", "Innkeeper", ["Welcome to the Azure Inn."])
	maps["market"] = _build_interior("market", "Azure Market", "market_front", "merchant", "Merchant", ["Stage Pills for sale."])
	maps["sect_hall"] = _build_interior("sect_hall", "Sect Hall", "sect_hall_front", "sect_elder", "Sect Elder", ["Train diligently, disciple."])
	for id: String in maps:
		var map: MapDef = maps[id]
		map.biome = "spear" if id == "route_one" else "sword"
	return maps


static func _build_hamlet() -> MapDef:
	var m: MapDef = MapDef.new()
	m.id = "hamlet"
	m.display_name = "Azure Hamlet"
	m.asset_id = ""
	var size: Vector2i = Config.OUTDOOR_MAP_SIZE
	var grid: Array[PackedStringArray] = MapBuilder.blank(size, ".")
	MapBuilder.outline_rect(grid, Rect2i(Vector2i.ZERO, size), "#")
	var north_warp: Vector2i = Vector2i(9, 0)
	var east_warp: Vector2i = Vector2i(size.x - 1, 13)
	var inn_door: Vector2i = Vector2i(5, 8)
	var market_door: Vector2i = Vector2i(16, 8)
	var sect_door: Vector2i = Vector2i(27, 8)
	for door: Vector2i in [inn_door, market_door, sect_door]:
		MapBuilder.fill_rect(grid, Rect2i(door - Vector2i(2, 4), Vector2i(6, 5)), "#")
		MapBuilder.set_tile(grid, door, "D")
	MapBuilder.fill_rect(grid, Rect2i(12, 15, 5, 3), "~")
	MapBuilder.set_tile(grid, north_warp, "D")
	MapBuilder.set_tile(grid, east_warp, "D")
	m.rows = MapBuilder.to_rows(grid)
	m.spawns = {
		"start": Vector2i(9, 7),
		"inn_front": inn_door + Vector2i.DOWN,
		"market_front": market_door + Vector2i.DOWN,
		"sect_hall_front": sect_door + Vector2i.DOWN,
		"from_route_one": east_warp + Vector2i.LEFT,
		"from_tribulation": north_warp + Vector2i.DOWN,
	}
	m.warps = {
		m.pos_key(east_warp): {"target_map": "route_one", "target_spawn": "from_hamlet"},
		m.pos_key(north_warp): {"target_map": "tribulation_hall", "target_spawn": "from_hamlet"},
		m.pos_key(inn_door): {"target_map": "inn", "target_spawn": "door"},
		m.pos_key(market_door): {"target_map": "market", "target_spawn": "door"},
		m.pos_key(sect_door): {"target_map": "sect_hall", "target_spawn": "door"},
	}
	m.npcs = [
		{
			"id": "elder_shen",
			"asset_id": "village_elder",
			"name": "Elder Cheng",
			"pos": Vector2i(10, 6),
			"facing": Vector2i(0, 1),
			"is_trainer": false,
			"is_tribulation_boss": false,
			"flag_id": "",
			"enemy_id": "",
			"dialogue": [
				"Welcome to Azure Hamlet, young Sword disciple.",
				"East leads to Route One's wild grass and bandits.",
				"Reach Late Qi Gathering before entering the northern Tribulation Hall.",
			],
		}
	]
	return m


static func _build_route_one() -> MapDef:
	var m: MapDef = MapDef.new()
	m.id = "route_one"
	m.display_name = "Route One"
	m.asset_id = ""
	var size: Vector2i = Config.OUTDOOR_MAP_SIZE
	var grid: Array[PackedStringArray] = MapBuilder.blank(size, ".")
	MapBuilder.outline_rect(grid, Rect2i(Vector2i.ZERO, size), "#")
	MapBuilder.fill_rect(grid, Rect2i(3, 2, 5, 4), "g")
	MapBuilder.fill_rect(grid, Rect2i(14, 2, 6, 3), "g")
	MapBuilder.fill_rect(grid, Rect2i(8, 17, 9, 4), "g")
	MapBuilder.fill_rect(grid, Rect2i(4, 14, 8, 1), "L")
	MapBuilder.fill_rect(grid, Rect2i(21, 19, 5, 3), "~")
	var west_warp: Vector2i = Vector2i(0, 7)
	var east_warp: Vector2i = Vector2i(size.x - 1, 7)
	MapBuilder.set_tile(grid, west_warp, "D")
	MapBuilder.set_tile(grid, east_warp, "D")
	m.rows = MapBuilder.to_rows(grid)
	m.spawns = {
		"from_hamlet": west_warp + Vector2i.RIGHT,
		"from_tribulation": east_warp + Vector2i.LEFT,
	}
	m.warps = {
		m.pos_key(west_warp): {"target_map": "hamlet", "target_spawn": "from_route_one"},
		m.pos_key(east_warp): {"target_map": "tribulation_hall", "target_spawn": "from_route_one"},
	}
	m.encounter_table = [
		{"enemy_id": "wild_spirit_wolf", "weight": Config.WOLF_WEIGHT},
		{"enemy_id": "wild_stone_ape", "weight": Config.APE_WEIGHT},
		{"enemy_id": "wild_mist_serpent", "weight": Config.SERPENT_WEIGHT},
	]
	m.npcs = [
		{
			"id": "route1_trainer_1",
			"name": "Bandit Wei",
			"pos": Vector2i(8, 4),
			"facing": Vector2i(0, 1),
			"is_trainer": true,
			"is_tribulation_boss": false,
			"flag_id": "trainer_route1_a",
			"enemy_id": "rogue_cultivator_1",
			"dialogue": [
				"Our eyes met! A cultivator never backs down from a duel!",
			],
		},
		{
			"id": "route1_trainer_2",
			"name": "Bandit Qiao",
			"pos": Vector2i(18, 10),
			"facing": Vector2i(-1, 0),
			"is_trainer": true,
			"is_tribulation_boss": false,
			"flag_id": "trainer_route1_b",
			"enemy_id": "rogue_cultivator_2",
			"dialogue": [
				"Show me the sharpness of your Sword school techniques!",
			],
		},
	]
	m.pickups = [
		{
			"flag_id": "pickup_route1_seal",
			"pos": Vector2i(20, 3),
			"item_id": "foundation_seal",
			"count": 1,
			"message": "Found a Foundation Gate Seal and 2 Qi Condensation Pills!",
			"bonus_item_id": "stage_pill",
			"bonus_count": 2,
		}
	]
	return m


static func _build_tribulation_hall() -> MapDef:
	var m: MapDef = MapDef.new()
	m.id = "tribulation_hall"
	m.display_name = "Tribulation Hall"
	m.asset_id = ""
	m.rows = [
		"####################",
		"#..................#",
		"#..................#",
		"#........~~........#",
		"#........~~........#",
		"#..................#",
		"#########B##########",
		"#..................#",
		"#..................#",
		"#..................#",
		"#..................#",
		"#..................#",
		"D..................#",
		"#........D.........#",
		"####################",
	]
	m.spawns = {
		"from_hamlet": Vector2i(9, 12),
		"from_route_one": Vector2i(1, 12),
	}
	m.warps = {
		"9,13": {"target_map": "hamlet", "target_spawn": "from_tribulation"},
		"0,12": {"target_map": "route_one", "target_spawn": "from_tribulation"},
	}
	m.barriers = {
		"9,6": {
			"required_realm": 0,
			"required_stage": 2,
			"message": "A heavenly barrier repels you. Reach Late Qi Gathering to pass.",
		}
	}
	m.npcs = [
		{
			"id": "tribulation_guardian",
			"name": "Tribulation Guardian",
			"pos": Vector2i(9, 2),
			"facing": Vector2i(0, 1),
			"is_trainer": false,
			"is_tribulation_boss": true,
			"flag_id": "boss_foundation_tribulation",
			"enemy_id": "foundation_tribulation_boss",
			"dialogue": [
				"You stand before the Foundation Tribulation.",
				"Only by defeating me will your Foundation Gate Seal ignite!",
			],
		}
	]
	return m


static func _build_interior(
	id: String, display_name: String, return_spawn: String, role: String, npc_name: String,
	dialogue: Array[String]
) -> MapDef:
	var map: MapDef = MapDef.new()
	map.id = id
	map.display_name = display_name
	var grid: Array[PackedStringArray] = MapBuilder.blank(Config.INTERIOR_MAP_SIZE, ".")
	MapBuilder.outline_rect(grid, Rect2i(Vector2i.ZERO, Config.INTERIOR_MAP_SIZE), "#")
	var door: Vector2i = Config.INTERIOR_DOOR_SPAWN + Vector2i.DOWN
	MapBuilder.set_tile(grid, door, "D")
	map.rows = MapBuilder.to_rows(grid)
	map.spawns = {"door": Config.INTERIOR_DOOR_SPAWN}
	map.warps = {map.pos_key(door): {"target_map": "hamlet", "target_spawn": return_spawn}}
	map.npcs = [{
		"id": role,
		"asset_id": "su_lanqing" if role == "innkeeper" else "",
		"name": npc_name,
		"role": role,
		"pos": Vector2i(9, 8),
		"facing": Vector2i.DOWN,
		"dialogue": dialogue,
	}]
	return map


static func _make_enemy(
	p_id: String,
	p_name: String,
	p_realm: int,
	p_stage: int,
	p_deck: Array[String],
	p_xp: int,
	p_stones: int,
	p_boss: bool
) -> EnemyGenome:
	var g: EnemyGenome = EnemyGenome.new()
	g.id = p_id
	g.display_name = p_name
	g.realm = p_realm
	g.stage = p_stage
	g.deck = p_deck
	g.reward_xp = p_xp
	g.reward_stones = p_stones
	g.is_boss = p_boss
	g.asset_id = ""
	return g
