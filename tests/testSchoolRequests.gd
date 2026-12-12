extends "res://tests/testChapters.gd"

# Paired observations isolate the exact boundary of each request. These are
# reducer tests. _engine_cases separately checks how live actions produce them.
var board: BattleState
var history: Array[BattleEvent]
var encounter: Dictionary
var player: PlayerProfile
var controller: CampaignHarness
var quests: Dictionary
var rng := RandomNumberGenerator.new()


func _run() -> void:
	rng.seed = 42
	_expect(TianxuQuests.OBJECTIVES.size() == 96, "eight requests per school")
	for id: String in TianxuQuests.OBJECTIVES:
		var before := _failed
		for qualifies: bool in [false, true]:
			_fixture_case(id, qualifies)
		print(("PASS " if before == _failed else "FAIL ") + id)
	_engine_cases()
	print("School requests: %d checks, %d failures" % [_checks, _failed])
	print("PLAYTEST ", JSON.stringify({"type": "contracts", "checks": _checks,
		"failures": _failed, "requests": TianxuQuests.OBJECTIVES.size()}))
	get_tree().quit(0 if _failed == 0 else 1)


func _reset(school: String) -> void:
	player = PlayerProfile.new()
	TianxuCampaign.begin_profile(player, school, "Balanced", "Lin", 0)
	player.realm = 7
	player.hp = player.get_max_hp()
	controller = CampaignHarness.new(player)
	controller._list = VBoxContainer.new()
	controller.add_child(controller._list)
	quests = player.campaign["quests"]
	history = []
	encounter = {}
	board = BattleState.new()
	board.round_number = 4
	board.combatants = [{"max_hp": 100, "hp": 100, "shield": 0, "statuses": {}},
		{"max_hp": 100, "hp": 0, "qi": 0, "shield": 0, "statuses": {}, "def": 10, "base_b": 10}]


func _click(label: String, hall := false) -> bool:
	for node: Node in controller._list.get_children():
		node.free()
	if hall:
		controller._instructor(player.main_school)
	else:
		controller._delivery_tasks()
	for node: Node in controller._list.get_children():
		if node is Button and node.text == label and not node.disabled:
			node.pressed.emit()
			return true
	return false


func _event(kind: String, data: Dictionary = {}, card := "", side := 0, amount := 0) -> void:
	var event := BattleEvent.new(kind, side, 1 - side, card, amount)
	event.details = data
	history.append(event)


func _snapshot(hp := 100, statuses := {}, targets := {}, qi := 0, turn := 1) -> void:
	_event("campaign_snapshot", {"round": turn, "hp": hp, "enemy_qi": qi,
		"statuses": statuses, "enemy_statuses": targets, "enemy_shield": 0})


func _hunt(zone: int, depth := 1, lord := false) -> void:
	encounter = {"kind": "hunt", "zone": zone - 1, "depth": depth,
		"enemy": TianxuWorld.hunt_enemy(zone - 1, depth, 0, not lord)}


func _request_deck(id: String) -> void:
	# Check a late-game build which does not depend on the requested reward.
	var school := id.get_slice("_", 0)
	var options: Dictionary = {
		"blade_s1": ["blade_d1"], "sword_s2": ["sword_d2"], "palm_s2": ["palm_d2"],
		"fist_s6": ["fist_s2"], "finger_s1": ["finger_d2"], "finger_s6": ["finger_d2", "finger_s1"],
		"finger_s3": ["finger_d2", "finger_s1"],
		"water_s5": ["wood_s5", "wood_s5"], "palm_s5": ["wood_s5", "wood_s5"],
		"wood_s2": ["wood_s5"], "thunder_s3": ["thunder_s4"],
	}
	var deck: Array[String] = []
	for slot: String in ["a1", "a2", "a3", "m"]:
		deck.append(school + "_" + slot)
		deck.append(school + "_" + slot)
	for card: String in options.get(id, []):
		deck.append(card)
	for slot: String in ["s4", "s3", "s1", "s2", "s5", "s6"]:
		var card := school + "_" + slot
		if card != id and card not in deck and deck.size() < Config.deck_size(player.realm):
			deck.append(card)
	var result := DeckRules.validate(deck, player.realm, CardDatabase.get_all_cards())
	_expect(id not in deck and result["ok"], "legal deck before earning %s, %s" % [id, result["errors"]])
	player.deck = deck


func _fixture_case(id: String, ok: bool) -> void:
	var school := id.get_slice("_", 0)
	_reset(school)
	if ok:
		_request_deck(id)
	var name_text: String = CardDatabase.get_card(id).display_name
	_expect(_click("Accept " + name_text, true) and quests.get(id) == 0, "accept " + id)
	var target: int = TianxuQuests.OBJECTIVES[id][1]
	var delta := 0 if ok else 1
	var direct := false
	var card := school + "_a1"
	match id:
		"blade_s3":
			_hunt(3)
			for i: int in 4 - delta: _event("card_played", {}, card)
		"blade_s1":
			_event("damage", {"lifesteal": 30 - delta}, card)
			_snapshot(40)
			_snapshot(100)
		"blade_s2": _snapshot(24 + delta)
		"blade_s4":
			_event("damage", {"hits": 3}, card)
			if not ok: _event("turn_started")
			_event("damage", {"hits": 3}, card)
		"blade_d1":
			_hunt(5, 10, true)
			if not ok: _event("card_played", {}, "universal_qi_shield")
		"blade_s5", "blade_d2", "fire_s4":
			_hunt({"blade_s5": 5, "blade_d2": 7, "fire_s4": 4}[id])
			_event("card_played", {}, card if ok else "earth_a1")
		"blade_s6", "spear_s2", "sword_s3", "palm_s3", "fire_s2", "thunder_s1", "earth_s3":
			var stance := SchoolCombat.self_status(school)
			var threshold: int = {"blade": 4, "spear": 4, "sword": 3, "palm": 3, "fire": 5, "thunder": 5, "earth": 3}[school]
			_snapshot(100, {stance: threshold})
			SchoolCombat.add(board.combatants[0], stance, threshold - delta, threshold)
		"spear_s3", "fire_s3", "wood_s3":
			var mark := SchoolCombat.enemy_status(school)
			var threshold := 3 if school == "spear" else 4
			_snapshot(100, {}, {mark: threshold})
			SchoolCombat.add(board.combatants[1], mark, threshold - delta, threshold)
		"spear_s1": _snapshot(100, {}, {"rend": 3 - delta})
		"spear_s4":
			if not ok: _event("evaded", {}, "basic_strike")
		"spear_d1", "sword_s4":
			_hunt(5 if school == "spear" else 4, 10, school == "spear")
			_event("card_played", {}, card)
			if not ok: _event("card_played", {}, "universal_qi_shield")
		"spear_s5", "earth_s4":
			player.map_id = "spear_village2" if school == "spear" else "earth_village3"
			encounter = {"kind": "tide", "wave": 5 - delta}
		"spear_s6":
			_hunt(8, 10, true)
			board.combatants[1]["def"] = 20
			_snapshot(100, {}, {"stone_skin": 4 - delta})
		"spear_d2": _hunt(8, 10 if ok else 3)
		"sword_s1", "fire_s1":
			var threshold := 5 if school == "sword" else 6
			_snapshot(100, {}, {SchoolCombat.enemy_status(school): threshold})
			_event("damage", {"detonated": threshold - delta}, school + "_s4")
			_snapshot()
		"sword_s2", "palm_s2", "wind_s2":
			var count: int = {"sword": 6, "palm": 5, "wind": 3}[school]
			_snapshot(100, {SchoolCombat.self_status(school): count})
			_event("damage", {"spent_stance": count - delta}, school + ("_s4" if school == "wind" else "_d2"))
		"sword_s5": _hunt(7, 5 - delta)
		"sword_s6", "water_s4":
			_snapshot(99, {}, {}, 0, 4 - delta)
		"fist_s3": board.combatants[0]["shield"] = 21 - delta
		"earth_s2":
			for i: int in 3 - delta:
				_event("card_played", {"marks": 2}, "earth_a3")
		"fist_s1", "water_s3":
			for i: int in (6 if school == "fist" else 3) - delta:
				_event("card_played", {"marks": 1}, card)
		"fist_s2":
			_event("damage", {"blocked": 50}, "basic_strike", 1)
			_event("bleed_tick", {"blocked": 50 - delta}, "", 1)
		"fist_s4", "fire_d2", "wind_d1":
			_hunt({"fist": 4, "fire": 8, "wind": 5}[school], 10, true)
			board.round_number = int({"fist": 7, "fire": 10, "wind": 6}[school]) + delta
		"fist_s5", "thunder_s5": _hunt(6 - delta)
		"fist_s6":
			_event("card_played", {}, "fist_a1")
			_event("damage", {"converted": 1 - delta}, "fist_s2")
		"palm_s1": _event("damage", {"shielded": 500 - delta}, card, 0, 900)
		"palm_s4", "thunder_s4":
			for i: int in (5 if school == "palm" else 4) - delta:
				_event("card_played", {}, card)
		"palm_s5":
			for amount: int in [12, 12, 6 - delta]:
				_event("card_played", {"card_heal": amount, "healed": amount}, "wood_s5")
			_event("turn_started", {"healed": 10})
		"palm_s6":
			_hunt(6, 2)
			if not ok: player.campaign["scroll_page_depths"] = {"2": true}
		"palm_d2", "finger_s2", "thunder_s3":
			for i: int in 3:
				_event("card_played", {"marks": 2}, school + "_a3")
			_event("damage", {"detonated": 2}, school + "_s3")
			_event("damage", {"detonated": (1 if school == "thunder" else 4) - delta}, school + "_s4")
		"finger_s3", "finger_s1", "finger_s6":
			_hunt(6, 10, true)
			_snapshot(100, {}, {"seal": 6})
			if id == "finger_s6":
				for i: int in 4: _event("turn_started", {"drained": 1}, "", 1)
			if id != "finger_s1": _event("card_played", {"drained": 3}, "finger_s1")
			_event("card_played", {"drained": 3 - delta}, "finger_d2")
		"finger_s4": board.round_number = 6 + delta
		"finger_d2":
			_snapshot(100, {}, {}, 3 + delta)
			_snapshot()
		"fire_d1": _hunt(4, 4 - delta)
		"fire_s5":
			for i: int in 5:
				_event("turn_ended", {}, "", 1)
				_snapshot(29 + (delta if i == 0 else 0), {}, {}, 0, i + 1)
		"fire_s6":
			_event("damage", {}, card, 0, 1000)
			_event("status_tick", {"burn_shielded": 800 - delta})
		"water_s1", "water_s6":
			for i: int in (1 if id == "water_s1" else 2) - delta:
				_snapshot(100, {}, {"freeze": 1})
				_snapshot(100, {}, {"freeze": 1})
				_snapshot()
		"water_s2", "wood_s1": _snapshot(100, {SchoolCombat.self_status(school): 5 - delta})
		"water_s5":
			_event("card_played", {"cleansed": 3}, "wood_s5")
			_event("card_played", {"cleansed": 2 - delta}, "wood_s5")
		"thunder_s2":
			_event("damage", {"hp_damage": 20}, card)
			if not ok: _event("turn_started")
			_event("damage", {"hp_damage": 20}, card)
		"thunder_s6": board.round_number = 12 - delta
		"wind_s3":
			for i: int in 10: _event("card_drawn", {"extra": i < 2 - delta})
		"wind_s1":
			for i: int in 3:
				_event("turn_started", {}, "", 1)
				_event("card_played", {"surcharge": 1 if i < 3 - delta else 0}, "blade_a1", 1)
		"wind_s5", "earth_d1": _hunt(6, 4 - delta)
		"wind_s6": board.round_number = 4 + delta
		"wind_d2":
			_hunt(8, 10, true)
			_event("damage", {"hits": 3 + delta}, "blade_a3", 1)
		"earth_s1": _snapshot(81 - delta)
		"earth_s5": board.combatants[0]["shield"] = 31 - delta
		"earth_s6": _hunt(7, 3 - delta)
		"wood_s2":
			_snapshot(50)
			_snapshot(75 - delta)
		"wood_s4":
			_event("status_tick", {"poison": 51 - delta, "hp_damage": 51 - delta})
			_event("damage", {"hp_damage": 49 + delta}, card)
		"wood_d1":
			_hunt(2)
			if not ok: player.campaign["spirit_seed_zones"] = {"2": true}
		"wood_s5": _snapshot(9 + delta)
		"wood_s6": _snapshot(100, {}, {"poison": 8 - delta})
		"finger_s5", "water_d1", "wind_s4":
			direct = true
			_delivery(id, ok)
		_:
			_expect(id in TianxuQuests.TRIAL_NAMES, "explicit test required for " + id)
			player.map_id = TianxuQuests.TRIAL_TOWNS.get(id, player.map_id)
			if id == "palm_d1": controller._lotus_meditation()
			if id == "sword_d2":
				player.deck = ["sword_a1", "sword_a1", "sword_a2", "sword_a2", "sword_a3", "sword_a3",
					"sword_m", "sword_m", "sword_s3", "sword_s1", "sword_s2", "sword_s4"]
				_expect(DeckRules.validate(player.deck, player.realm, CardDatabase.get_all_cards())["ok"], "legal Sword-only loadout")
			controller._school_duel("manual", id)
			encounter = controller._encounter
			if not ok: encounter["manual"] = "visitor"
	if not direct:
		# Even qualifying evidence must not pay out on defeat. Drive both
		# result paths through the campaign, including its trial streak rules.
		if not encounter.has("enemy"):
			encounter["enemy"] = TianxuWorld.hunt_enemy(0, 1, 0)
		if not encounter.has("kind"):
			encounter["kind"] = "hunt"
			encounter["zone"] = 0
			encounter["depth"] = 1
		if ok:
			controller._encounter = encounter.duplicate()
			controller._resolve_battle(false, board, history)
			_expect(quests[id] == 0, "no credit for defeat " + id)
		controller._encounter = encounter.duplicate()
		if id == "fist_d1" and ok:
			for wave: int in 9:
				controller._record_card_quests(board, history)
				_expect(quests[id] == 0, "no early Titan credit")
		controller._resolve_battle(true, board, history)
	var expected := (target if direct else 1) if ok else 0
	if id == "wind_s4" and not ok: expected = 4
	_expect(quests[id] == expected, "%s expects %d, got %d" % [id, expected, quests[id]])
	if ok:
		# Repeat the qualifying event stream through the production counter.
		# Collection requests must visit distinct floors or zones.
		if not direct:
			for index: int in range(1, target):
				if id == "palm_s6":
					_hunt(6, index + 2)
				elif id == "wood_d1":
					_hunt(index + 2)
				controller._encounter = encounter
				controller._record_card_quests(board, history)
		_expect(quests[id] == target, "exact completion total " + id)
		if id in TianxuQuests.DELIVERY_TOWNS:
			player.map_id = school + "_village1"
			_expect(not _click("Claim " + name_text, true), "wrong delivery destination " + id)
		player.map_id = school + "_city"
		_expect(_click("Claim " + name_text, true) and controller._card_unlocked(id), "claim " + id)
		_expect(not _click("Claim " + name_text, true) and _round_trip(player).campaign["unlock_cards"].get(id, false),
			"saved unlock and no second claim " + id)
	else:
		_expect(not _click("Claim " + name_text, true), "reject premature claim " + id)
	controller.free()


func _delivery(id: String, ok: bool) -> void:
	match id:
		"finger_s5":
			player.map_id = "finger_village2"
			player.add_item("core_orb", 3 if ok else 2)
			_expect(_click("Deliver 3 Qi Orbs") == ok and player.get_item_count("core_orb") == (0 if ok else 2), "pay exactly three orbs")
		"water_d1":
			_expect(_click("Collect the Spring Vial"), "collect at Springmere")
			if not ok:
				controller._take_trip("fire_city", 1, true)
			controller._take_trip("water_village3", 1)
			_expect(_click("Deliver the Spring Vial") == ok, "network invalidates vial")
		"wind_s4":
			for town: String in ["fire_city", "fire_village1", "earth_city", "water_city", "sword_city"]:
				controller._take_trip(town, 1)
			controller._take_trip("wood_city", 1, not ok)


func _cast(id: String, mark := "", stacks := 0, stance := 0) -> void:
	player.deck = RealmPreview.make_deck(id.get_slice("_", 0), 3)
	if id not in player.deck:
		player.deck[6] = id
	_expect(DeckRules.validate(player.deck, player.realm, CardDatabase.get_all_cards())["ok"], "legal engine deck for " + id)
	board = BattleEngine.create_initial_state(player, TianxuWorld.hunt_enemy(7, 1, 0), CardDatabase.get_all_cards(), rng)
	var actor: Dictionary = board.combatants[0]
	var foe: Dictionary = board.combatants[1]
	# Play through the cooldown on Divine cards before setting up the boundary.
	BattleEngine.start_turn(board, 0, rng)
	for wait_turn: int in 4:
		if actor["cooldowns"].get(id, 0) == 0:
			break
		BattleEngine.end_turn(board, 0, rng)
		BattleEngine.start_turn(board, 1, rng)
		BattleEngine.end_turn(board, 1, rng)
		BattleEngine.start_turn(board, 0, rng)
	actor["hand"].assign([id])
	actor["qi"] = 10
	actor["hp"] = int(actor["max_hp"]) / 2
	actor["shield"] = 500
	foe["qi"] = 3
	foe["shield"] = 500
	SchoolCombat.add(actor, "poison", 4, 8)
	SchoolCombat.add(actor, SchoolCombat.self_status(id.get_slice("_", 0)), stance, 6)
	SchoolCombat.add(foe, mark, stacks, 8)
	history = BattleEngine.play_card(board, 0, 0, CardDatabase.get_all_cards(), rng)
	_expect(not history.is_empty(), "engine accepts " + id)


func _detail(key: String) -> int:
	var total := 0
	for event: BattleEvent in history:
		total += int(event.details.get(key, 0))
	return total


func _engine_cases() -> void:
	_reset("thunder")
	for school: String in ["fire", "sword"]:
		var id := school + "_s1"
		var threshold := 6 if school == "fire" else 5
		for n: int in [threshold - 1, threshold]:
			_cast(school + "_s4", SchoolCombat.enemy_status(school), n)
			_expect(TianxuQuests.progress(id, player, board, history, {}) == int(n == threshold), "actual detonation " + id)
	_cast("finger_s1", "seal", 4)
	_expect(_detail("drained") == 3 and _detail("detonated") == 4, "Seal consumption differs from Qi drain")
	_cast("finger_m", "seal", 2)
	_expect(_detail("seal_spent") == 1 and _detail("drained") == 1, "movement spends Seal without detonation")
	for school: String in ["sword", "palm", "wind"]:
		var threshold: int = {"sword": 6, "palm": 5, "wind": 3}[school]
		for stacks: int in [threshold - 1, threshold]:
			_cast(school + ("_s4" if school == "wind" else "_d2"), "", 0, stacks)
			_expect(TianxuQuests.progress(school + "_s2", player, board, history, {}) == int(stacks == threshold), "actual stance release " + school)
	_cast("finger_d2", "seal", 4)
	_expect(TianxuQuests.progress("finger_s1", player, board, history, {}) == 1, "a different Finger art can drain three Qi")
	_cast("blade_s2")
	_expect(_detail("hp_after_cost") > 0 and _detail("hp_after_cost") < board.combatants[0]["hp"], "health cost recorded before lifesteal")
	_cast("blade_a1", "evade", 1)
	_expect(_detail("hits") == 0 and _detail("marks") == 0 and _detail("lifesteal") == 0, "evaded attack grants no quest evidence")
	_cast("fist_a3")
	_expect(_detail("marks") == 2 and _detail("hits") == 3, "multi-hit cards distinguish marks from hits")
	_cast("earth_a3", "sluggish", 4)
	_expect(_detail("marks") == 0, "capped marks do not count as new applications")
	_cast("thunder_s4", "shock", 3)
	_expect(TianxuQuests.progress("thunder_s3", player, board, history, {}) == 1, "consumed Shock counts toward Quick Crackle")
	_cast("water_a1", "frost", 4)
	_observe()
	_observe()
	_expect(TianxuQuests.progress("water_s1", player, board, history, {}) == 1 and TianxuQuests.progress("water_s6", player, board, history, {}) == 0,
		"two observations of the same Freeze count once")
	_cast("wood_s5")
	_expect(_detail("cleansed") == 3 and _detail("card_heal") > 0, "actual cleanse and card healing")
	_cast("fist_s2")
	_expect(_detail("converted") > 0 and _detail("shielded") > 0, "conversion and contact with Shield")
	_cast("blade_a2")
	_expect(_detail("lifesteal") > 0 and _detail("healed") == _detail("lifesteal") + _detail("card_heal"), "lifesteal is distinct from explicit healing")
	_cast("wind_m")
	_expect(_detail("extra") == 1, "movement bonus draw")
	_check_surcharge()
	var lord := TianxuWorld.hunt_enemy(7, 10, 0)
	board = BattleEngine.create_initial_state(player, lord, CardDatabase.get_all_cards(), rng)
	var foe: Dictionary = board.combatants[1]
	_expect(SchoolCombat.stacks(foe, "stone_skin") == 5 and lord.armored, "armored Lord starts with a legal defense window")
	SchoolCombat.add(foe, "burn", 3, 6)
	SchoolCombat.add(foe, "poison", 3, 8)
	SchoolCombat.add(foe, "seal", 3, 6)
	foe["shield"] = 10000
	history = BattleEngine.start_turn(board, 1, rng)
	_observe()
	_expect(TianxuQuests.progress("spear_s6", player, board, history, {"zone": 7, "depth": 10, "enemy": lord}) == 1, "actual Lord exceeds the DR requirement")
	_expect(_detail("burn_shielded") > 0 and _detail("poison") == 0 and _detail("blocked") > 0, "Burn bypasses Shield and blocked Poison has no HP credit")
	_expect(_detail("drained") == 1 and _detail("seal_spent") == 3 and _detail("extra") == 0, "passive Seal drain and ordinary draw")
	controller.free()


func _observe() -> void:
	var battle := controller._battle
	battle._state = board
	battle._campaign_events = history
	battle._snapshot_campaign_combat()


func _check_surcharge() -> void:
	board = BattleEngine.create_initial_state(player, TianxuWorld.hunt_enemy(7, 1, 0), CardDatabase.get_all_cards(), rng)
	var foe: Dictionary = board.combatants[1]
	BattleEngine.start_turn(board, 1, rng)
	SchoolCombat.add(foe, "buffet", 2, 4)
	foe["hand"].assign(["blade_a1", "blade_a1"])
	foe["qi"] = 3
	_expect(BattleEngine.can_play_card(board, 1, 0, CardDatabase.get_all_cards())
		and SchoolCombat.stacks(foe, "buffet") == 2, "checking a play leaves Buffet intact")
	history = BattleEngine.play_card(board, 1, 0, CardDatabase.get_all_cards(), rng)
	_expect(_detail("surcharge") == 1 and foe["qi"] == 1, "first enemy card pays the Buffet surcharge")
	_expect(SchoolCombat.stacks(foe, "buffet") == 1, "a paid surcharge consumes one Buffet")
	history = BattleEngine.play_card(board, 1, 0, CardDatabase.get_all_cards(), rng)
	_expect(_detail("surcharge") == 0 and foe["qi"] == 0, "second enemy card pays normal cost")
	_expect(SchoolCombat.stacks(foe, "buffet") == 1, "normal cost leaves the remaining Buffet for a finisher")
