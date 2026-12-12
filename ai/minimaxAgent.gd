class_name MinimaxAgent
extends Agent


const Tactics = preload("res://ai/combatTactics.gd")
const WIN := 9000.0

var _cards: Dictionary
var _weights: Array[float]
var _samples: int
var _deadline: int
var _nodes: int
var _fixed_budget: bool
var _research := false
var plans_evaluated: int = 0
var states_simulated: int = 0
var capture_breakdown: bool = false
var decision_breakdown: Array[String] = []
var node_limit: int = 0
var beam_width: int = Config.AI_BEAM_WIDTH
var combo_priority := 1.0
var metrics: Dictionary = {}
var decisions: Array[Dictionary] = []
var record_decisions := false
var _root_side: int
var _prediction: String
var _cache: Dictionary = {}
var _limit: int
var _root_actor: Dictionary
var _action_rng := RandomNumberGenerator.new()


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


func configure(genome: EnemyGenome) -> void:
	beam_width = clampi(genome.beam_width, 4, Config.AI_BEAM_WIDTH)
	combo_priority = clampf(genome.combo_priority, 0.3, 2.0)


func configure_research(genome: EnemyGenome, actions: int = 16000) -> void:
	# Both seats use the same search, including bosses. Only the weights evolve.
	_research = true
	_fixed_budget = true
	_samples = 4
	beam_width = 12
	node_limit = actions
	combo_priority = genome.combo_priority


func chooseTurn(state: BattleState, _rng: RandomNumberGenerator) -> Array[Dictionary]:
	var started := Time.get_ticks_usec()
	_deadline = 0 if _fixed_budget else Time.get_ticks_msec() + Config.AI_BUDGET_MSEC
	_limit = node_limit if node_limit > 0 else (Config.ARENA_AI_NODE_CAP if _fixed_budget else Config.AI_NODE_CAP)
	_nodes = 0
	_cache.clear()
	plans_evaluated = 0
	states_simulated = 0
	decision_breakdown.clear()
	_root_side = state.active_side
	var side := _root_side
	_root_actor = state.combatants[side]
	var foe: Dictionary = state.combatants[1 - side]
	_prediction = Tactics.predict(foe)
	metrics = {"depth": 1, "samples": 0, "cutoffs": 0, "cache_hits": 0, "risk": 0,
		"avoided": 0, "lethal": 0, "prediction": _prediction}
	var seed_value: int = observation_seed(state)
	var sample_rng := RandomNumberGenerator.new()
	sample_rng.seed = seed_value
	var sampled := state.clone()
	sampled.card_costs.make_read_only()
	_shuffle_hidden(sampled.combatants[side]["draw_pile"], sample_rng)
	_sample_opponent(sampled.combatants[1 - side], sample_rng)
	var rng_state := sample_rng.state
	var critical: bool = int(_root_actor["hp"]) * 3 <= int(_root_actor["max_hp"]) or int(foe["hp"]) * 3 <= int(foe["max_hp"]) or _root_actor["surge"] == "releasing"
	var width := beam_width
	if not _research and (_limit < 4000 or not _fixed_budget):
		var scale := 0.5 if _fixed_budget or int(_root_actor["realm"]) >= 3 else 0.67
		width = maxi(3, roundi(beam_width * scale))
	var plan_limit := mini(Config.AI_ROOT_PLANS, width)
	if _limit < 4000:
		plan_limit = mini(plan_limit, 4)
	var plans := _turns(sampled, side, rng_state, width, plan_limit)
	if plans.is_empty():
		var fallback: Array[Dictionary] = [{"type": "end_turn"}]
		return fallback
	var ranked: Array[int] = []
	var certain := -1
	for i: int in range(plans.size()):
		ranked.append(i)
		var plan: Dictionary = plans[i]
		# Only a win before any unrevealed draw is a verified immediate lethal.
		if plan["state"].battle_over and plan["state"].winner_side == side and _known_moves(plan).size() == plan["moves"].size():
			certain = i
			break
	if certain >= 0:
		metrics["lethal"] = 1
		ranked.erase(certain)
		ranked.push_front(certain)
	elif _samples > 0:
		# First check every plan for lethal replies. Only replace that ordering
		# after a complete, equally sampled deeper pass over the root.
		for depth: int in range(2, 5 if critical and _limit >= 4000 else 4):
			var complete := _rank_depth(plans, ranked, seed_value, depth)
			if not complete or _out_of_time():
				break
	states_simulated = _nodes
	metrics["nodes"] = _nodes
	if record_decisions:
		metrics.elapsed_us = Time.get_ticks_usec() - started
		decisions.append(metrics)
	if capture_breakdown:
		decision_breakdown.append("%s · opponent %s · depth %d · %d samples · %d cutoffs · %d cache hits" % [
			Tactics.intent(_root_actor), _prediction, metrics.depth, metrics.samples, metrics.cutoffs, metrics.cache_hits])
		decision_breakdown.append("Immediate win %d · dangerous plans avoided %d · sampled losses %d" % [
			metrics.lethal, metrics.avoided, metrics.risk])
		_describe_plans(sampled, plans, ranked, rng_state)
	return _known_moves(plans[ranked[0]])


func _rank_depth(plans: Array[Dictionary], ranked: Array[int], seed_value: int, depth: int) -> bool:
	var scores := PackedFloat64Array()
	var losses := PackedInt32Array()
	scores.resize(plans.size())
	losses.resize(plans.size())
	var samples := 1 if depth == 2 else _samples
	for sample: int in range(samples):
		for index: int in ranked:
			var plan: Dictionary = plans[index]
			var board: BattleState = plan["state"]
			var value: float
			if board.battle_over:
				value = _score(board, _root_side)
			else:
				var hidden := board.clone()
				var random := RandomNumberGenerator.new()
				random.seed = seed_value + sample + 1
				_sample_opponent(hidden.combatants[1 - _root_side], random)
				value = _search(hidden, int(plan["rng_state"]), depth - 1, -INF, INF)
			if _out_of_time():
				return false
			scores[index] += value
			losses[index] += int(value < -WIN)
		plans_evaluated = plans.size()
		ranked.sort_custom(func(a: int, b: int) -> bool:
			if losses[a] != losses[b]:
				return losses[a] < losses[b]
			return scores[a] > scores[b] if scores[a] != scores[b] else a < b
		)
		metrics.depth = depth
		metrics.samples = sample + 1
		metrics.risk = losses[ranked[0]]
		metrics.avoided = 0
		for index: int in ranked:
			metrics.avoided += int(losses[index] > int(metrics.risk))
	return true


# Search complete turns, alternating max and min. Each root plan needs its
# own exact sample score. Never cache a cutoff as an exact result.
func _search(board: BattleState, rng_state: int, depth: int, alpha: float, beta: float) -> float:
	var side := board.active_side
	var rng := RandomNumberGenerator.new()
	rng.state = rng_state
	BattleEngine.start_turn(board, side, rng)
	if board.battle_over or _out_of_time():
		return _score(board, _root_side)
	var key := hash([board.combatants, board.round_number, side, rng.state, depth])
	if _cache.has(key):
		metrics.cache_hits += 1
		return _cache[key]
	var maximizing := side == _root_side
	var count := Config.AI_REPLY_PLANS if depth > 1 or not maximizing else 1
	var reply_width := Config.AI_FOLLOWUP_BEAM if _limit >= 4000 and _fixed_budget else 2
	var replies := _turns(board, side, rng.state, reply_width, count)
	if replies.is_empty():
		return _score(board, _root_side)
	var lower := alpha
	var upper := beta
	var value := -INF if maximizing else INF
	for reply: Dictionary in replies:
		var next: BattleState = reply["state"]
		var score: float
		if next.battle_over or depth == 1 or _out_of_time():
			score = _score(next, _root_side)
		else:
			# Each reply owns a distinct child board and is visited only once.
			score = _search(next, int(reply["rng_state"]), depth - 1, alpha, beta)
		if maximizing:
			value = maxf(value, score)
			alpha = maxf(alpha, value)
		else:
			value = minf(value, score)
			beta = minf(beta, value)
		if alpha >= beta or (maximizing and value > WIN) or (not maximizing and value < -WIN):
			metrics.cutoffs += 1
			break
	if value > lower and value < upper and not _out_of_time():
		_cache[key] = value
	return value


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


func _turns(
	state: BattleState, side: int, rng_state: int, width: int, result_limit: int
) -> Array[Dictionary]:
	var initial_moves: Array[Dictionary] = []
	var open: Array[Dictionary] = [{
		"state": state, "moves": initial_moves, "known_count": 0, "kind": "save",
		"rng_state": rng_state, "setup": 0.0
	}]
	var finished: Array[Dictionary] = []
	for depth: int in range(Config.MAX_CARDS_PER_TURN + 2):
		var expanded: Array[Dictionary] = []
		var positions: Dictionary = {}
		for line: Dictionary in open:
			if _out_of_time():
				break
			var board: BattleState = line["state"]
			finished.append(_apply(line, side, {"type": "end_turn"}))
			var actor: Dictionary = board.combatants[side]
			var hand: Array = actor["hand"]
			var seen: Dictionary = {}
			# Basic Strike is free and can remove Evade before an expensive attack.
			for index: int in range(-1, hand.size()):
				if _out_of_time():
					break
				var move: Dictionary
				if index < 0:
					if not BattleEngine.can_basic_strike(board, side):
						continue
					move = {"type": "basic_strike"}
				else:
					var id: String = hand[index]
					if seen.has(id) or not BattleEngine.can_play_card(board, side, index, _cards):
						continue
					seen[id] = true
					move = {"type": "card", "index": index}
				var child := _apply(line, side, move)
				var next: BattleState = child["state"]
				if next.battle_over:
					if next.winner_side == side and (child["known_count"] == 0 or child["known_count"] == child["moves"].size()):
						var win: Array[Dictionary] = [child]
						return win
					finished.append(child)
					continue
				var key := hash([next.combatants, next.basic_strike_used_this_turn, child["rng_state"]])
				if not positions.has(key):
					expanded.append(child)
					positions[key] = true
				else:
					metrics.cache_hits += 1
		if expanded.is_empty():
			break
		open = _portfolio(expanded, width)
	var unique: Array[Dictionary] = []
	var results: Dictionary = {}
	for line: Dictionary in finished:
		var board: BattleState = line["state"]
		var key := hash([board.combatants, board.battle_over, board.winner_side, line["rng_state"]])
		if not results.has(key):
			results[key] = true
			unique.append(line)
	return _portfolio(unique, result_limit)


func _portfolio(lines: Array[Dictionary], limit: int) -> Array[Dictionary]:
	lines.sort_custom(_better)
	if lines.size() <= limit or limit == 1:
		lines.resize(mini(limit, lines.size()))
		return lines
	# Reserve room for a different approach without throwing out the top line.
	var kept: Array[Dictionary] = [lines[0]]
	var kinds: Dictionary = {}
	kinds[lines[0]["kind"]] = true
	var rest: Array[Dictionary] = []
	for i: int in range(1, lines.size()):
		var line: Dictionary = lines[i]
		if kept.size() < mini(4, limit) and not kinds.has(line["kind"]):
			kept.append(line)
			kinds[line["kind"]] = true
		else:
			rest.append(line)
		if kept.size() == limit:
			break
	for line: Dictionary in rest:
		if kept.size() >= limit:
			break
		kept.append(line)
	return kept


func _apply(line: Dictionary, side: int, move: Dictionary) -> Dictionary:
	_nodes += 1
	var original: BattleState = line["state"]
	var state := original.clone()
	# Restore each branch's stream before applying its action.
	_action_rng.state = line["rng_state"]
	var events: Array[BattleEvent]
	if move["type"] == "end_turn":
		# End-turn draws need no replanning. Skip only the presentation events.
		BattleEngine.end_turn(state, side, _action_rng, false)
	else:
		events = BattleEngine.apply_agent_action(state, side, move, _cards, _action_rng)
	var moves: Array[Dictionary] = line["moves"].duplicate()
	moves.append(move)
	var known_count: int = line["known_count"]
	var kind: String = line["kind"]
	var setup: float = line["setup"]
	if move["type"] == "card":
		if known_count == 0 and drew_card(events):
			known_count = moves.size()
		var actor: Dictionary = original.combatants[side]
		var card: CardDef = _cards[actor["hand"][move["index"]]]
		setup = Tactics.setup_value(actor, card, _cards)
		kind = "combo" if setup > 0.0 else Tactics.category(card)
		if card.school_id == "finger" and card.enemy_stacks > 0:
			kind = "control"
	elif move["type"] == "basic_strike" and kind == "save":
		kind = "attack"
	var score := _score(state, side)
	if not state.battle_over:
		score += 0.025 * setup * combo_priority
		if side != _root_side and kind == _prediction:
			score += 0.035
	return {"state": state, "moves": moves, "known_count": known_count, "kind": kind,
		"setup": setup, "rng_state": _action_rng.state, "score": score}


func _score(state: BattleState, side: int) -> float:
	if state.battle_over:
		return (10000.0 - state.turn_number) * (1.0 if state.winner_side == side else -1.0)
	var me: Dictionary = state.combatants[side]
	var foe: Dictionary = state.combatants[1 - side]
	var health := float(me["hp"]) / int(me["max_hp"])
	var opposing_health := float(foe["hp"]) / int(foe["max_hp"])
	var guard := float(me["shield"]) / int(me["max_hp"])
	var shield := guard - float(foe["shield"]) / int(foe["max_hp"])
	var status := Tactics.status_value(me, foe) - Tactics.status_value(foe, me)
	var my_qi := _usable_qi(me)
	var foe_qi := _usable_qi(foe)
	var qi := my_qi - foe_qi
	var objective := 0.0
	if side == _root_side:
		var combos := int(me["observed"]["combos"]) - int(_root_actor["observed"]["combos"])
		objective += 0.026 * combo_priority * combos
		match _prediction:
			"attack": objective += 0.3 * guard + 0.04 * SchoolCombat.stacks(me, "evade")
			"guard": objective += 0.3 * status + 0.05 * my_qi
			"saving", "setup": objective -= 0.14 * foe_qi + 0.18 * opposing_health
		if _root_actor["surge"] == "releasing":
			objective += 0.10 * int(me["last_heavy_turn"] == _root_actor["observed"]["turns"])
		elif _root_actor["surge"] == "broken":
			objective += 0.8 * guard + 0.08 * SchoolCombat.stacks(me, "evade")
		elif _root_actor["phase"] == Tactics.LAST_STAND:
			objective -= 0.65 * opposing_health
		elif _root_actor["phase"] == Tactics.PRESS:
			objective -= 0.35 * opposing_health
		elif _root_actor["phase"] == Tactics.PREPARE:
			objective += 0.6 * status + 0.25 * guard
		elif int(_root_actor["hp"]) * 4 <= int(_root_actor["max_hp"]):
			objective += 0.35 * guard
		else:
			objective += 0.01 * SchoolCombat.stacks(foe, SchoolCombat.enemy_status(me["main_school"]))
	return (
		_weights[0] * (health - opposing_health) + _weights[1] * shield + _weights[2] * qi * 0.5
		+ _weights[3] * status + _weights[4] * maxf(0.0, 0.25 - opposing_health)
		- _weights[5] * maxf(0.0, 0.25 - health) + objective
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
	return _nodes >= _limit or (not _fixed_budget and Time.get_ticks_msec() >= _deadline)


func _better(first: Dictionary, second: Dictionary) -> bool:
	return float(first["score"]) > float(second["score"])
