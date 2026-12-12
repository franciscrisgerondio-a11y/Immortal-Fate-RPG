extends SceneTree

# Fingerprint decisions and search work separately from noisy wall-clock times.
const Profiles = preload("res://ai/profiles.gd")
const Tournament = preload("res://ai/tournament.gd")
# Recorded with the unoptimized agent at 3789ff7, Godot 4.7.2.
const REFERENCE := "fba5e0ff5596b133c5a872a07961827b385e3aeac2d9813294be0625112f7477"


func _init() -> void:
	var cards := preload("res://services/cardDatabase.gd").build_default_cards()
	var tournament := Tournament.new(cards)
	var trace: Array = []
	var elapsed := 0
	var nodes := 0
	var schools := SchoolCards.NAMES.keys()
	for i: int in schools.size():
		var realm := 4 * (i % 3)
		var school: String = schools[i]
		var other := Profiles.baseline(schools[(i + 5) % schools.size()], realm)
		for seat: int in 2:
			var fighter := Profiles.baseline(school, realm, seat == 1)
			var rng := RandomNumberGenerator.new()
			rng.seed = 53100 + 2 * i + seat
			var board := tournament.initial_board(fighter if seat else other, other if seat else fighter, rng, seat)
			BattleEngine.start_turn(board, seat, rng)
			var actor: Dictionary = board.combatants[seat]
			if fighter.is_boss:
				actor.hp = ceili(actor.max_hp * 0.28)
				BattleEngine.Tactics.update_phase(actor)
			var snapshot := board.clone()
			var original_rng := rng.state
			var samples := Config.AI_BOSS_SAMPLES if fighter.is_boss else Config.AI_SAMPLES
			var agent := MinimaxAgent.new(cards, fighter.tactics, samples, true)
			agent.configure(fighter)
			for limit: int in [260, Config.ARENA_AI_NODE_CAP]:
				agent.node_limit = limit
				var start := Time.get_ticks_usec()
				var moves := agent.chooseTurn(board, rng)
				elapsed += Time.get_ticks_usec() - start
				nodes += agent.states_simulated
				if (agent.states_simulated > limit or rng.state != original_rng
						or board.combatants != snapshot.combatants
						or board.card_costs != snapshot.card_costs or board.card_costs.is_read_only()):
					push_error("Search exceeded its budget or changed live state for " + school)
					quit(1)
					return
				trace.append([school, seat, limit, moves, agent.metrics, agent.plans_evaluated])
	var digest := JSON.stringify(trace).sha256_text()
	print("%d decisions, %d simulated actions, %d us, SHA-256 %s" % [trace.size(), nodes, elapsed, digest])
	if digest != REFERENCE:
		push_error("Fixed-budget search differs from the reference")
	quit(int(digest != REFERENCE))
