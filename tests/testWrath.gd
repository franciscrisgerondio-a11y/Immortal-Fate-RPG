extends SceneTree

const MAX_HP: int = 1000


func _init() -> void:
	var passed: bool = true
	passed = _check_tick(11, 0, 0) and passed
	passed = _check_tick(12, 0, 40) and passed
	passed = _check_tick(15, 1, 160) and passed
	passed = _check_tick(30, 1, 400) and passed
	passed = _check_lethal_tick() and passed
	passed = _check_backstop(700, 1200, 0) and passed
	passed = _check_backstop(600, 1200, 1) and passed
	passed = _check_backstop(500, 1200, 1) and passed
	print("%s: Heaven's Wrath" % ("PASS" if passed else "FAIL"))
	quit(0 if passed else 1)


func _new_battle() -> BattleState:
	var profile: PlayerProfile = PlayerProfile.new()
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 42
	var state: BattleState = BattleEngine.create_initial_state(profile, EnemyGenome.new(), {}, rng)
	for fighter: Dictionary in state.combatants:
		fighter["max_hp"] = MAX_HP
		fighter["hp"] = MAX_HP
		fighter["shield"] = MAX_HP
	return state


func _check_tick(round_number: int, side: int, expected: int) -> bool:
	var state: BattleState = _new_battle()
	state.round_number = round_number - 1 if side == 0 else round_number
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 42
	var events: Array[BattleEvent] = BattleEngine.start_turn(state, side, rng)
	var tick_count: int = 0
	var tick_amount: int = 0
	for event: BattleEvent in events:
		if event.type == "wrath_tick":
			tick_count += 1
			tick_amount = event.amount
	var fighter: Dictionary = state.combatants[side]
	var passed: bool = (
		state.round_number == round_number
		and state.clone().round_number == round_number
		and fighter["hp"] == MAX_HP - expected
		and fighter["shield"] == floori(MAX_HP * Config.SHIELD_DECAY_RATIO)
		and tick_count == (1 if expected > 0 else 0)
		and tick_amount == expected
	)
	if not passed:
		print("FAIL: Wrath tick in round ", round_number)
	return passed


func _check_lethal_tick() -> bool:
	var state: BattleState = _new_battle()
	state.round_number = Config.WRATH_START_ROUND - 1
	state.combatants[0]["hp"] = 1
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 42
	BattleEngine.start_turn(state, 0, rng)
	var passed: bool = state.battle_over and state.winner_side == 1 and state.combatants[0]["hp"] == 0
	if not passed:
		print("FAIL: lethal Wrath tick")
	return passed


func _check_backstop(first_hp: int, second_hp: int, winner: int) -> bool:
	var state: BattleState = _new_battle()
	state.round_number = Config.WRATH_BACKSTOP_ROUND - 1
	state.combatants[0]["hp"] = first_hp
	state.combatants[1]["max_hp"] = MAX_HP * 2
	state.combatants[1]["hp"] = second_hp
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 42
	BattleEngine.start_turn(state, 0, rng)
	var passed: bool = state.battle_over and state.winner_side == winner
	if not passed:
		print("FAIL: Wrath backstop, expected side ", winner)
	return passed
