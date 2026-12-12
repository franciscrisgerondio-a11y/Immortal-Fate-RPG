extends RefCounted

# Offline only. The candidate always occupies the enemy seat. Swapping the
# opener keeps both deck shuffles and fighter identities stable across a pair.
var cards: Dictionary
var win_rate_only: bool
enum Split { TRAIN = 1, VALIDATION, TEST }
const SEED_VERSION := "combat-v1"
const BLOCK := 1 << 40
const TRAIN_DEALS := 2
const FULL_DEALS := 4
const PILOT_DEALS := 2


func _init(database: Dictionary, research: bool = false) -> void:
	cards = database
	win_rate_only = research


# Six disjoint blocks, even when the experiment seed or the GA budget changes.
# Opponent order repeats once per deal. Both openers share the same shuffle.
static func seeds(root: int, subject: EnemyGenome, split: Split, pilot: bool,
		panel_size: int, generation: int = 0) -> Array[int]:
	var block := int(split) + (3 if pilot else 0)
	var key := "%s/%d/%s/%d/%d/%d" % [SEED_VERSION, root, subject.main_school,
		subject.realm + 1, int(subject.is_boss), block]
	var start := key.sha256_text().left(10).hex_to_int()
	var repeats := TRAIN_DEALS if split == Split.TRAIN else (PILOT_DEALS if pilot else FULL_DEALS)
	var count := panel_size * repeats
	var result: Array[int] = []
	for i: int in count:
		result.append(block * BLOCK + (start + generation * count + i) % BLOCK)
	return result


static func opponent_ids(panel: Array[EnemyGenome]) -> Array[String]:
	var ids: Array[String] = []
	for entry: EnemyGenome in panel:
		ids.append(entry.id + "/" + entry.main_school + "/" + str(entry.is_boss))
	return ids


func evaluate(candidate: EnemyGenome, panel: Array[EnemyGenome], deals: Array[int], nodes: int) -> Dictionary:
	var totals := {"games": 0, "wins": 0, "first_wins": 0, "rounds": 0, "wrath": 0, "short": 0,
		"spent": 0, "overflow": 0, "finishers": 0, "combos": 0, "nodes": 0, "decisions": 0,
		"avoided": 0, "risk": 0, "lethal": 0, "missed": 0, "avoidable": 0, "shallow": 0}
	var times: Array[int] = []
	var openings: Dictionary = {}
	var matchups: Array[int] = []
	for i: int in deals.size():
		var before := int(totals.wins)
		for opener: int in range(2):
			var state := _spar(candidate, panel[i % panel.size()], deals[i], opener, nodes, totals, times, openings)
			if not state.battle_over:
				continue
			totals.games += 1
			totals.wins += int(state.winner_side == 1)
			totals.first_wins += int(state.winner_side == opener)
			totals.rounds += state.round_number
			totals.wrath += int(state.round_number >= Config.WRATH_START_ROUND)
			totals.short += int(state.round_number <= 1)
			var history: Dictionary = state.combatants[1]["observed"]
			for key: String in ["spent", "overflow", "finishers", "combos"]:
				totals[key] += history[key]
		matchups.append(int(totals.wins) - before)
	totals.matchups = matchups
	totals.openings = openings.size()
	totals.aborted = deals.size() * 2 - int(totals.games)
	times.sort()
	for percentile: int in [50, 95, 100]:
		totals["p%d_us" % percentile] = 0 if times.is_empty() else times[ceili(percentile * times.size() / 100.0) - 1]
	totals.score = win_rate(totals) if win_rate_only else fitness(totals, candidate.is_boss)
	return totals


func initial_board(candidate: EnemyGenome, opponent: EnemyGenome, rng: RandomNumberGenerator, opener: int) -> BattleState:
	var profile := PlayerProfile.new()
	profile.realm = opponent.realm
	profile.stage = opponent.stage
	profile.deck = opponent.deck
	profile.main_school = opponent.main_school
	profile.hp = profile.get_max_hp()
	var board := BattleEngine.create_initial_state(profile, candidate, cards, rng, opener)
	var fighter: Dictionary = board.combatants[0]
	var budget := float(fighter["base_b"])
	fighter["max_hp"] = DamagePipeline.compute_hp(budget, opponent.share_a)
	fighter["hp"] = fighter["max_hp"]
	fighter["shield"] = roundi(int(fighter["hp"]) * Config.SECOND_PLAYER_OPENING_SHIELD) if opener == 1 else 0
	fighter["atk"] = DamagePipeline.compute_atk(budget, opponent.share_b)
	fighter["def"] = DamagePipeline.compute_def(budget, opponent.share_c)
	fighter["qi_regen"] = DamagePipeline.compute_qi_regen(opponent.share_d)
	BattleEngine.Tactics.initialize(fighter, opponent.is_boss)
	return board


func _spar(candidate: EnemyGenome, opponent: EnemyGenome, seed_value: int, opener: int,
		nodes: int, totals: Dictionary, times: Array[int], openings: Dictionary) -> BattleState:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var board := initial_board(candidate, opponent, rng, opener)
	var agents: Array[MinimaxAgent] = []
	for genome: EnemyGenome in [opponent, candidate]:
		var samples := Config.AI_BOSS_SAMPLES if genome.is_boss else Config.AI_SAMPLES
		var agent := MinimaxAgent.new(cards, genome.tactics, samples if nodes >= Config.ARENA_AI_NODE_CAP else 1, true)
		if win_rate_only:
			agent.configure_research(genome, nodes)
		else:
			agent.configure(genome)
			agent.node_limit = nodes
		agent.record_decisions = true
		agents.append(agent)
	var previous: BattleState
	var previous_rng: int
	for turn: int in range(Config.AI_MAX_TURN_SAFETY):
		var side := board.active_side
		BattleEngine.start_turn(board, side, rng)
		if board.battle_over:
			break
		if side == 1:
			previous = board.clone()
			previous_rng = rng.state
		var events := agents[side].play_turn(board, cards, rng)
		if side == 1 and not board.battle_over:
			totals.missed += int(has_short_win(previous, 2))
		elif side == 0 and previous != null and board.battle_over and board.winner_side == 0:
			totals.avoidable += int(could_survive(previous, previous_rng, events))
		if side == 1 and turn < 2:
			var sequence := PackedStringArray()
			for event: BattleEvent in events:
				if event.type == "card_played" or event.card_id == "basic_strike":
					sequence.append(event.card_id)
			openings["/".join(sequence)] = true
		if board.battle_over:
			break
	for record: Dictionary in agents[1].decisions:
		times.append(record.elapsed_us)
		totals.decisions += 1
		totals.shallow += int(record.depth == 1 and not record.lethal)
		for key: String in ["nodes", "avoided", "risk", "lethal"]:
			totals[key] += record[key]
	return board


# Independent checks run only after moves have resolved. Neither check feeds
# the live policy. Never extend a winning line through an unknown draw.
func has_short_win(board: BattleState, remaining: int) -> bool:
	var side := board.active_side
	var hand: Array = board.combatants[side]["hand"]
	var rng := RandomNumberGenerator.new()
	rng.seed = 0
	for index: int in range(-1, hand.size()):
		var next := board.clone()
		var events := BattleEngine.play_basic_strike(next, side) if index < 0 else BattleEngine.play_card(next, side, index, cards, rng)
		if events.is_empty():
			continue
		if next.battle_over:
			if next.winner_side == side:
				return true
		elif remaining > 1 and not Agent.drew_card(events) and has_short_win(next, remaining - 1):
			return true
	return false


# Counterfactual: could passing or playing one card before passing survive
# the exact recorded response? An unavailable response is not proof of safety.
func could_survive(board: BattleState, rng_state: int, reply: Array[BattleEvent], side: int = 1) -> bool:
	var foe := 1 - side
	var hand: Array = board.combatants[side]["hand"]
	for index: int in range(-1, hand.size()):
		var next := board.clone()
		var rng := RandomNumberGenerator.new()
		rng.state = rng_state
		if index >= 0 and BattleEngine.play_card(next, side, index, cards, rng).is_empty():
			continue
		BattleEngine.end_turn(next, side, rng)
		BattleEngine.start_turn(next, foe, rng)
		var legal := true
		for event: BattleEvent in reply:
			if next.battle_over:
				break
			if event.type == "card_played":
				var response: Array = next.combatants[foe]["hand"]
				var slot := response.find(event.card_id)
				if slot < 0 or BattleEngine.play_card(next, foe, slot, cards, rng).is_empty():
					legal = false
					break
			elif event.card_id == "basic_strike" and BattleEngine.play_basic_strike(next, foe).is_empty():
				legal = false
				break
		if legal and not next.battle_over:
			return true
	return false


static func win_rate(result: Dictionary) -> float:
	if result.games <= 0 or result.aborted != 0 or result.wins < 0 or result.wins > result.games:
		return -1000.0
	return 100.0 * result.wins / result.games


static func select_by_wins(elites: Array, incumbent: Dictionary) -> int:
	if win_rate(incumbent) < 0:
		return -1
	var best: int = incumbent.wins
	var selected := -1
	for i: int in elites.size():
		if elites[i].games != incumbent.games or win_rate(elites[i]) < 0:
			return -1
		if elites[i].wins > best:
			selected = i
			best = elites[i].wins
	return selected


static func fitness(result: Dictionary, boss: bool) -> float:
	if result.games == 0 or result.aborted > 0:
		return -1000.0
	var games := float(result.games)
	var target := 0.65 if boss else 0.5
	var average := float(result.rounds) / games
	var pace := absf(average - clampf(average, 6, 12))
	var efficiency := float(result.spent) / maxi(1, result.spent + result.overflow)
	var combos := float(result.combos) / maxi(1, result.finishers)
	return (100.0 - 200.0 * absf(float(result.wins) / games - target)
		- 2.0 * pace - 20.0 * float(result.short + result.wrath) / games
		+ 4.0 * efficiency + 4.0 * combos + 4.0 * float(result.openings) / games
		- 5.0 * float(result.avoidable + result.missed) / games)


# Index in the validation results. Keep the incumbent on rejection or a tie.
static func select_finalist(elites: Array, incumbent: Dictionary, boss: bool) -> int:
	var selected := -1
	var high_score := float(incumbent.score)
	for i: int in elites.size():
		if improves(elites[i], incumbent, boss) and elites[i].score > high_score:
			selected = i
			high_score = elites[i].score
	return selected


static func improves(candidate: Dictionary, incumbent: Dictionary, boss: bool) -> bool:
	if candidate.aborted or incumbent.aborted or candidate.games <= 0 or candidate.games != incumbent.games:
		return false
	var target := 0.65 if boss else 0.5
	var games := float(candidate.games)
	if absf(float(candidate.wins) / games - target) > absf(float(incumbent.wins) / games - target) + 0.00001:
		return false
	for key: String in ["short", "wrath", "missed", "avoidable"]:
		if candidate[key] > incumbent[key]:
			return false
	return candidate.score > incumbent.score + 0.00001
