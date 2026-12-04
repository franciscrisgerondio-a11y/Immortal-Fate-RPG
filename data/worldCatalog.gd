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
		["sword_a1", "sword_a1", "sword_a1", "sword_m", "universal_qi_shield", "universal_qi_shield"],
		Config.WILD_XP_BASE, Config.WILD_STONES_BASE, false
	)
	enemies["wild_stone_ape"] = _make_enemy(
		"wild_stone_ape", "Ironfur Ape", 0, 1,
		["sword_a1", "sword_a2", "sword_a2", "universal_qi_shield", "universal_qi_shield", "sword_a1"],
		Config.WILD_XP_BASE + 15, Config.WILD_STONES_BASE + 8, false
	)
	enemies["rogue_cultivator_1"] = _make_enemy(
		"rogue_cultivator_1", "Disciple Han", 0, 1,
		["sword_a1", "sword_a1", "sword_a2", "sword_m", "universal_qi_shield", "universal_qi_shield"],
		Config.TRAINER_XP_BASE, Config.TRAINER_STONES_BASE, false
	)
	enemies["rogue_cultivator_2"] = _make_enemy(
		"rogue_cultivator_2", "Disciple Lin", 0, 2,
		["sword_a1", "sword_a2", "sword_a3", "sword_a3", "sword_m", "universal_qi_shield"],
		Config.TRAINER_XP_BASE + 25, Config.TRAINER_STONES_BASE + 15, false
	)
	enemies["foundation_tribulation_boss"] = _make_enemy(
		"foundation_tribulation_boss", "Tribulation Guardian", 1, 0,
		["sword_a1", "sword_a1", "sword_a2", "sword_a3", "sword_a3", "sword_m", "universal_qi_shield", "universal_qi_shield"],
		Config.BOSS_XP_BASE, Config.BOSS_STONES_BASE, true
	)
	return enemies


static func build_maps() -> Dictionary:
	var maps: Dictionary = {}
	maps["hamlet"] = _build_hamlet()
	maps["route_one"] = _build_route_one()
	maps["tribulation_hall"] = _build_tribulation_hall()
	return maps


static func _build_hamlet() -> MapDef:
	var m: MapDef = MapDef.new()
	m.id = "hamlet"
	m.display_name = "Azure Hamlet"
	m.asset_id = ""
	m.rows = [
		"TTTTTTTTTTTTTTTTTTTT",
		"T########D#########T",
		"T#................#T",
		"T#..####....####..#T",
		"T#..#..#....#..#..#T",
		"T#..#I.#....#M.#..#T",
		"T#................#T",
		"T#.................D",
		"T#........~~~.....#T",
		"T#........~~~.....#T",
		"T#................#T",
		"T#..TTT......TTT..#T",
		"T#................#T",
		"T##################T",
		"TTTTTTTTTTTTTTTTTTTT",
	]
	m.spawns = {
		"start": Vector2i(9, 7),
		"inn_front": Vector2i(5, 6),
		"from_route_one": Vector2i(18, 7),
		"from_tribulation": Vector2i(9, 2),
	}
	m.warps = {
		"19,7": {"target_map": "route_one", "target_spawn": "from_hamlet"},
		"9,1": {"target_map": "tribulation_hall", "target_spawn": "from_hamlet"},
	}
	m.npcs = [
		{
			"id": "elder_shen",
			"name": "Elder Shen",
			"pos": Vector2i(8, 6),
			"facing": Vector2i(0, 1),
			"is_trainer": false,
			"is_tribulation_boss": false,
			"flag_id": "",
			"enemy_id": "",
			"dialogue": [
				"Welcome to Azure Hamlet, young Sword disciple.",
				"East leads to Route One's wild grass and rival disciples.",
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
	m.rows = [
		"TTTTTTTTTTTTTTTTTTTTTTTT",
		"T#....................#T",
		"T#.ggggg......ggggg...#T",
		"T#.ggggg......ggggg...#T",
		"T#.ggggg..............#T",
		"T#....................#T",
		"T#....TTTT............#T",
		"D......................D",
		"T#....................#T",
		"T#..LLLLLLLL..........#T",
		"T#....................#T",
		"T#......gggggg........#T",
		"T#......gggggg..~~~~..#T",
		"T#......gggggg..~~~~..#T",
		"T######################T",
		"TTTTTTTTTTTTTTTTTTTTTTTT",
	]
	m.spawns = {
		"from_hamlet": Vector2i(1, 7),
		"from_tribulation": Vector2i(22, 7),
	}
	m.warps = {
		"0,7": {"target_map": "hamlet", "target_spawn": "from_route_one"},
		"23,7": {"target_map": "tribulation_hall", "target_spawn": "from_route_one"},
	}
	m.encounter_table = [
		{"enemy_id": "wild_spirit_wolf", "weight": 70},
		{"enemy_id": "wild_stone_ape", "weight": 30},
	]
	m.npcs = [
		{
			"id": "route1_trainer_1",
			"name": "Disciple Han",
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
			"name": "Disciple Lin",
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
