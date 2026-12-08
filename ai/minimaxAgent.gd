class_name MinimaxAgent
extends Agent


var _cards: Dictionary
var _weights: Array[float]
var _samples: int
var _deadline: int
var _nodes: int
var _fixed_budget: bool
var plans_evaluated: int = 0
var states_simulated: int = 0
var capture_breakdown: bool = false
var decision_breakdown: Array[String] = []


func _init(
	cards: Dictionary = {}, weights: Array[float] = [], samples: int = Config.AI_SAMPLES,
	fixed_budget: bool = false
) -> void:
	_fixed_budget = fixed_budget
	_cards = cards
	if weights.size() == 6:
		_weights = weights
	else:
		_weights = [1.0, 0.5, 0.3, 0.5, 1.2, 1.0]
	_samples = samples


func chooseTurn(state: BattleState, _rng: RandomNumberGenerator) -> Array[Dictionary]:
	_deadline = Time.get_ticks_msec() + Config.AI_BUDGET_MSEC
	_nodes = 0
	plans_evaluated = 0
	states_simulated = 0
	decision_breakdown.clear()
	var side: int = state.active_side
	var seed_value: int = observation_seed(state)
	var sample_rng: RandomNumberGenerator = RandomNumberGenerator.new()
	sample_rng.seed = seed_value
	var sampled: BattleState = state.clone()
	_shuffle_hidden(sampled.combatants[side]["draw_pile"], sample_rng)
	_sample_opponent(sampled.combatants[1 - side], sample_rng)
	var rng_state: int = sample_rng.state
	var plans: Array[Dictionary] = _turns(sampled, side, rng_state, Config.AI_BEAM_WIDTH, Config.AI_ROOT_PLANS)
	if plans.is_empty():
		var fallback: Array[Dictionary] = [{"type": "end_turn"}]
		return fallback
	var ranked: Array[int] = [0]
	var scores: PackedFloat64Array = []
	scores.resize(plans.size())
	for sample: int in range(_samples):
		var evaluated: int = 0
		for index: int in range(plans.size()):
			var score: float = _score_three_turns(plans[index], side, seed_value + sample + 1)
			if _out_of_time():
				break
			scores[index] += score
			evaluated += 1
		# Keep rankings based on equal numbers of sampled hands.
		if evaluated == plans.size() or (sample == 0 and evaluated > 0):
			plans_evaluated = evaluated
			ranked.clear()
			for index: int in range(evaluated):
				ranked.append(index)
			ranked.sort_custom(func(a: int, b: int) -> bool:
				return scores[a] > scores[b] if scores[a] != scores[b] else a < b
			)
		if evaluated < plans.size():
			break
	states_simulated = _nodes
	if capture_breakdown:
		_describe_plans(sampled, plans, ranked, rng_state)
	return _known_moves(plans[ranked[0]])


func _known_moves(plan: Dictionary) -> Array[Dictionary]:
	var moves: Array[Dictionary] = plan["moves"]
	var known_count: int = plan["known_count"]
	return moves if known_count == 0 else moves.slice(0, known_count)


func _describe_plans(
	start: BattleState, plans: Array[Dictionary], ranked: Array[int], rng_state: int
) -> void:
	var shown: Array[int] = ranked.slice(0, 3)
	for index: int in range(plans.size()):
		if shown.size() >= 3:
			break
		if index not in shown:
			shown.append(index)

	var side: int = start.active_side
	for index: int in shown:
		var plan: Dictionary = plans[index]
		var moves: Array[Dictionary] = _known_moves(plan)
		var after: BattleState = plan["state"]
		var replay: BattleState = start.clone()
		var rng: RandomNumberGenerator = RandomNumberGenerator.new()
		rng.state = rng_state
		var descriptions: PackedStringArray = []
		for move: Dictionary in moves:
			match str(move["type"]):
				"card":
					var hand: Array = replay.combatants[side]["hand"]
					var card: CardDef = _cards[hand[int(move["index"])]]
					descriptions.append(card.display_name)
				"basic_strike": descriptions.append("Basic Strike")
				_: descriptions.append("End Turn")
			BattleEngine.apply_agent_action(replay, side, move, _cards, rng)
		if moves.size() < plan["moves"].size():
			descriptions.append("Replan after draw")
		var label: String = "Chosen" if index == ranked[0] else "Alternative"
		if plans_evaluated == 0 or index not in ranked:
			label += " (current-turn estimate)"
		decision_breakdown.append(
			"%s: %s\n  Predicted after this turn: %s | %s" % [
				label, " → ".join(descriptions),
				_resource_summary("Acting side", after.combatants[side]),
				_resource_summary("Opponent", after.combatants[1 - side]),
			]
		)


func _resource_summary(label: String, fighter: Dictionary) -> String:
	return "%s %d HP, %d Shield, %d Qi" % [label, fighter["hp"], fighter["shield"], fighter["qi"]]


func _score_three_turns(plan: Dictionary, side: int, sample_seed: int) -> float:
	var after: BattleState = plan["state"]
	if after.battle_over:
		return _score(after, side)
	var hidden: BattleState = after.clone()
	var simulation_rng: RandomNumberGenerator = RandomNumberGenerator.new()
	simulation_rng.seed = sample_seed
	_sample_opponent(hidden.combatants[1 - side], simulation_rng)
	simulation_rng.state = int(plan["rng_state"])
	BattleEngine.start_turn(hidden, 1 - side, simulation_rng)
	var replies: Array[Dictionary] = _turns(
		hidden, 1 - side, simulation_rng.state, Config.AI_FOLLOWUP_BEAM, Config.AI_REPLY_PLANS
	)
	if replies.is_empty():
		return _score(hidden, side)
	var worst: float = INF
	for reply: Dictionary in replies:
		var next: BattleState = reply["state"]
		var reply_score: float = _score(next, side)
		if not next.battle_over and not _out_of_time():
			next = next.clone()
			simulation_rng.state = int(reply["rng_state"])
			BattleEngine.start_turn(next, side, simulation_rng)
			var followup: Array[Dictionary] = _turns(next, side, simulation_rng.state, Config.AI_FOLLOWUP_BEAM, 1)
			reply_score = _score(next, side) if followup.is_empty() else float(followup[0]["score"])
		worst = minf(worst, reply_score)
	return worst


func _turns(
	state: BattleState, side: int, rng_state: int, beam_width: int, result_limit: int
) -> Array[Dictionary]:
	var initial_moves: Array[Dictionary] = []
	var open: Array[Dictionary] = [{
		"state": state, "moves": initial_moves, "known_count": 0,
		"rng_state": rng_state, "score": _score(state, side),
	}]
	var finished: Array[Dictionary] = []
	for depth: int in range(Config.MAX_CARDS_PER_TURN + 2):
		var expanded: Array[Dictionary] = []
		for line: Dictionary in open:
			var board: BattleState = line["state"]
			if board.battle_over:
				finished.append(line)
				continue
			if _out_of_time():
				break
			finished.append(_apply(line, side, {"type": "end_turn"}))
			var hand: Array = board.combatants[side]["hand"]
			var seen: Dictionary = {}
			for index: int in range(hand.size()):
				var id: String = hand[index]
				if not seen.has(id) and BattleEngine.can_play_card(board, side, index, _cards):
					seen[id] = true
					expanded.append(_apply(line, side, {"type": "card", "index": index}))
			if BattleEngine.can_basic_strike(board, side):
				expanded.append(_apply(line, side, {"type": "basic_strike"}))
		if expanded.is_empty() or _out_of_time():
			break
		expanded.sort_custom(_better)
		expanded.resize(mini(expanded.size(), beam_width))
		open = expanded
	finished.sort_custom(_better)
	var distinct: Array[Dictionary] = []
	var positions: Dictionary = {}
	for line: Dictionary in finished:
		var board: BattleState = line["state"]
		var key: int = hash([board.combatants, board.battle_over, board.winner_side, line["rng_state"]])
		if positions.has(key):
			continue
		positions[key] = true
		distinct.append(line)
		if distinct.size() == result_limit:
			break
	return distinct


func _apply(line: Dictionary, side: int, move: Dictionary) -> Dictionary:
	_nodes += 1
	var original: BattleState = line["state"]
	var state: BattleState = original.clone()
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.state = line["rng_state"]
	var events: Array[BattleEvent] = BattleEngine.apply_agent_action(state, side, move, _cards, rng)
	var previous: Array[Dictionary] = line["moves"]
	var moves: Array[Dictionary] = previous.duplicate()
	moves.append(move)
	var known_count: int = line["known_count"]
	if known_count == 0 and move["type"] == "card" and drew_card(events):
		known_count = moves.size()
	return {
		"state": state, "moves": moves, "known_count": known_count,
		"rng_state": rng.state, "score": _score(state, side),
	}


func _score(state: BattleState, side: int) -> float:
	if state.battle_over:
		return (10000.0 - state.turn_number) * (1.0 if state.winner_side == side else -1.0)
	var me: Dictionary = state.combatants[side]
	var foe: Dictionary = state.combatants[1 - side]
	var health: float = float(me["hp"]) / int(me["max_hp"])
	var opposing_health: float = float(foe["hp"]) / int(foe["max_hp"])
	var shield: float = float(me["shield"]) / int(me["max_hp"]) - float(foe["shield"]) / int(foe["max_hp"])
	var qi: float = _usable_qi(me) - _usable_qi(foe)
	var status: float = 0.0
	for key: String in ["bleed", "burn", "poison", "seal", "buffet", "sluggish", "frost", "rend", "shock", "gash", "fracture", "injury"]:
		status += (SchoolCombat.stacks(foe, key) - SchoolCombat.stacks(me, key)) / 42.0
	for key: String in ["ferocity", "momentum", "intent", "inner_force", "meridian", "kindle", "tide", "static", "tailwind", "stone_skin", "bloom", "evade"]:
		status += (SchoolCombat.stacks(me, key) - SchoolCombat.stacks(foe, key)) / 52.0
	return (
		_weights[0] * (health - opposing_health) + _weights[1] * shield + _weights[2] * qi * 0.5
		+ _weights[3] * status + _weights[4] * maxf(0.0, 0.25 - opposing_health)
		- _weights[5] * maxf(0.0, 0.25 - health)
	)


func _usable_qi(fighter: Dictionary) -> float:
	var capacity: int = fighter["max_qi"]
	var carry_limit: int = maxi(0, capacity - int(fighter["qi_regen"]))
	return float(mini(int(fighter["qi"]), carry_limit)) / maxi(1, capacity)


func _sample_opponent(foe: Dictionary, rng: RandomNumberGenerator) -> void:
	var hand: Array = foe["hand"]
	var draw: Array = foe["draw_pile"]
	var size: int = hand.size()
	var pool: Array = hand + draw
	_shuffle_hidden(pool, rng)
	foe["hand"] = pool.slice(0, size)
	foe["draw_pile"] = pool.slice(size)


func _shuffle_hidden(pool: Array, rng: RandomNumberGenerator) -> void:
	# Canonicalize the multiset so a live hidden order cannot affect a sampled world.
	pool.sort()
	for i: int in range(pool.size() - 1, 0, -1):
		var j: int = rng.randi_range(0, i)
		var first: Variant = pool[i]
		pool[i] = pool[j]
		pool[j] = first


func _out_of_time() -> bool:
	if _fixed_budget:
		return _nodes >= Config.ARENA_AI_NODE_CAP
	return _nodes >= Config.AI_NODE_CAP or Time.get_ticks_msec() >= _deadline


func _better(first: Dictionary, second: Dictionary) -> bool:
	return float(first["score"]) > float(second["score"])
