extends SceneTree


func _init() -> void:
	var all_passed: bool = true
	all_passed = _test_damage_pipeline() and all_passed
	all_passed = _test_hp_damage_events() and all_passed
	all_passed = _test_cooldown_counter() and all_passed
	all_passed = _test_opening_order() and all_passed
	all_passed = _test_unseen_draw_order() and all_passed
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


func _test_hp_damage_events() -> bool:
	var cards: Dictionary = preload("res://services/cardDatabase.gd").build_default_cards()
	var profile := PlayerProfile.new()
	profile.create_default()
	var enemy := EnemyGenome.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	var state: BattleState = BattleEngine.create_initial_state(profile, enemy, cards, rng)
	var shielded: BattleState = state.clone()
	shielded.combatants[1]["shield"] = 5000
	var block: BattleEvent = BattleEngine.play_basic_strike(shielded, 0)[0]
	var lethal: BattleState = state.clone()
	lethal.combatants[1]["hp"] = 1
	lethal.combatants[1]["shield"] = 0
	var hit: BattleEvent = BattleEngine.play_basic_strike(lethal, 0)[0]
	var passed: bool = block.hp_damage() == 0 and int(block.details["blocked"]) == block.amount \
		and hit.hp_damage() == 1
	for card_id: String in ["sword_a3", "fire_d2"]:
		var duel: BattleState = state.clone()
		duel.combatants[0]["hand"] = [card_id]
		duel.combatants[0]["qi"] = 7
		duel.combatants[1]["shield"] = 10
		var before: int = int(duel.combatants[1]["hp"])
		var total: int = 0
		for event: BattleEvent in BattleEngine.play_card(duel, 0, 0, cards, rng):
			if event.type == "damage":
				total += event.hp_damage()
		passed = passed and total > 0 and total == before - int(duel.combatants[1]["hp"])
	print("%s: damage events report actual HP lost through Shield and on overkill" % ("PASS" if passed else "FAIL"))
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


func _test_opening_order() -> bool:
	var cards: Dictionary = preload("res://services/cardDatabase.gd").build_default_cards()
	var profile: PlayerProfile = PlayerProfile.new()
	profile.create_default()
	var enemy: EnemyGenome = EnemyGenome.new()
	enemy.deck = profile.deck.duplicate()
	enemy.starting_shield_fraction = 0.05
	var checks: bool = true
	for opening_side: int in range(2):
		var rng: RandomNumberGenerator = RandomNumberGenerator.new()
		rng.seed = 12345
		var state: BattleState = BattleEngine.create_initial_state(profile, enemy, cards, rng, opening_side)
		var first: Dictionary = state.combatants[opening_side]
		var second: Dictionary = state.combatants[1 - opening_side]
		var enemy_shield: int = roundi(state.combatants[1]["max_hp"] * enemy.starting_shield_fraction)
		checks = checks and state.active_side == opening_side and state.clone().opening_side == opening_side
		checks = checks and first["shield"] == (enemy_shield if opening_side == 1 else 0)
		checks = checks and second["shield"] == roundi(second["max_hp"] * Config.SECOND_PLAYER_OPENING_SHIELD) \
			+ (enemy_shield if opening_side == 0 else 0)
		BattleEngine.start_turn(state, opening_side, rng)
		checks = checks and first["qi"] == first["qi_regen"] and state.round_number == 1
		var before_attack: int = second["shield"]
		BattleEngine.play_basic_strike(state, opening_side)
		checks = checks and second["shield"] < before_attack
		BattleEngine.end_turn(state, opening_side, rng)
		BattleEngine.start_turn(state, 1 - opening_side, rng)
		checks = checks and second["qi"] == second["qi_regen"] + 1 and state.round_number == 1 and state.turn_number == 1
		BattleEngine.end_turn(state, 1 - opening_side, rng)
		BattleEngine.start_turn(state, opening_side, rng)
		checks = checks and state.round_number == 2 and state.turn_number == 2
		if Config.WRATH_ENABLED:
			state.round_number = Config.WRATH_BACKSTOP_ROUND - 1
			first["hp"] = first["max_hp"]
			second["hp"] = second["max_hp"]
			BattleEngine.start_turn(state, opening_side, rng)
			checks = checks and state.battle_over and state.winner_side == 1 - opening_side
	print("%s: test_opening_order" % ("PASS" if checks else "FAIL"))
	return checks


func _test_unseen_draw_order() -> bool:
	var cards: Dictionary = preload("res://services/cardDatabase.gd").build_default_cards()
	var profile: PlayerProfile = PlayerProfile.new()
	profile.create_default()
	var enemy: EnemyGenome = EnemyGenome.new()
	enemy.deck = profile.deck.duplicate()
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 12345
	var state: BattleState = BattleEngine.create_initial_state(profile, enemy, cards, rng)
	BattleEngine.start_turn(state, 0, rng)
	state.basic_strike_used_this_turn = true
	state.combatants[0]["hand"] = ["sword_m"]
	state.combatants[0]["draw_pile"] = ["sword_a1", "sword_a2", "sword_a3"]
	state.combatants[1]["hand"] = ["sword_a1", "sword_a2"]
	state.combatants[1]["draw_pile"] = ["sword_a3", "sword_m"]
	var alternate: BattleState = state.clone()
	alternate.combatants[0]["draw_pile"].reverse()
	alternate.combatants[1]["hand"] = ["sword_m", "sword_a3"]
	alternate.combatants[1]["draw_pile"] = ["sword_a2", "sword_a1"]
	var other_rng: RandomNumberGenerator = RandomNumberGenerator.new()
	other_rng.seed = 9876
	var before_plan: int = rng.state
	var minimax: MinimaxAgent = MinimaxAgent.new(cards, [], 1, true)
	minimax.capture_breakdown = true
	var first_plan: Array[Dictionary] = minimax.chooseTurn(state, rng)
	var first_breakdown: Array[String] = minimax.decision_breakdown.duplicate()
	var second_plan: Array[Dictionary] = minimax.chooseTurn(alternate, other_rng)
	var random: RandomAgent = RandomAgent.new(cards)
	var prefix: Array[Dictionary] = [{"type": "card", "index": 0}]
	var passed: bool = first_plan == prefix and first_plan == second_plan and first_breakdown == minimax.decision_breakdown
	passed = passed and random.chooseTurn(state, rng) == prefix and random.chooseTurn(alternate, other_rng) == prefix
	passed = passed and rng.state == before_plan
	var first_events: Array[BattleEvent] = random.play_turn(state, cards, rng)
	var second_events: Array[BattleEvent] = random.play_turn(alternate, cards, other_rng)
	var first_plays: Array[BattleEvent] = first_events.filter(func(e: BattleEvent) -> bool: return e.type == "card_played")
	var second_plays: Array[BattleEvent] = second_events.filter(func(e: BattleEvent) -> bool: return e.type == "card_played")
	passed = passed and first_plays.size() == 2 and second_plays.size() == 2
	if first_plays.size() == 2 and second_plays.size() == 2:
		passed = passed and first_plays[1].card_id == "sword_a3" and second_plays[1].card_id == "sword_a1"
	print("%s: test_unseen_draw_order" % ("PASS" if passed else "FAIL"))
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
		_append_events(log, agent.play_turn(state, cards, rng))

	return log


func _append_events(log: Array[Dictionary], events: Array[BattleEvent]) -> void:
	for ev: BattleEvent in events:
		log.append(ev.to_dict())
