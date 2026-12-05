class_name MinimaxAgent
extends Agent


var _cards: Dictionary
var _weights: Array[float]
var _samples: int
var _deadline: int
var _nodes: int


func _init(cards: Dictionary = {}, weights: Array[float] = [], samples: int = Config.AI_SAMPLES) -> void:
	_cards = cards
	_weights = weights if weights.size() == 6 else [1.0, 0.5, 0.3, 0.5, 1.2, 1.0]
	_samples = samples


func chooseTurn(state: BattleState, rng: RandomNumberGenerator) -> Array[Dictionary]:
	_deadline = Time.get_ticks_msec() + Config.AI_BUDGET_MSEC
	_nodes = 0
	var side: int = state.active_side
	var plans: Array[Dictionary] = _turns(state, side, rng.state)
	if plans.is_empty():
		var fallback: Array[Dictionary] = [{"type": "end_turn"}]
		return fallback
	var best: Array[Dictionary] = plans[0]["moves"]
	var best_score: float = -INF
	for plan: Dictionary in plans:
		var after: BattleState = plan["state"]
		var total: float = 0.0
		var sampled: int = 0
		for sample: int in range(_samples):
			if _out_of_time():
				break
			if after.battle_over:
				total += _score(after, side)
				sampled += 1
				continue
			var hidden: BattleState = after.clone()
			var simulation_rng: RandomNumberGenerator = RandomNumberGenerator.new()
			simulation_rng.state = int(plan["rng_state"]) + sample
			_sample_opponent(hidden.combatants[1 - side], simulation_rng)
			BattleEngine.start_turn(hidden, 1 - side, simulation_rng)
			var replies: Array[Dictionary] = _turns(hidden, 1 - side, simulation_rng.state, best_score, total, sampled)
			total += _score(hidden, side) if replies.is_empty() else _score(replies[0]["state"], side)
			sampled += 1
		if sampled == 0:
			break
		var score: float = total / sampled
		if score > best_score:
			best_score = score
			best = plan["moves"]
	return best


func _turns(
	state: BattleState, side: int, rng_state: int, alpha: float = -INF,
	sample_total: float = 0.0, samples_done: int = 0
) -> Array[Dictionary]:
	var initial_moves: Array[Dictionary] = []
	var open: Array[Dictionary] = [{"state": state, "moves": initial_moves, "rng_state": rng_state, "score": _score(state, side)}]
	var finished: Array[Dictionary] = []
	for depth: int in range(Config.MAX_CARDS_PER_TURN + 2):
		var expanded: Array[Dictionary] = []
		for line: Dictionary in open:
			var board: BattleState = line["state"]
			if board.battle_over:
				finished.append(line)
				continue
			var end_line: Dictionary = _apply(line, side, {"type": "end_turn"})
			finished.append(end_line)
			finished.append(_apply(line, side, {"type": "meditate"}))
			if (sample_total - float(end_line["score"])) / (samples_done + 1) <= alpha:
				continue
			if _out_of_time():
				break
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
		expanded.resize(mini(expanded.size(), Config.AI_BEAM_WIDTH))
		open = expanded
	finished.sort_custom(_better)
	finished.resize(mini(finished.size(), Config.AI_BEAM_WIDTH))
	return finished


func _apply(line: Dictionary, side: int, move: Dictionary) -> Dictionary:
	_nodes += 1
	var original: BattleState = line["state"]
	var state: BattleState = original.clone()
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.state = line["rng_state"]
	match str(move["type"]):
		"card": BattleEngine.play_card(state, side, int(move["index"]), _cards, rng)
		"basic_strike": BattleEngine.play_basic_strike(state, side)
		"meditate": BattleEngine.play_meditate(state, side, rng)
		_: BattleEngine.end_turn(state, side)
	var previous: Array[Dictionary] = line["moves"]
	var moves: Array[Dictionary] = previous.duplicate()
	moves.append(move)
	return {"state": state, "moves": moves, "rng_state": rng.state, "score": _score(state, side)}


func _score(state: BattleState, side: int) -> float:
	if state.battle_over:
		return (10000.0 - state.turn_number) * (1.0 if state.winner_side == side else -1.0)
	var me: Dictionary = state.combatants[side]
	var foe: Dictionary = state.combatants[1 - side]
	var health: float = float(me["hp"]) / int(me["max_hp"])
	var opposing_health: float = float(foe["hp"]) / int(foe["max_hp"])
	var shield: float = float(me["shield"]) / int(me["max_hp"]) - float(foe["shield"]) / int(foe["max_hp"])
	var qi: float = float(me["qi"]) / int(me["max_qi"]) - float(foe["qi"]) / int(foe["max_qi"])
	var status: float = 0.0
	for key: String in ["bleed", "burn", "poison", "seal", "buffet", "sluggish"]:
		status += (SchoolCombat.stacks(foe, key) - SchoolCombat.stacks(me, key)) / 30.0
	return (
		_weights[0] * (health - opposing_health) + _weights[1] * shield + _weights[2] * qi
		+ _weights[3] * status + _weights[4] * maxf(0.0, 0.25 - opposing_health)
		- _weights[5] * maxf(0.0, 0.25 - health)
	)


func _sample_opponent(foe: Dictionary, rng: RandomNumberGenerator) -> void:
	var hand: Array = foe["hand"]
	var draw: Array = foe["draw_pile"]
	var size: int = hand.size()
	var pool: Array = hand + draw
	for i: int in range(pool.size() - 1, 0, -1):
		var j: int = rng.randi_range(0, i)
		var first: Variant = pool[i]
		pool[i] = pool[j]
		pool[j] = first
	foe["hand"] = pool.slice(0, size)
	foe["draw_pile"] = pool.slice(size)


func _out_of_time() -> bool:
	return _nodes >= Config.AI_NODE_CAP or Time.get_ticks_msec() >= _deadline


func _better(first: Dictionary, second: Dictionary) -> bool:
	return float(first["score"]) > float(second["score"])
