extends SceneTree


func _init() -> void:
	var all_passed: bool = true
	all_passed = _test_damage_pipeline() and all_passed
	all_passed = _test_cooldown_counter() and all_passed
	all_passed = _test_deterministic_seeded_battle() and all_passed
	quit(0 if all_passed else 1)


func _test_damage_pipeline() -> bool:
	var stage_k: int = 1
	var b: float = DamagePipeline.compute_stage_b(stage_k)
	var max_hp: int = DamagePipeline.compute_hp(b, Config.DEFAULT_SHARE_A)
	var atk: int = DamagePipeline.compute_atk(b, Config.DEFAULT_SHARE_B)
	var defense: int = DamagePipeline.compute_def(b, Config.DEFAULT_SHARE_C)

	var res: Dictionary = DamagePipeline.calculate_damage(
		1.0,
		atk,
		0.0,
		defense,
		b,
		max_hp,
		10,
		max_hp
	)

	var passed: bool = (
		int(b) == 80
		and max_hp == 800
		and atk == 80
		and defense == 160
		and int(res["final_damage"]) == 67
		and int(res["absorbed"]) == 10
		and int(res["hp_damage"]) == 57
		and int(res["new_shield"]) == 0
		and int(res["new_hp"]) == 743
	)
	print("%s: test_damage_pipeline (final=%d, new_hp=%d)" % [
		"PASS" if passed else "FAIL",
		int(res["final_damage"]),
		int(res["new_hp"]),
	])
	return passed


func _test_cooldown_counter() -> bool:
	var cards: Dictionary = preload("res://services/cardDatabase.gd").build_default_cards()
	var profile: PlayerProfile = PlayerProfile.new()
	profile.create_default()
	profile.deck = ["sword_m", "sword_m", "sword_m", "sword_m", "sword_m"]
	var enemy: EnemyGenome = EnemyGenome.new()
	enemy.id = "dummy"
	enemy.display_name = "Dummy"
	enemy.deck = ["sword_a1", "sword_a1", "sword_a1", "sword_a1", "sword_a1"]

	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 42

	var state: BattleState = BattleEngine.create_initial_state(profile, enemy, cards, rng)
	BattleEngine.start_turn(state, 0, rng)
	if not _test_end_turn_recovery(state.clone(), rng):
		return false

	var hand_idx: int = (state.combatants[0]["hand"] as Array).find("sword_m")
	if hand_idx == -1:
		print("FAIL: test_cooldown_counter (card missing from hand)")
		return false

	var play_events: Array[BattleEvent] = BattleEngine.play_card(state, 0, hand_idx, cards, rng)
	var cd_after_play: int = int((state.combatants[0]["cooldowns"] as Dictionary).get("sword_m", 0))
	var next_idx: int = (state.combatants[0]["hand"] as Array).find("sword_m")
	var blocked_same_turn: bool = not BattleEngine.can_play_card(state, 0, next_idx, cards)

	BattleEngine.end_turn(state, 0, rng)
	BattleEngine.start_turn(state, 0, rng)
	var cd_after_turn_1: int = int((state.combatants[0]["cooldowns"] as Dictionary).get("sword_m", 0))
	next_idx = (state.combatants[0]["hand"] as Array).find("sword_m")
	var blocked_turn_1: bool = not BattleEngine.can_play_card(state, 0, next_idx, cards)

	BattleEngine.end_turn(state, 0, rng)
	BattleEngine.start_turn(state, 0, rng)
	var cd_after_turn_2: int = int((state.combatants[0]["cooldowns"] as Dictionary).get("sword_m", 0))
	next_idx = (state.combatants[0]["hand"] as Array).find("sword_m")
	var playable_turn_2: bool = BattleEngine.can_play_card(state, 0, next_idx, cards)

	var passed: bool = (
		not play_events.is_empty()
		and cd_after_play == 2
		and blocked_same_turn
		and cd_after_turn_1 == 1
		and blocked_turn_1
		and cd_after_turn_2 == 0
		and playable_turn_2
	)
	print("%s: test_cooldown_counter (cd=%d->%d->%d)" % [
		"PASS" if passed else "FAIL",
		cd_after_play,
		cd_after_turn_1,
		cd_after_turn_2,
	])
	return passed


func _test_end_turn_recovery(state: BattleState, rng: RandomNumberGenerator) -> bool:
	var actor: Dictionary = state.combatants[0]
	actor["qi"] = 0
	actor["spirit"] = ""
	actor["hand"] = []
	actor["draw_pile"] = ["sword_m"]
	var events: Array[BattleEvent] = BattleEngine.end_turn(state, 0, rng)
	var passed: bool = (
		state.active_side == 1
		and actor["qi"] == Config.END_TURN_QI_GAIN
		and actor["hand"] == ["sword_m"]
		and events.back().type == "turn_ended"
		and BattleEngine.end_turn(state, 0, rng).is_empty()
	)
	print("%s: test_end_turn_recovery" % ("PASS" if passed else "FAIL"))
	return passed


func _test_deterministic_seeded_battle() -> bool:
	var events_a: Array[Dictionary] = _run_simulated_battle(12345)
	var events_b: Array[Dictionary] = _run_simulated_battle(12345)

	var passed: bool = not events_a.is_empty() and events_a.size() == events_b.size()
	if passed:
		for i: int in range(events_a.size()):
			if events_a[i] != events_b[i]:
				passed = false
				break

	print("%s: test_deterministic_seeded_battle (events=%d)" % [
		"PASS" if passed else "FAIL",
		events_a.size(),
	])
	return passed


func _run_simulated_battle(seed_value: int) -> Array[Dictionary]:
	var cards: Dictionary = preload("res://services/cardDatabase.gd").build_default_cards()
	var profile: PlayerProfile = PlayerProfile.new()
	profile.create_default()
	var enemies: Dictionary = WorldCatalog.build_enemies()
	var enemy: EnemyGenome = enemies["rogue_cultivator_1"]

	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_value

	var state: BattleState = BattleEngine.create_initial_state(profile, enemy, cards, rng)
	var agent: RandomAgent = RandomAgent.new(cards)
	var log: Array[Dictionary] = []

	var turn_guard: int = 0
	while not state.battle_over and turn_guard < 50:
		turn_guard += 1
		var side: int = state.active_side
		_append_events(log, BattleEngine.start_turn(state, side, rng))
		if state.battle_over:
			break
		var actions: Array[Dictionary] = agent.chooseTurn(state, rng)
		for act: Dictionary in actions:
			if state.battle_over or state.active_side != side:
				break
			var act_type: String = str(act["type"])
			if act_type == "card":
				_append_events(log, BattleEngine.play_card(state, side, int(act["index"]), cards, rng))
			elif act_type == "basic_strike":
				_append_events(log, BattleEngine.play_basic_strike(state, side))
			else:
				_append_events(log, BattleEngine.end_turn(state, side, rng))
		if not state.battle_over and state.active_side == side:
			_append_events(log, BattleEngine.end_turn(state, side, rng))

	return log


func _append_events(log: Array[Dictionary], events: Array[BattleEvent]) -> void:
	for ev: BattleEvent in events:
		log.append(ev.to_dict())
