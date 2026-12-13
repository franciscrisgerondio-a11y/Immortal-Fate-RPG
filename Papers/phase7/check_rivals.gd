extends Node

const Profiles = preload("res://ai/profiles.gd")
const Study = preload("res://tools/studyProfiles.gd")


func _ready() -> void:
	_check.call_deferred()


func _check() -> void:
	var expected: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(OS.get_cmdline_user_args()[0]))
	var cards := CardDatabase.get_all_cards()
	var player := PlayerProfile.new()
	TianxuCampaign.begin_profile(player, "thunder", "Vanguard", "Lin", 0)
	var screen := BattleScreen.new()
	add_child(screen)
	var controller := BattleController.new()
	add_child(controller)
	var rng := RandomNumberGenerator.new()
	rng.seed = 205002
	controller.setup(screen, player, null, WorldCatalog.build_realms(), rng)
	var count := 0
	for school: String in SchoolCards.NAMES:
		for realm: int in Config.REALM_COUNT:
			var key := "%s-%d" % [school, realm + 1]
			var rival := Profiles.rival(school, realm, cards)
			var baseline := Profiles.baseline(school, realm)
			if not GeneticAlgorithm.same_loadout(baseline, rival) or Profiles.champion(school, realm, true, cards) != null:
				return _fail(key + " loadout or boss changed")
			if not expected.has(key):
				if Profiles.champion(school, realm, false, cards) != null or rival.tactics != baseline.tactics:
					return _fail(key + " unexpected champion")
				continue
			var saved := Study.restore(school, realm + 1, expected[key], cards)
			if saved == null or rival.tactics == baseline.tactics:
				return _fail(key + " no trained weights")
			for i: int in 6:
				if not is_equal_approx(rival.tactics[i], saved.tactics[i]):
					return _fail(key + " wrong weights")
			var other := Profiles.rival(school, realm, cards, 2)
			if other == rival or other.tactics != rival.tactics:
				return _fail(key + " unsafe encounter copy")
			# World duelists change the stage and name on the encounter copy.
			other.stage = 2
			other.display_name = "Duelist"
			if rival.stage != 0 or rival.display_name != baseline.display_name:
				return _fail(key + " shared profile")
			player.realm = realm
			player.deck = Profiles.baseline("thunder", realm).deck
			player.hp = player.get_max_hp()
			await controller.start_battle(rival, "", false)
			var agent := controller._enemy_agent as MinimaxAgent
			if agent == null or agent._fixed_budget or agent._research or agent._weights != rival.tactics:
				return _fail(key + " live Minimax mismatch")
			var board := controller._state
			BattleEngine.end_turn(board, 0, rng)
			BattleEngine.start_turn(board, 1, rng)
			var plan := agent.chooseTurn(board, rng)
			if plan.is_empty() or BattleEngine.apply_agent_action(board, 1, plan[0], cards, rng).is_empty():
				return _fail(key + " illegal live move")
			count += 1
			print("PASS live rival ", key)
	if count != expected.size():
		return _fail("Missing rival")
	print("PLAYTEST ", JSON.stringify({"deployed": count, "rivals": SchoolCards.NAMES.size() * Config.REALM_COUNT}))
	get_tree().quit()


func _fail(message: String) -> void:
	push_error(message)
	get_tree().quit(1)
