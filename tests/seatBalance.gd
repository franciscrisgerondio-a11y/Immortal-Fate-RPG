extends SceneTree


func _init() -> void:
	var options: Dictionary = {"policy": "random", "pairs": "20", "seed": "42000", "realms": "", "school": "", "matchups": "false"}
	for argument: String in OS.get_cmdline_user_args():
		var pair: PackedStringArray = argument.trim_prefix("--").split("=", true, 1)
		if pair.size() != 2 or not options.has(pair[0]):
			push_error("Use --policy, --pairs, --seed, --realms, --school or --matchups with =value.")
			quit(1)
			return
		options[pair[0]] = pair[1]
	var policy: String = options["policy"]
	var school: String = options["school"]
	var matchups: bool = options["matchups"] == "true"
	var pairs: int = options["pairs"].to_int()
	var realms: Array[int] = []
	if options["realms"].is_empty():
		for realm: int in range(1, Config.REALM_COUNT + 1):
			realms.append(realm)
	else:
		for realm_text: String in options["realms"].split(","):
			var realm: int = realm_text.to_int()
			if not realm_text.is_valid_int() or realm < 1 or realm > Config.REALM_COUNT or realm in realms:
				push_error("Give distinct one-based realm numbers separated by commas.")
				quit(1)
				return
			realms.append(realm)
	if not options["pairs"].is_valid_int() or pairs < 1 or not options["seed"].is_valid_int() \
			or policy not in ["random", "search", "minimax"] or (not school.is_empty() and school not in SchoolCards.NAMES) \
			or options["matchups"] not in ["true", "false"] or (matchups and not school.is_empty()):
		push_error("Expected positive pairs, integer seed, policy random/search/minimax and an existing school.")
		quit(1)
		return
	var cards: Dictionary = preload("res://services/cardDatabase.gd").build_default_cards()
	var agent: Agent = RandomAgent.new(cards) if policy == "random" else MinimaxAgent.new(
		cards, [], 0 if policy == "search" else Config.AI_SAMPLES, true
	)
	var seed_value: int = options["seed"].to_int()
	print("%s policy · %d paired seeds from %d · opening Shield %.0f%%" % [
		policy, pairs, seed_value, Config.SECOND_PLAYER_OPENING_SHIELD * 100.0,
	])
	if matchups:
		quit(0 if _run_matchups(realms, seed_value, pairs, agent, cards) else 1)
		return
	print("Realm,School,First wins,Completed,First win %,47–53% target,Distinct opener sequences,Repeated action turns,Action turns")
	var total: Vector4i = Vector4i.ZERO
	for realm: int in realms:
		for school_id: String in SchoolCards.NAMES:
			if school.is_empty() or school_id == school:
				total += _run_group(realm, school_id, seed_value, pairs, agent, cards)
	print("Total: first player %d/%d (%.1f%%) · repeated action turns %d/%d" % [
		total.x, total.y, 100.0 * total.x / maxi(1, total.y), total.z, total.w,
	])
	quit(0 if total.y > 0 else 1)


func _run_group(
	realm: int, school: String, seed_value: int, pairs: int, agent: Agent, cards: Dictionary,
	opponent: String = "", standings: Dictionary = {}
) -> Vector4i:
	var profile: PlayerProfile = PlayerProfile.new()
	profile.realm = realm - 1
	profile.main_school = school
	profile.hp = profile.get_max_hp()
	profile.deck = RealmPreview.make_deck(school, profile.realm)
	var enemy: EnemyGenome = EnemyGenome.new()
	enemy.realm = profile.realm
	enemy.main_school = school if opponent.is_empty() else opponent
	enemy.deck = RealmPreview.make_deck(enemy.main_school, profile.realm)
	var openings: Dictionary = {}
	var totals: Vector4i = Vector4i.ZERO
	for offset: int in range(pairs):
		for opener: int in range(2):
			var rng: RandomNumberGenerator = RandomNumberGenerator.new()
			rng.seed = seed_value + offset
			var state: BattleState = BattleEngine.create_initial_state(profile, enemy, cards, rng, opener)
			var seen: Array[Dictionary] = [{}, {}]
			for turn: int in range(Config.AI_MAX_TURN_SAFETY):
				var side: int = state.active_side
				BattleEngine.start_turn(state, side, rng)
				if state.battle_over:
					break
				var events: Array[BattleEvent] = agent.play_turn(state, cards, rng)
				var sequence: String = _sequence(events) if opponent.is_empty() else ""
				if turn == 0:
					openings[sequence] = true
				if not sequence.is_empty():
					totals.z += int(seen[side].has(sequence))
					totals.w += 1
					seen[side][sequence] = true
				if state.battle_over:
					break
			if state.battle_over:
				totals.x += int(state.winner_side == opener)
				totals.y += 1
				if not opponent.is_empty():
					standings[school] += Vector2i(int(state.winner_side == 0), 1)
					standings[opponent] += Vector2i(int(state.winner_side == 1), 1)
	if not opponent.is_empty():
		return totals
	var rate: float = 100.0 * totals.x / maxi(1, totals.y)
	print("%d,%s,%d,%d,%.1f,%s,%d,%d,%d" % [
		realm, school, totals.x, totals.y, rate, "in range" if rate >= 47.0 and rate <= 53.0 else "outside",
		openings.size(), totals.z, totals.w,
	])
	return totals


func _run_matchups(realms: Array[int], seed_value: int, pairs: int, agent: Agent, cards: Dictionary) -> bool:
	var schools: Array = SchoolCards.NAMES.keys()
	var completed: int = 0
	print("Realm,School,Wins,Completed,Win %")
	for realm: int in realms:
		var standings: Dictionary = {}
		for school: String in schools:
			standings[school] = Vector2i.ZERO
		for school: String in schools:
			for opponent: String in schools:
				if school == opponent:
					continue
				completed += _run_group(realm, school, seed_value, pairs, agent, cards, opponent, standings).y
		for school: String in schools:
			var result: Vector2i = standings[school]
			print("%d,%s,%d,%d,%.1f" % [realm, school, result.x, result.y, 100.0 * result.x / maxi(1, result.y)])
	var expected: int = realms.size() * schools.size() * (schools.size() - 1) * pairs * 2
	print("Completed %d/%d cross-school duels" % [completed, expected])
	return completed == expected


func _sequence(events: Array[BattleEvent]) -> String:
	var actions: PackedStringArray = []
	for event: BattleEvent in events:
		if event.type == "card_played" or event.card_id == "basic_strike":
			actions.append(event.card_id)
	return "/".join(actions)
