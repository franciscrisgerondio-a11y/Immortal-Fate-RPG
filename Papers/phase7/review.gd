extends "res://tests/storyWorldRunner.gd"

const Profiles = preload("res://ai/profiles.gd")
const Study = preload("res://tools/studyProfiles.gd")
const Tournament = preload("res://ai/tournament.gd")


func _run() -> void:
	if not FileAccess.file_exists("res://isolated-review.json") or DirAccess.dir_exists_absolute(Profiles.ROOT):
		push_error("Use the disposable project created by review.py")
		get_tree().quit(1)
		return
	var locked: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://isolated-review.json"))
	_game = GameController.new()
	add_child(_game)
	_game._title_screen._new_story_button.pressed.emit()
	_game._title_screen._begin_button.pressed.emit()
	_drain_scene()
	var controller := _game._campaign._battle
	var cards := CardDatabase.get_all_cards()
	var tournament := Tournament.new(cards)
	var standard := Profiles.baseline("fire", 0)
	var path := Profiles.path_for("fire", 0, false)
	_check("missing resource uses the preset", Study.inputs(Profiles.rival("fire", 0, cards)) == Study.inputs(standard))
	_check("create disposable profile directory", DirAccess.make_dir_recursive_absolute(Profiles.ROOT) == OK)
	var invalid := standard.duplicate(true) as EnemyGenome
	invalid.tactics[0] = -1.0
	_check("save invalid test fixture", ResourceSaver.save(invalid, path) == OK)
	_check("reject out-of-range weights", Study.inputs(Profiles.rival("fire", 0, cards)) == Study.inputs(standard))
	_check("save wrong school fixture", ResourceSaver.save(Profiles.baseline("earth", 0), path) == OK)
	_check("reject wrong school", Study.inputs(Profiles.rival("fire", 0, cards)) == Study.inputs(standard))
	for key: String in locked:
		var row: Dictionary = locked[key].B
		var realm := int(row.realm)
		var name_id := String(row.school)
		var opponent := Profiles.baseline(name_id, realm - 1)
		for group: String in ["B", "C", "D"]:
			var data: Dictionary = locked[key][group]
			var genome := Study.restore(name_id, realm, data, cards)
			var dest := Profiles.path_for(name_id, realm - 1, false)
			if genome == null or ResourceSaver.save(genome, dest) != OK:
				get_tree().quit(1)
				return
			var rival := Profiles.rival(name_id, realm - 1, cards, 1)
			_check("round trip " + key + group, Study.inputs(rival) == Study.inputs(genome))
			_check("no boss substitution", Profiles.champion(name_id, realm - 1, true, cards) == null)
			await controller.start_battle(rival, "", false)
			var agent := controller._enemy_agent as MinimaxAgent
			_check("live Minimax " + key + group, agent != null and agent._weights == rival.tactics
					and not agent._research and not agent._fixed_budget)
			var times: Array[int] = []
			for i: int in 4:
				var rng := RandomNumberGenerator.new()
				rng.seed = (12 << 40) + int(key.get_slice("-", 0)) * 4 + i
				var board := tournament.initial_board(rival, opponent, rng, 1)
				BattleEngine.start_turn(board, 1, rng)
				var start := Time.get_ticks_usec()
				var moves := agent.chooseTurn(board, rng)
				times.append(Time.get_ticks_usec() - start)
				_check("legal opening decision", not moves.is_empty()
						and not BattleEngine.apply_agent_action(board, 1, moves[0], cards, rng).is_empty())
			print("REVIEW ", JSON.stringify({"case": key, "group": group, "times_us": times}))
	get_tree().quit(1 if _failed else 0)
