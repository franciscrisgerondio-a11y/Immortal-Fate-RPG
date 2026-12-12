extends SceneTree

# One process per matched deal. No saves, installed profiles or live controllers.
const Study = preload("res://tools/studyProfiles.gd")
const Tournament = preload("res://ai/tournament.gd")
var cards := preload("res://services/cardDatabase.gd").build_default_cards()
var audit := Tournament.new(cards)


func _init() -> void:
	var request: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(OS.get_cmdline_user_args()[0]))
	for row: Dictionary in request.assignments:
		var subject := Study.restore(row.subject, int(row.realm), request.profiles[row.group], cards)
		var opponent := Study.original(row.opponent, int(row.realm))
		if (subject == null or opponent == null or (int(row.seed) >> 40) not in [7, 8, 9, 11]
				or row.budget != ("check" if row.stage == "check" else "arena")
				or not GeneticAlgorithm.same_loadout(Study.original(row.subject, int(row.realm)), subject)):
			quit(1)
			return
		var result := _fight(row, subject, opponent)
		if result.is_empty():
			push_error("Incomplete or illegal game " + JSON.stringify(row))
			quit(1)
			return
		print("PLAYTEST ", JSON.stringify({"type": "battle", "assignment": row, "history": result}))
	quit(0)


func _agent(fighter: EnemyGenome, random: bool, budget: String) -> Agent:
	if random:
		return RandomAgent.new(cards)
	var agent := MinimaxAgent.new(cards, fighter.tactics)
	agent.configure_research(fighter, 80 if budget == "check" else 16000)
	return agent


func _fight(row: Dictionary, subject: EnemyGenome, opponent: EnemyGenome) -> Dictionary:
	var seat := int(row.seat)
	var left := subject if seat == 0 else opponent
	var right := opponent if seat == 0 else subject
	var rng := RandomNumberGenerator.new()
	rng.seed = int(row.seed)
	var board := audit.initial_board(right, left, rng, int(row.opener))
	var agents: Array[Agent] = [_agent(left, seat == 0 and row.group == "A", row.budget),
		_agent(right, seat == 1 and row.group == "A", row.budget)]
	var previous: BattleState
	var previous_rng: int
	var turns: Array[Dictionary] = []
	var missed := 0
	var avoidable := 0
	for turn: int in Config.AI_MAX_TURN_SAFETY:
		var side := board.active_side
		var log := {"side": side, "plays": [], "times_us": []}
		turns.append(log)
		BattleEngine.start_turn(board, side, rng)
		log.round = board.round_number
		if not board.battle_over:
			if side == seat:
				previous = board.clone()
				previous_rng = rng.state
			var events: Array[BattleEvent] = []
			if not _turn(agents[side], board, rng, log, events):
				return {}
			if side == seat and not board.battle_over:
				missed += int(audit.has_short_win(previous, 2))
			elif side != seat and previous != null and board.battle_over and board.winner_side != seat:
				avoidable += int(audit.could_survive(previous, previous_rng, events, seat))
		log.hp = [board.combatants[0].hp, board.combatants[1].hp]
		if board.battle_over:
			return {"turns": turns, "winner": board.winner_side, "rounds": board.round_number,
				"max_hp": [board.combatants[0].max_hp, board.combatants[1].max_hp],
				"observed": board.combatants[seat].observed, "missed": missed, "avoidable": avoidable,
				"wrath": int(board.round_number >= Config.WRATH_START_ROUND)}
	return {}


func _turn(agent: Agent, board: BattleState, rng: RandomNumberGenerator, log: Dictionary,
		events: Array[BattleEvent]) -> bool:
	var side := board.active_side
	for attempt: int in range(Config.MAX_CARDS_PER_TURN + 2):
		var start := Time.get_ticks_usec()
		var actions := agent.chooseTurn(board, rng)
		log.times_us.append(Time.get_ticks_usec() - start)
		var draw := false
		for move: Dictionary in actions:
			log.plays.append(board.combatants[side].hand[move.index] if move.type == "card" else move.type)
			var resolved := BattleEngine.apply_agent_action(board, side, move, cards, rng)
			if resolved.is_empty():
				return false
			events.append_array(resolved)
			if board.battle_over or board.active_side != side:
				return true
			draw = Agent.drew_card(resolved)
			if draw:
				break
		if not draw:
			log.plays.append("end_turn")
			events.append_array(BattleEngine.end_turn(board, side, rng))
			return board.battle_over or board.active_side != side
	return false
