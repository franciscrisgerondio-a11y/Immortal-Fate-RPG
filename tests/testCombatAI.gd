extends SceneTree

const Tactics = preload("res://ai/combatTactics.gd")
const Profiles = preload("res://ai/profiles.gd")
const Tournament = preload("res://ai/tournament.gd")
var cards: Dictionary
var rng := RandomNumberGenerator.new()
var failed := false


func _init() -> void:
	cards = preload("res://services/cardDatabase.gd").build_default_cards()
	rng.seed = 4921
	_patterns()
	_model()
	_boss()
	_safety()
	_offline()
	_simulated_end_turn()
	_research()
	quit(int(failed))


func check(ok: bool, label: String) -> void:
	failed = failed or not ok
	print(("PASS " if ok else "FAIL ") + label)


func duel(boss: bool = false) -> BattleState:
	var player := PlayerProfile.new()
	player.create_default()
	player.hp = player.get_max_hp()
	var board := BattleEngine.create_initial_state(player, Profiles.baseline("sword", 0, boss), cards, rng)
	BattleEngine.start_turn(board, 0, rng)
	return board


func _simulated_end_turn() -> void:
	var board := duel()
	var actor: Dictionary = board.combatants[0]
	actor.hand.clear()
	actor.discard_pile.append_array(actor.draw_pile)
	actor.draw_pile.clear()
	SchoolCombat.add(actor, "evade", 1, 1, 1)
	var branch := board.clone()
	check(not is_same(board.card_costs, branch.card_costs), "live cost tables are independent")
	branch.card_costs.make_read_only()
	var child := branch.clone()
	check(is_same(branch.card_costs, child.card_costs) and not board.card_costs.is_read_only(),
		"only the private frozen cost table is shared")
	var simulated_rng := RandomNumberGenerator.new()
	simulated_rng.state = rng.state
	var events := BattleEngine.end_turn(board, 0, rng)
	var quiet := BattleEngine.end_turn(child, 0, simulated_rng, false)
	check(Agent.drew_card(events) and quiet.is_empty() and child.combatants == board.combatants
		and child.active_side == board.active_side and child.turn_number == board.turn_number
		and rng.state == simulated_rng.state and branch.combatants[0].hand.is_empty(),
		"simulated end turn preserves reshuffle, draw, effects and RNG without emitting events")


func _patterns() -> void:
	var board := duel()
	var actor: Dictionary = board.combatants[0]
	var covered := true
	for school: String in SchoolCards.NAMES:
		var pair: Array = Tactics.SIGNATURES[school]
		var first: String = school + "_" + pair[0]
		actor.hand = [first, school + "_" + pair[1]]
		covered = covered and Tactics.setup_value(actor, cards[first], cards) > 1.0
		for realm: int in range(Config.REALM_COUNT):
			covered = covered and Profiles.valid(Profiles.baseline(school, realm), cards)
	check(covered, "twelve school libraries and 108 fallback decks")
	actor.hand = ["universal_qi_shield", "fist_s2"]
	check(Tactics.setup_value(actor, cards[actor.hand[0]], cards) > 0, "mixed-school Shield conversion")
	var target: Dictionary = board.combatants[1]
	SchoolCombat.add(target, "seal", 2, 6)
	var before := Tactics.status_value(actor, target)
	SchoolCombat.add(target, "seal", 1, 6)
	check(Tactics.status_value(actor, target) > before + 0.05, "Seal threshold changes position value")
	actor.hand = ["sword_a3", "sword_s3"]
	actor.qi = 8
	BattleEngine.play_card(board, 0, 0, cards, rng)
	BattleEngine.play_card(board, 0, 0, cards, rng)
	check(actor.observed.combos == 1 and actor.observed.finishers == 1, "actual landed combination counted")


func _model() -> void:
	var board := duel()
	var actor: Dictionary = board.combatants[0]
	actor.hand = ["universal_qi_shield", "universal_qi_shield"]
	actor.qi = 6
	for i: int in range(2):
		actor.cooldowns.clear()
		BattleEngine.play_card(board, 0, 0, cards, rng)
	check(Tactics.predict(actor) == "guard", "guard tendency from public actions")
	BattleEngine.end_turn(board, 0, rng)
	BattleEngine.start_turn(board, 1, rng)
	var agent := MinimaxAgent.new(cards, [], 1, true)
	agent.node_limit = 900
	agent.capture_breakdown = true
	var untouched := board.clone()
	var seed_before := rng.state
	var first := agent.chooseTurn(board, rng)
	var replay := agent.chooseTurn(board, rng)
	check(agent.metrics.prediction == "guard" and first == replay and board.combatants == untouched.combatants and rng.state == seed_before, "prediction, replay, no simulated observations leaked")
	check(agent.states_simulated <= 900 and agent.metrics.depth >= 2 and agent.decision_breakdown.size() >= 3, "bounded reply search and diagnostics")
	check(Tactics.predict(duel().combatants[0]) == "balanced", "model resets between duels")


func _boss() -> void:
	var board := duel(true)
	var boss: Dictionary = board.combatants[1]
	check(boss.phase == Tactics.PREPARE, "boss starts in preparation")
	BattleEngine.end_turn(board, 0, rng)
	BattleEngine.start_turn(board, 1, rng)
	BattleEngine.end_turn(board, 1, rng)
	BattleEngine.start_turn(board, 0, rng)
	check(Tactics.intent(boss).contains("Break"), "heavy art telegraphed for a response turn")
	var uninterrupted := board.clone()
	BattleEngine.end_turn(uninterrupted, 0, rng)
	BattleEngine.start_turn(uninterrupted, 1, rng)
	check(uninterrupted.combatants[1].surge == "releasing", "unbroken preparation reaches the attack turn")
	boss.shield = 0
	board.combatants[0].hand = ["sword_a3", "sword_a1"]
	board.combatants[0].qi = 6
	BattleEngine.play_card(board, 0, 0, cards, rng)
	BattleEngine.play_card(board, 0, 0, cards, rng)
	check(boss.surge == "broken" and Tactics.intent(boss).contains("Interrupted"), "real damage breaks preparation")
	boss.hp = int(boss.max_hp * 0.60)
	Tactics.update_phase(boss)
	check(boss.phase == Tactics.PRESS, "pressure phase")
	boss.hp = int(boss.max_hp * 0.25)
	Tactics.update_phase(boss)
	boss.hp = boss.max_hp
	Tactics.update_phase(boss)
	check(boss.phase == Tactics.LAST_STAND, "healing cannot reverse last stand")
	BattleEngine.start_turn(board, 1, rng)
	BattleEngine.end_turn(board, 1, rng)
	check(boss.surge == "idle", "interruption ends after boss turn")


func _safety() -> void:
	var board := duel()
	var foe: Dictionary = board.combatants[1]
	foe.shield = 0
	foe.hp = 1
	var agent := MinimaxAgent.new(cards, [], 1, true)
	agent.node_limit = 900
	var chosen := agent.chooseTurn(board, rng)
	var audit := Tournament.new(cards)
	check(chosen[0].type == "basic_strike" and agent.metrics.lethal == 1 and audit.has_short_win(board, 2), "verified lethal takes precedence")
	foe.hp = foe.max_hp
	foe.hand = []
	foe.draw_pile = []
	foe.discard_pile = []
	var me: Dictionary = board.combatants[0]
	me.hp = 25
	me.qi = 5
	me.hand = ["universal_qi_shield", "sword_a1"]
	me.play_limit = 1
	var defense := agent.chooseTurn(board, rng)
	check(defense.any(func(move: Dictionary) -> bool: return move.get("index", -1) == 0) and agent.metrics.avoided > 0, "Shield avoids fatal reply")
	# With no lethal reply, the same choice should depend on the chromosome.
	me.hp = me.max_hp
	var aggressive := MinimaxAgent.new(cards, [2.0, 0.1, 0.1, 0.1, 1.0, 1.0], 0, true)
	var defensive := MinimaxAgent.new(cards, [0.1, 2.0, 0.1, 0.1, 1.0, 1.0], 0, true)
	check(aggressive.chooseTurn(board, rng) != defensive.chooseTurn(board, rng), "different tactics change legal Minimax plans on the same board")
	var before := duel()
	BattleEngine.end_turn(before, 0, rng)
	BattleEngine.start_turn(before, 1, rng)
	before.combatants[1].hp = 25
	before.combatants[1].shield = 0
	before.combatants[1].hand = ["universal_qi_shield"]
	var actual := before.clone()
	var rng_before := rng.state
	BattleEngine.end_turn(actual, 1, rng)
	BattleEngine.start_turn(actual, 0, rng)
	var reply := BattleEngine.play_basic_strike(actual, 0)
	check(actual.battle_over and audit.could_survive(before, rng_before, reply), "audit detects a missed defense")


func _offline() -> void:
	var trainer := GeneticAlgorithm.new()
	trainer.pilot = true
	var start := Profiles.baseline("sword", 0)
	_seed_groups(start)
	var invalid := start.duplicate(true) as EnemyGenome
	invalid.tactics[0] = 1000.0
	check(not Profiles.valid(invalid, cards), "invalid tactical profile is rejected")
	var duplicate := start.duplicate(true) as EnemyGenome
	duplicate.deck.reverse()
	check(trainer.fingerprint(start) == trainer.fingerprint(duplicate), "deck order alone is not diversity")
	trainer.population_size = 3
	trainer.pairs = 1
	trainer.generations = 1
	trainer.training_nodes = 240
	var elites := trainer.evolve_population([start, duplicate], rng)
	check(elites.size() == 2 and trainer.reseeds > 0 and trainer.history[0].unique == 3, "duplicates reseeded before Minimax fitness")
	var location := "user://combat_test_%d.tres" % Time.get_ticks_usec()
	var saved := ResourceSaver.save(elites[0], location)
	var loaded := ResourceLoader.load(location, "", ResourceLoader.CACHE_MODE_IGNORE) as EnemyGenome if saved == OK else null
	check(Profiles.valid(loaded, cards) and trainer.fingerprint(loaded) == trainer.fingerprint(elites[0]), "offline champion resource round trip")
	if saved == OK:
		DirAccess.remove_absolute(location)
	var incumbent: Dictionary = trainer.history[0].best
	check(incumbent.games == 4 and incumbent.nodes > 0 and incumbent.decisions > 0 and incumbent.aborted == 0, "two paired deals, profiling and scoring")
	var candidate := incumbent.duplicate(true)
	candidate.score += 1.0
	check(Tournament.improves(candidate, incumbent, false), "accept strict fitness improvement")
	candidate.missed += 1
	check(not Tournament.improves(candidate, incumbent, false), "reject a tactical regression despite higher score")
	var safe := incumbent.duplicate(true)
	safe.score += 0.5
	check(Tournament.select_finalist([candidate, safe], incumbent, false) == 1, "validation selects the eligible finalist")
	check(Tournament.select_finalist([candidate, incumbent], incumbent, false) == -1, "retain incumbent if no safe improvement")
	candidate.missed -= 1
	candidate.aborted = 1
	check(not Tournament.improves(candidate, incumbent, false), "reject incomplete tournament")


func _research() -> void:
	var baseline := {"wins": 2, "games": 4, "aborted": 0}
	var better := {"wins": 3, "games": 4, "aborted": 0, "missed": 8}
	check(Tournament.win_rate(better) == 75.0 and Tournament.select_by_wins([better], baseline) == 0,
		"research selects by wins alone")
	check(Tournament.select_by_wins([baseline], baseline) == -1, "research keeps an incumbent on a tie")
	better.aborted = 1
	check(Tournament.select_by_wins([better], baseline) == -1, "research rejects incomplete games")
	var trainer := GeneticAlgorithm.new()
	trainer.win_rate_only = true
	for boss: bool in [false, true]:
		var fighter := Profiles.baseline("sword", 0, boss)
		var candidate := fighter.duplicate(true) as EnemyGenome
		trainer._mutate(candidate, cards, rng)
		check(candidate.tactics != fighter.tactics and GeneticAlgorithm.same_loadout(fighter, candidate),
			"research mutation changes weights only")
		candidate.beam_width -= 1
		check(not GeneticAlgorithm.same_loadout(fighter, candidate), "detect research beam drift")
		for budget: int in [900, 16000]:
			var agent := MinimaxAgent.new(cards, fighter.tactics)
			agent.configure_research(fighter, budget)
			agent.chooseTurn(duel(boss), rng)
			check(agent._fixed_budget and agent._deadline == 0 and agent._samples == 4
				and agent.beam_width == 12 and agent._limit == budget and agent.states_simulated <= budget
				and agent.metrics.depth <= 4, "fixed research limits for rivals and bosses")
	var live := MinimaxAgent.new(cards)
	live.chooseTurn(duel(), rng)
	check(not live._fixed_budget and live._deadline > 0 and live._limit == 20000
		and Config.AI_BUDGET_MSEC == 150, "live play keeps its timed search")


func _seed_groups(subject: EnemyGenome) -> void:
	var seen := {}
	var distinct := true
	var repeatable := true
	for pilot: bool in [true, false]:
		for split: int in [Tournament.Split.TRAIN, Tournament.Split.VALIDATION, Tournament.Split.TEST]:
			var generations := 30 if split == Tournament.Split.TRAIN else 1
			for generation: int in generations:
				var seeds := Tournament.seeds(42000, subject, split, pilot, 13, generation)
				repeatable = repeatable and seeds == Tournament.seeds(42000, subject, split, pilot, 13, generation)
				distinct = distinct and seeds.size() == (26 if pilot or generations > 1 else 52)
				for deal: int in seeds:
					distinct = distinct and not seen.has(deal)
					seen[deal] = true
	check(distinct, "training, validation, test and rehearsal deals never intersect")
	check(repeatable, "fixed experiment reproduces each deal")
	var original := Tournament.seeds(42000, subject, Tournament.Split.TEST, false, 13)
	var next := Tournament.seeds(42001, subject, Tournament.Split.TEST, false, 13)
	var boss := Profiles.baseline(subject.main_school, subject.realm, true)
	check(original != next and original != Tournament.seeds(42000, boss, Tournament.Split.TEST, false, 13),
		"root and role independently change the schedule")
