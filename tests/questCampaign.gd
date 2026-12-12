extends "res://tests/earnedCampaign.gd"

# A player can favor quest setups even when a simpler damage line exists.
# Adjust the test player's evaluation, leaving the opponent and engine alone.
class RequestPilot:
	extends MinimaxAgent
	var request: String

	func _score(state: BattleState, side: int) -> float:
		var value := super._score(state, side)
		if state.battle_over or side != 0:
			return value
		var own: Dictionary = state.combatants[0]
		var target: Dictionary = state.combatants[1]
		var clan := request.get_slice("_", 0)
		var guard := float(own.shield) / int(own.max_hp)
		match request:
			"blade_s6", "spear_s2", "sword_s3", "palm_s3", "fire_s2", "water_s2", "thunder_s1", "earth_s3", "wood_s1":
				value += 0.35 * SchoolCombat.stacks(own, SchoolCombat.self_status(clan))
			"spear_s3", "spear_s1", "fire_s3", "wood_s3", "wood_s4", "wood_s6", "water_s3", "water_s1", "water_s6":
				value += 0.35 * SchoolCombat.stacks(target, SchoolCombat.enemy_status(clan))
			"sword_s6", "water_s4", "fist_s2", "fist_s3", "earth_s5", "earth_s1", "thunder_s6":
				value += 4.0 * guard + 0.4 * SchoolCombat.stacks(own, "evade")
			"finger_s1", "finger_s3", "finger_s6", "finger_d2":
				value -= 0.3 * int(target.qi)
			"palm_s4", "thunder_s4", "blade_s3":
				value += 0.2 * state.cards_played_this_turn
		return value


# Each entry is a one-based Maw zone and the desired depth. All intermediate
# depths must open through the same three clears as a player's Quick Hunts.
const HUNTS := {
	"blade_s3": [3, 1], "blade_d1": [5, 10], "blade_s5": [5, 1], "blade_d2": [7, 1],
	"spear_d1": [5, 10], "spear_s6": [8, 10], "spear_d2": [8, 10],
	"sword_s4": [4, 1], "sword_s5": [7, 5], "fist_s4": [4, 10], "fist_s5": [6, 1],
	"finger_s6": [6, 10], "fire_s4": [4, 1], "fire_d1": [4, 4], "fire_d2": [8, 10],
	"thunder_s5": [6, 1], "wind_d1": [5, 10], "wind_s5": [6, 4], "wind_d2": [8, 10],
	"earth_d1": [6, 4], "earth_s6": [7, 3],
}
const TIDES := {"earth_s4": "earth_village3", "spear_s5": "spear_village2"}
const PRIORITY := {
	"sword_s1": "sword_s4", "fire_s1": "fire_s4", "wind_s2": "wind_s4",
	"palm_s2": "palm_d2", "sword_s2": "sword_d2", "fist_s6": "fist_s2",
	"finger_s1": "finger_d2", "thunder_s3": "thunder_s4", "blade_s1": "blade_d1",
	"water_s5": "wood_s5", "palm_s5": "wood_s5", "wood_s2": "wood_s5",
}
var scope: String
var focus: String
var attempts: int
var claimed := {}
var reasons := {}
var targets: Array[String] = []


func _fight() -> bool:
	if active_request.is_empty():
		return await super._fight()
	var normal := pilot
	var seeker := RequestPilot.new(CardDatabase.get_all_cards(), [], 1, true)
	seeker.request = active_request
	seeker.node_limit = normal.node_limit
	seeker.beam_width = normal.beam_width
	pilot = seeker
	var won := await super._fight()
	pilot = normal
	return won


func _run() -> void:
	scope = _option("scope", "home")
	focus = _option("focus", "")
	attempts = int(_option("attempts", "45"))
	if scope == "home":
		scope = _option("school", "thunder")
	for id: String in TianxuQuests.OBJECTIVES:
		if (scope == "all" or id.begins_with(scope + "_")) and (focus.is_empty() or id == focus):
			targets.append(id)
	if targets.is_empty() or attempts < 1:
		push_error("Choose an existing request scope, matching optional focus and positive attempt budget.")
		get_tree().quit(1)
		return
	await super._run()


func _claim(id: String) -> bool:
	if not super._claim(id):
		return false
	claimed[id] = true
	return true


func _choice(paths: Array[String]) -> String:
	# Passive healing resets the five consecutive Judge Peak wins.
	if hero.realm == 4 and "thunder_d1" in targets:
		return "Iron Spirit"
	return super._choice(paths)


func _after_training() -> bool:
	if scope == "all" and hero.realm == 2 and chapters > 3 and focus.is_empty():
		# Acquire a second school's starters before deck expansion. Otherwise
		# the two automatic home reserves can close requests without a claim.
		var neighbor: String = TianxuWorld.GRID[TianxuWorld.GRID.find(school) ^ 1]
		var town := neighbor + "_city"
		if not await _travel(town) or not await _service("Pillar Hall"):
			return false
		if not _press("Request an Audience") or not await _exit_to(town) or not await _service("School Hall"):
			return false
		if not await _visitor_trial() or not await _exit_to(town):
			return false
		if campaign._card_unlocked(neighbor + "_a1"):
			var deck := hero.deck.duplicate()
			var slot := deck.find("universal_qi_shield")
			if slot >= 0:
				deck[slot] = neighbor + "_a1"
				if DeckRules.validate(deck, hero.realm, CardDatabase.get_all_cards())["ok"] and not _equip(deck):
					return false
		if not await _travel(home):
			return false
	if hero.realm + 1 < chapters:
		if hero.realm >= 2 and scope in [school, "all"]:
			return await _hall(school)
		return true
	var original := hero.deck.duplicate()
	var route: Array = [scope]
	if scope == "all":
		route = [school]
		for other: String in SchoolCards.NAMES:
			if other != school:
				route.append(other)
	for destination: String in route:
		if not targets.any(func(id: String) -> bool: return id.begins_with(destination + "_")):
			continue
		if _out_of_days():
			break
		if not await _visit_school(destination):
			return false
		if not _equip(original):
			return false
	# Revisit halls for late incidental progress from other schools' fights.
	for id: String in targets:
		if _complete(id) and not campaign._card_unlocked(id) and not _out_of_days():
			if not await _hall(id.get_slice("_", 0)):
				return false
	if not await _travel(home):
		return false
	# Save actual earned progress and check every claim independently.
	if not SaveService.save_game(hero):
		return _stop("Cannot save school rewards")
	var saved := PlayerProfile.new()
	if not SaveService.load_game(saved):
		return _stop("Cannot reload school rewards")
	for id: String in targets:
		var unlocked: bool = saved.campaign["unlock_cards"].get(id, false)
		var count: int = saved.campaign["quests"].get(id, -1)
		var target: int = TianxuQuests.OBJECTIVES[id][1]
		var status: String = reasons.get(id, "deadline reserve" if _out_of_days() else "attempt budget")
		if claimed.has(id):
			if not unlocked or count < target or int(saved.collection.get(id, 0)) < 1:
				return _stop("Lost saved claim " + id)
			status = "claimed"
		elif unlocked:
			status = "unlocked without claim"
		elif count < 0:
			status = "realm or reputation gate"
		_record({"type": "request", "id": id, "progress": count, "target": target,
			"status": status, "owned": saved.collection.get(id, 0), "unlocked": unlocked,
			"active_school": id.get_slice("_", 0) in saved.schools})
	_record({"type": "requests", "scope": scope, "targets": targets.size(), "schools": hero.schools,
		"reputation": hero.campaign["reputation"], "days_left": campaign._days_left()})
	return true


func _out_of_days() -> bool:
	return campaign._days_left() <= 60


func _complete(id: String) -> bool:
	return campaign._card_unlocked(id) or hero.campaign["quests"].get(id, -1) >= TianxuQuests.OBJECTIVES[id][1]


func _hall(clan: String) -> bool:
	var town := clan + "_city"
	if not await _travel(town) or not await _service("School Hall"):
		return false
	for id: String in targets:
		if not id.begins_with(clan + "_") or campaign._card_unlocked(id):
			continue
		if _complete(id):
			if not _claim(id):
				return false
		elif _try_press("Accept " + CardDatabase.get_card(id).display_name):
			_record({"type": "accept", "id": id})
	return await _exit_to(town)


func _visit_school(clan: String) -> bool:
	var town := clan + "_city"
	if not await _travel(town):
		return false
	if clan != school:
		if not await _reputation_route(clan):
			return false
	if not await _hall(clan):
		return false
	# Do independent errands and acquire finishers before spending stacks.
	for slot: String in ["s5", "s4", "d1", "s3", "d2", "s1", "s2", "s6"]:
		var id := clan + "_" + slot
		if id not in targets or _out_of_days() or not hero.campaign["quests"].has(id) or _complete(id):
			continue
		active_request = id
		var before := battles
		if not _loadout(clan, id):
			return false
		if id in TianxuQuests.TRIAL_NAMES:
			if not await _trial(id, town):
				return false
		elif id in TIDES:
			if not await _tide(id, town):
				return false
		elif id in ["finger_s5", "water_d1", "wind_s4"]:
			if not await _delivery(id, town):
				return false
		elif not await _field(id, town):
			return false
		_record({"type": "attempt", "id": id, "fights": battles - before,
			"progress": hero.campaign["quests"][id], "deck": hero.deck})
		active_request = ""
		if not await _hall(clan):
			return false
	return true


func _reputation_route(clan: String) -> bool:
	var city := clan + "_city"
	if not await _service("Pillar Hall") or not _press("Request an Audience") or not await _exit_to(city):
		return false
	for index: int in 4:
		var town := city if index == 0 else clan + "_village%d" % index
		if not await _travel(town) or not await _service("Sparring Ring" if index == 0 else "Task Hall"):
			return false
		for retry: int in attempts:
			if _out_of_days() or not _try_press("City Tournament" if index == 0 else "Village Challenge"):
				break
			if await _fight():
				break
			if _failed:
				return false
		if not await _exit_to(town):
			return false
	if not await _travel(city) or not await _service("School Hall"):
		return false
	if not await _visitor_trial():
		return false
	return await _exit_to(city)


func _visitor_trial() -> bool:
	for retry: int in attempts:
		if _out_of_days() or not _try_press("Visitor Trial"):
			break
		if await _fight():
			break
		if _failed:
			return false
	return true


func _loadout(clan: String, id: String) -> bool:
	if clan not in hero.schools and hero.schools.size() >= (3 if hero.realm >= 5 else 2):
		reasons[id] = "school slots full, attempted with existing deck"
		return true
	var options: Array = [PRIORITY.get(id, ""), clan + "_a1", clan + "_a2", clan + "_a3", clan + "_m"]
	for slot: String in ["s4", "s3", "s1", "s2", "s5", "s6", "d1", "d2"]:
		options.append(clan + "_" + slot)
	options.append_array(hero.deck)
	var deck: Array[String] = []
	var divine := 0
	for card: String in options:
		if card.is_empty() or not campaign._card_unlocked(card):
			continue
		var data := CardDatabase.get_card(card)
		if data.school_id != clan and data.school_id not in hero.schools and data.school_id != "universal":
			continue
		while deck.size() < hero.deck.size() and deck.count(card) < mini(hero.collection.get(card, 0), Config.MAX_COPIES_PER_CARD):
			if data.exhaust and divine >= (2 if hero.realm >= 7 else 1):
				break
			deck.append(card)
			divine += int(data.exhaust)
	if not DeckRules.validate(deck, hero.realm, CardDatabase.get_all_cards())["ok"]:
		reasons[id] = "no legal replacement deck, attempted with existing deck"
		return true
	return _equip(deck)


func _equip(deck: Array[String]) -> bool:
	if hero.deck == deck:
		return true
	_game._show_campaign_panel("Deck")
	# Use the real collection controls, including the permanent school slot check.
	while not hero.deck.is_empty():
		if not _press("Remove"):
			return false
	for card: String in deck:
		var previous := hero.deck.size()
		for button: Node in campaign._list.find_children("*", "Button", true, false):
			if not button is Button or button.text != "Equip" or button.disabled:
				continue
			var label: Label = button.get_parent().get_child(1).get_child(0)
			if label.text == CardDatabase.get_card(card).display_name:
				button.pressed.emit()
				break
		if hero.deck.size() == previous:
			return _stop("Cannot equip earned card " + card)
	campaign.walk_requested.emit()
	return hero.deck == deck or _stop("Deck mismatch")


func _trial(id: String, city: String) -> bool:
	var town: String = TianxuQuests.TRIAL_TOWNS.get(id, city)
	if not await _travel(town) or not await _service("School Hall"):
		return false
	if id == "palm_d1":
		_try_press("Lotus Pond")
	for retry: int in attempts:
		if _out_of_days() or _complete(id):
			break
		if not _try_press("Challenge " + TianxuQuests.TRIAL_NAMES[id]):
			reasons[id] = "trial unavailable"
			break
		await _fight()
		if _failed:
			return false
	return await _exit_to(town)


func _field(id: String, city: String) -> bool:
	# Vary general-purpose targets so both sustained and short fights are tried.
	var location: Array = HUNTS.get(id, [mini(8, hero.realm + 1), 1])
	var zone := int(location[0]) - 1
	if zone > hero.realm:
		reasons[id] = "zone locked"
		return true
	if not await _rift(zone):
		return false
	for index: int in attempts:
		if _complete(id) or _out_of_days():
			break
		var depth: int = location[1]
		if id == "palm_s6":
			zone = 5
			var pages: Dictionary = hero.campaign.get("scroll_page_depths", {})
			while depth < 10 and pages.has(str(depth)):
				depth += 1
			campaign._select_maw_region(zone)
		elif id == "wood_d1" or (id not in HUNTS and index % 4 == 3):
			campaign._select_maw_region(index % (mini(hero.realm, 7) + 1))
		elif id not in HUNTS and campaign._zone != zone:
			campaign._select_maw_region(zone)
		if not _pick_depth(depth) or not _press("Quick Hunt"):
			return false
		await _fight()
		if _failed:
			return false
	return await _exit_to(city)


func _delivery(id: String, city: String) -> bool:
	if id == "wind_s4":
		for town: String in ["thunder_city", "spear_city", "blade_city", "fist_city", "sword_city"]:
			if not _complete(id) and not await _travel(town, true):
				return false
		return true
	if id == "finger_s5" and hero.get_item_count("core_orb") < 3:
		if not await _rift(2):
			return false
		for retry: int in attempts:
			if hero.get_item_count("core_orb") >= 3 or _out_of_days():
				break
			if not _pick_depth(4) or not _press("Quick Hunt"):
				return false
			await _fight()
			if _failed:
				return false
		if not await _exit_to(city):
			return false
	if id == "water_d1":
		_game._show_campaign_panel("Side Quests")
		_try_press("Collect the Spring Vial")
		campaign.walk_requested.emit()
	if not await _travel("finger_village2" if id == "finger_s5" else "water_village3", true):
		return false
	_game._show_campaign_panel("Side Quests")
	if not _try_press("Deliver 3 Qi Orbs" if id == "finger_s5" else "Deliver the Spring Vial"):
		reasons[id] = "delivery unavailable"
	campaign.walk_requested.emit()
	return true


func _tide(id: String, city: String) -> bool:
	if not await _service("Meditation Hall"):
		return false
	for wait_period: int in attempts:
		if hero.campaign["tide"].get("settlement") == TIDES[id] or campaign._days_left() <= 90:
			break
		if not _press("30 days"):
			return false
	if not await _exit_to(city):
		return false
	if hero.campaign["tide"].get("settlement") != TIDES[id]:
		reasons[id] = "required tide did not occur"
		return true
	if not await _travel(TIDES[id]):
		return false
	_game._show_campaign_panel("Settlement")
	for wave: int in attempts:
		if _complete(id) or not _try_press("Defend "):
			break
		await _fight()
		if _failed:
			return false
	campaign.walk_requested.emit()
	return true
