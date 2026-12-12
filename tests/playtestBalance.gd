extends SceneTree

# Fixed-budget, paired-seed matchups. The first seat is not always the opener.
var cards := preload("res://services/cardDatabase.gd").build_default_cards()
var agents: Array[MinimaxAgent] = []
var games := 0
var decisions := 0
var replies := 0


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 5:
		push_error("Expected realm, mirror pairs, cross-school pairs, seed and node limit.")
		quit(1)
		return
	for value: String in args:
		if not value.is_valid_int():
			quit(1)
			return
	var realm := int(args[0]) - 1
	var mirrors := int(args[1])
	var cross := int(args[2])
	var first_seed := int(args[3])
	var nodes := int(args[4])
	if realm < 0 or realm >= Config.REALM_COUNT or mini(mirrors, cross) < 1 or nodes < 1:
		quit(1)
		return
	for seat: int in 2:
		var agent := MinimaxAgent.new(cards, [], Config.AI_SAMPLES if nodes >= Config.ARENA_AI_NODE_CAP else 1, true)
		agent.node_limit = nodes
		if nodes < 400:
			agent.beam_width = 6
		agent.record_decisions = true
		agents.append(agent)
	var schools := SchoolCards.NAMES.keys()
	for i: int in schools.size():
		for j: int in range(i, schools.size()):
			var pairs := mirrors if i == j else cross
			if not _series(realm, schools[i], schools[j], first_seed, pairs):
				push_error("Incomplete or asymmetric series %s / %s" % [schools[i], schools[j]])
				quit(1)
				return
	print("PLAYTEST ", JSON.stringify({"type": "balance", "realm": realm + 1, "games": games,
		"decisions": decisions, "reply_searches": replies, "nodes": nodes, "seed": first_seed}))
	quit(0 if replies > 0 else 1)


func _series(realm: int, left: String, right: String, first_seed: int, pairs: int) -> bool:
	var player := PlayerProfile.new()
	player.realm = realm
	player.main_school = left
	player.deck = RealmPreview.make_deck(left, realm)
	player.hp = player.get_max_hp()
	var foe := EnemyGenome.new()
	foe.realm = realm
	foe.main_school = right
	foe.deck = RealmPreview.make_deck(right, realm)
	for deck: Array[String] in [player.deck, foe.deck]:
		if not DeckRules.validate(deck, realm, cards)["ok"]:
			return false
	var row := {"type": "series", "realm": realm + 1, "left": left, "right": right,
		"games": 0, "first": 0, "left_wins": 0, "rounds": 0, "cards": {}, "paired_first": []}
	for offset: int in pairs:
		var before: int = row.first
		for opener: int in 2:
			var rng := RandomNumberGenerator.new()
			rng.seed = first_seed + offset
			var state := BattleEngine.create_initial_state(player, foe, cards, rng, opener)
			for key: String in ["max_hp", "atk", "def", "qi_regen", "max_qi"]:
				if state.combatants[0][key] != state.combatants[1][key]:
					push_error("Unequal " + key)
					return false
			var played: Array[Dictionary] = [{}, {}]
			for turn: int in Config.AI_MAX_TURN_SAFETY:
				var side := state.active_side
				BattleEngine.start_turn(state, side, rng)
				if state.battle_over:
					break
				var agent := agents[side]
				agent.decisions.clear()
				for event: BattleEvent in agent.play_turn(state, cards, rng):
					if event.type == "card_played":
						played[side][event.card_id] = true
				for record: Dictionary in agent.decisions:
					decisions += 1
					replies += int(record.depth >= 2)
				if state.battle_over:
					break
			if not state.battle_over:
				return false
			for seat: int in 2:
				for id: String in played[seat]:
					var stats: Array = row.cards.get_or_add(id, [0, 0])
					stats[0] += 1
					stats[1] += int(state.winner_side == seat)
			games += 1
			row.games += 1
			row.first += int(state.winner_side == opener)
			row.left_wins += int(state.winner_side == 0)
			row.rounds += state.round_number
		row.paired_first.append(row.first - before)
	print("PLAYTEST ", JSON.stringify(row))
	return true
