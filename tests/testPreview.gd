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
	passed = _check_school_combos(cards) and passed
	passed = _check_stack_edge_cases(cards) and passed
	passed = _check_school_passives(cards) and passed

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
		var events: Array[BattleEvent] = agent.play_turn(state, cards, rng)
		var realm_ok: bool = guardian.is_boss and guardian.realm == realm and bool(valid["ok"]) and not events.is_empty()
		realm_ok = realm_ok and (state.battle_over or state.active_side == 0)
		print("%s: %s" % ["PASS" if realm_ok else "FAIL", guardian.display_name])
		if not realm_ok:
			print(valid["errors"])
		passed = realm_ok and passed
	var rival: EnemyGenome = preload("res://ai/profiles.gd").random_rival(0, "sword", rng, cards)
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


func _check_school_combos(cards: Dictionary) -> bool:
	var passed: bool = true
	var rng := RandomNumberGenerator.new()
	rng.seed = 3980
	for school: String in SchoolCards.NAMES:
		var ready: BattleState = _school_duel(cards, school, rng)
		var strike: BattleEvent = BattleEngine.play_basic_strike(ready.clone(), 0)[0]
		var configured: BattleState = ready.clone()
		var starter: int = _test_cast(configured, cards, school + "_a1", rng)
		starter += _test_cast(configured, cards, school + "_a3", rng)
		var key: String = SchoolCombat.enemy_status(school)
		var first_art: CardDef = cards[school + "_a1"]
		var barrage: CardDef = cards[school + "_a3"]
		var applied: int = first_art.enemy_stacks + barrage.enemy_stacks
		var combo_ok: bool = starter > 0 and SchoolCombat.stacks(configured.combatants[1], key) == applied
		var after: BattleState = configured.clone()
		_test_cast(after, cards, school + "_s3", rng)
		combo_ok = combo_ok and SchoolCombat.stacks(after.combatants[1], key) == applied - 2
		var evaded: BattleState = configured.clone()
		SchoolCombat.add(evaded.combatants[1], "evade", 1, 1)
		combo_ok = combo_ok and _test_cast(evaded, cards, school + "_s3", rng) == 0
		combo_ok = combo_ok and SchoolCombat.stacks(evaded.combatants[1], key) == applied
		for slot: String in ["s3", "s1", "s4", "s6", "d1", "d2"]:
			var id: String = school + "_" + slot
			var clean: int = _test_cast(ready.clone(), cards, id, rng)
			var primed: int = _test_cast(configured.clone(), cards, id, rng)
			if clean <= strike.amount or primed <= clean:
				print("FAIL: %s damage basic=%d clean=%d primed=%d" % [id, strike.amount, clean, primed])
				combo_ok = false
		var three_hit: int = _test_cast(ready.clone(), cards, school + "_a3", rng)
		for divine: String in ["d1", "d2"]:
			combo_ok = combo_ok and _test_cast(ready.clone(), cards, school + "_" + divine, rng) > three_hit
		combo_ok = combo_ok and _test_cast(ready.clone(), cards, school + "_s2", rng) > strike.amount
		for realm: int in range(Config.REALM_COUNT):
			var deck: Dictionary = DeckRules.validate(RealmPreview.make_deck(school, realm), realm, cards)
			if not deck["ok"]:
				print("FAIL: %s Realm %d preset %s" % [school, realm + 1, deck["errors"]])
				combo_ok = false
		print("%s: %s builders, finishers and preset decks" % ["PASS" if combo_ok else "FAIL", school])
		passed = passed and combo_ok
	return passed


func _school_duel(cards: Dictionary, school: String, rng: RandomNumberGenerator) -> BattleState:
	var profile := PlayerProfile.new()
	profile.realm = 7
	profile.main_school = school
	profile.hp = profile.get_max_hp()
	profile.deck = RealmPreview.make_deck(school, profile.realm)
	var enemy := EnemyGenome.new()
	enemy.realm = profile.realm
	enemy.main_school = school
	enemy.deck = profile.deck.duplicate()
	var state: BattleState = BattleEngine.create_initial_state(profile, enemy, cards, rng)
	state.combatants[0]["cooldowns"].clear()
	state.combatants[1]["shield"] = 0
	return state


func _test_cast(state: BattleState, cards: Dictionary, id: String, rng: RandomNumberGenerator) -> int:
	var caster: Dictionary = state.combatants[0]
	caster["hand"] = [id]
	caster["qi"] = caster["max_qi"]
	var damage: int = 0
	for event: BattleEvent in BattleEngine.play_card(state, 0, 0, cards, rng):
		if event.type == "damage":
			damage += event.amount
	return damage


func _check_stack_edge_cases(cards: Dictionary) -> bool:
	var rng := RandomNumberGenerator.new()
	rng.seed = 4139
	var water: BattleState = _school_duel(cards, "water", rng)
	_test_cast(water, cards, "water_a1", rng)
	_test_cast(water, cards, "water_a3", rng)
	_test_cast(water, cards, "water_d1", rng)
	var victim: Dictionary = water.combatants[1]
	var freeze_ok: bool = SchoolCombat.stacks(victim, "frost") == 5 and SchoolCombat.stacks(victim, "freeze") == 1
	_test_cast(water, cards, "water_s6", rng)
	freeze_ok = freeze_ok and SchoolCombat.stacks(victim, "frost") == 5
	var thunder: BattleState = _school_duel(cards, "thunder", rng)
	_test_cast(thunder, cards, "thunder_a1", rng)
	_test_cast(thunder, cards, "thunder_a3", rng)
	var shock_ok: bool = SchoolCombat.stacks(thunder.combatants[1], "shock") == 4
	var shocked: BattleEvent = BattleEngine.play_basic_strike(thunder, 0)[0]
	var normal: BattleEvent = BattleEngine.play_basic_strike(_school_duel(cards, "thunder", rng), 0)[0]
	shock_ok = shock_ok and shocked.amount > normal.amount and SchoolCombat.stacks(thunder.combatants[1], "shock") == 0
	var fist: BattleState = _school_duel(cards, "fist", rng)
	var bare: int = _test_cast(fist.clone(), cards, "fist_s2", rng)
	fist.combatants[0]["shield"] = fist.combatants[1]["max_hp"]
	var shield_ok: bool = _test_cast(fist, cards, "fist_s2", rng) > bare and int(fist.combatants[0]["shield"]) > 0
	var sword: BattleState = _school_duel(cards, "sword", rng)
	sword.combatants[0]["dao_used"] = true
	var unprimed: int = _test_cast(sword.clone(), cards, "sword_s2", rng)
	_test_cast(sword, cards, "sword_a1", rng)
	_test_cast(sword, cards, "sword_a2", rng)
	var intent_ok: bool = SchoolCombat.stacks(sword.combatants[0], "intent") == 3
	intent_ok = _test_cast(sword, cards, "sword_s2", rng) > unprimed and intent_ok
	intent_ok = intent_ok and SchoolCombat.stacks(sword.combatants[0], "intent") == 0
	var assured: BattleState = _school_duel(cards, "thunder", rng)
	assured.combatants[0]["atk"] *= 40
	var damage: int = _test_cast(assured, cards, "thunder_d2", rng)
	var cap_ok: bool = damage == floori(int(assured.combatants[1]["max_hp"]) * Config.PER_CARD_HP_CAP_RATIO)
	var finger: BattleState = _school_duel(cards, "finger", rng)
	_test_cast(finger, cards, "finger_a1", rng)
	_test_cast(finger, cards, "finger_a3", rng)
	var sealed: Dictionary = finger.combatants[1]
	sealed["qi"] = 5
	SchoolCombat.start_turn(sealed)
	var seal_ok: bool = int(sealed["qi"]) == 4 and SchoolCombat.stacks(sealed, "seal") == 0
	SchoolCombat.start_turn(sealed)
	seal_ok = seal_ok and int(sealed["qi"]) == 4
	var edge_checks: Dictionary = {"Freeze preserves Frost": freeze_ok, "Shock discharges on Basic Strike": shock_ok,
		"Shield Burst retains excess Shield": shield_ok, "Intent Release spends starter Intent": intent_ok,
		"true damage observes the cap": cap_ok, "Seal decay limits repeated Qi drain": seal_ok}
	for check: String in edge_checks:
		print("%s: %s" % ["PASS" if edge_checks[check] else "FAIL", check])
	return freeze_ok and shock_ok and shield_ok and intent_ok and cap_ok and seal_ok


func _check_school_passives(cards: Dictionary) -> bool:
	var rng := RandomNumberGenerator.new()
	rng.seed = 8181
	var fist := _school_duel(cards, "fist", rng)
	var fighter: Dictionary = fist.combatants[0]
	fighter["dao_used"] = true
	var dealt := _test_cast(fist, cards, "fist_a3", rng)
	var shield_ok: bool = dealt > 0 and fighter["shield"] == roundi(dealt * 0.10)
	var wood := _school_duel(cards, "wood", rng)
	var gardener: Dictionary = wood.combatants[0]
	var target: Dictionary = wood.combatants[1]
	gardener["max_hp"] = 1000
	gardener["hp"] = 950
	SchoolCombat.add(gardener, "bloom", 4, 5)
	SchoolCombat.start_turn(gardener)
	target["max_hp"] = 1000
	target["hp"] = 1000
	target["shield"] = 5
	SchoolCombat.add(target, "poison", 3, 8)
	SchoolCombat.tick_damage(target, gardener, 100)
	var growth_ok: bool = gardener["hp"] == 980 and target["hp"] == 975 and target["shield"] == 0
	print("%s: Fist grants Shield on combined damage" % ["PASS" if shield_ok else "FAIL"])
	print("%s: Bloom recovery and shielded Poison ticks" % ["PASS" if growth_ok else "FAIL"])
	return shield_ok and growth_ok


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
