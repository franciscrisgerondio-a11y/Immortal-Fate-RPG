extends SceneTree


func _init() -> void:
	var cards: Dictionary = preload("res://services/cardDatabase.gd").build_default_cards()
	var count: int = 0
	var passed: bool = true
	for card: CardDef in cards.values():
		if SchoolCards.NAMES.has(card.school_id):
			count += 1
			if card.is_stub or PowerBudget.loadout(card) > PowerBudget.allowance(card) + 0.01:
				print("FAIL: card budget ", card.id, " ", PowerBudget.loadout(card), "/", PowerBudget.allowance(card))
				passed = false
	passed = count == 144 and passed
	print("%s: school cards (%d)" % ["PASS" if passed else "FAIL", count])

	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 12345
	var profile: PlayerProfile = PlayerProfile.new()
	profile.create_default()
	for realm: int in range(1, Config.REALM_COUNT):
		profile.realm = realm
		RealmPreview.apply_unlocks(profile)
		profile.hp = profile.get_max_hp()
		var guardian: EnemyGenome = RealmPreview.guardian(realm)
		var valid: Dictionary = DeckRules.validate(guardian.deck, guardian.realm, cards)
		var state: BattleState = BattleEngine.create_initial_state(profile, guardian, cards, rng)
		BattleEngine.start_turn(state, 1, rng)
		var agent: MinimaxAgent = MinimaxAgent.new(cards, guardian.tactics, Config.AI_BOSS_SAMPLES)
		var actions: Array[Dictionary] = agent.chooseTurn(state, rng)
		var realm_ok: bool = guardian.is_boss and guardian.realm == realm and bool(valid["ok"]) and not actions.is_empty()
		realm_ok = realm_ok and _replay(state, cards, actions, rng)
		print("%s: %s" % ["PASS" if realm_ok else "FAIL", guardian.display_name])
		if not realm_ok:
			print(valid["errors"])
		passed = realm_ok and passed
	var rival: EnemyGenome = GeneticAlgorithm.new().preview_rival(0, "sword", rng)
	var shares: Array[float] = [rival.share_a, rival.share_b, rival.share_c, rival.share_d]
	var total: float = 0.0
	var legal_shares: bool = rival.evolved
	for share: float in shares:
		total += share
		legal_shares = legal_shares and share >= 0.15 and share <= 0.40
	legal_shares = legal_shares and is_equal_approx(total, 1.0)
	print("%s: generated rival stat shares" % ["PASS" if legal_shares else "FAIL"])
	var mechanics: bool = _check_choices() and _check_mulligan(cards)
	print("%s: gate choices and opening mulligan" % ("PASS" if mechanics else "FAIL"))
	quit(0 if passed and legal_shares and mechanics else 1)


func _check_choices() -> bool:
	var profile: PlayerProfile = PlayerProfile.new()
	profile.create_default()
	if RealmPreview.can_choose(profile, "Heavenly"):
		return false
	for element: String in RealmPreview.QI_TYPES:
		profile.add_item("qi_" + element.to_lower(), 1)
	for treasure: String in RealmPreview.TREASURES:
		profile.add_item(treasure, 1)
	if not RealmPreview.can_choose(profile, "Heavenly"):
		return false
	profile.next_gate_choice = "Heavenly"
	RealmPreview.commit_next_path(profile)
	return (
		profile.realm_choices.get("1") == "Heavenly"
		and is_equal_approx(profile.path_bonus, 0.10)
		and profile.get_item_count("qi_fire") == 0
		and profile.get_item_count(RealmPreview.TREASURES[0]) == 0
	)


func _check_mulligan(cards: Dictionary) -> bool:
	var profile: PlayerProfile = PlayerProfile.new()
	profile.create_default()
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 42
	var state: BattleState = BattleEngine.create_initial_state(profile, RealmPreview.guardian(1), cards, rng)
	BattleEngine.start_turn(state, 0, rng)
	var hand: Array = state.combatants[0]["hand"]
	var count: int = hand.size()
	var selected: Array[int] = [0, 1]
	BattleEngine.mulligan(state, 0, selected, rng)
	return not BattleEngine.can_mulligan(state, 0) and hand.size() == count


func _replay(
	state: BattleState, cards: Dictionary, actions: Array[Dictionary], rng: RandomNumberGenerator
) -> bool:
	for action: Dictionary in actions:
		match str(action["type"]):
			"card":
				var index: int = int(action["index"])
				if not BattleEngine.can_play_card(state, 1, index, cards):
					return false
				BattleEngine.play_card(state, 1, index, cards, rng)
			"basic_strike":
				if not BattleEngine.can_basic_strike(state, 1):
					return false
				BattleEngine.play_basic_strike(state, 1)
			"meditate":
				BattleEngine.play_meditate(state, 1, rng)
			"end_turn":
				BattleEngine.end_turn(state, 1)
	return state.battle_over or state.active_side == 0
