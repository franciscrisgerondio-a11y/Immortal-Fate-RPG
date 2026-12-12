extends SceneTree

# Run manually with --headless --path . --script res://Papers/search_probe.gd.
# Each policy receives the same state. No actions are applied to the live game.
const Profiles = preload("res://ai/profiles.gd")


func _init() -> void:
	var cards: Dictionary = preload("res://services/cardDatabase.gd").build_default_cards()
	var schools := SchoolCards.NAMES.keys()
	print("school,foe,realm,seed,mode,depth,samples,nodes,cutoffs,reuse,plans,elapsed_us,prefix")
	for realm: int in [0, 6]:
		for i: int in range(schools.size()):
			var fighter := Profiles.baseline(schools[i], realm)
			var profile := PlayerProfile.new()
			profile.create_default()
			profile.realm = realm
			profile.main_school = schools[(i + 5) % schools.size()]
			profile.deck = RealmPreview.make_deck(profile.main_school, realm)
			profile.hp = profile.get_max_hp()
			var rng := RandomNumberGenerator.new()
			rng.seed = 42000 + realm * 100 + i
			var board := BattleEngine.create_initial_state(profile, fighter, cards, rng, 0)
			# One full round of Basic Strikes and a third Strike before the decision.
			for side: int in [0, 1, 0]:
				BattleEngine.start_turn(board, side, rng)
				BattleEngine.play_basic_strike(board, side)
				BattleEngine.end_turn(board, side, rng)
			BattleEngine.start_turn(board, 1, rng)
			if board.battle_over:
				quit(1)
				return
			for mode: String in ["training", "campaign", "validation"]:
				var agent := MinimaxAgent.new(cards, fighter.tactics, 1 if mode == "training" else Config.AI_SAMPLES, mode != "campaign")
				agent.configure(fighter)
				if mode == "training":
					agent.node_limit = 900
				var start := Time.get_ticks_usec()
				var moves := agent.chooseTurn(board, rng)
				var elapsed := Time.get_ticks_usec() - start
				var prefix := PackedStringArray()
				var replay := board.clone()
				var copy := RandomNumberGenerator.new()
				copy.state = rng.state
				for action: Dictionary in moves:
					prefix.append(replay.combatants[1].hand[action.index] if action.type == "card" else action.type)
					if BattleEngine.apply_agent_action(replay, 1, action, cards, copy).is_empty():
						quit(1)
						return
				var m := agent.metrics
				print("%s,%s,%d,%d,%s,%d,%d,%d,%d,%d,%d,%d,%s" % [fighter.main_school, profile.main_school, realm + 1, rng.seed, mode, m.depth, m.samples, agent.states_simulated, m.cutoffs, m.cache_hits, agent.plans_evaluated, elapsed, "/".join(prefix)])
	quit(0)
