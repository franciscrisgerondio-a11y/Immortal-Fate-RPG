extends SceneTree

const Profiles = preload("res://ai/profiles.gd")
const Tournament = preload("res://ai/tournament.gd")
const StudyTournament = preload("res://tools/studyTournament.gd")
const Study = preload("res://tools/studyProfiles.gd")
const OUTPUT := "res://build/combat_training/"


func _init() -> void:
	var options := {"school": "sword", "realm": "1", "boss": "false", "seed": "42000",
		"generations": "30", "population": "12", "pairs": "8", "pilot": "false", "isolated": "false", "study": ""}
	for argument: String in OS.get_cmdline_user_args():
		var pair := argument.trim_prefix("--").split("=", true, 1)
		if pair.size() != 2 or not options.has(pair[0]):
			push_error("Expected --option=value. Options: " + str(options.keys()))
			quit(1)
			return
		options[pair[0]] = pair[1]
	for key: String in ["realm", "seed", "generations", "population", "pairs"]:
		if not options[key].is_valid_int():
			quit(1)
			return
	var realm := int(options.realm) - 1
	if options.school not in SchoolCards.NAMES or realm < 0 or realm >= Config.REALM_COUNT or options.boss not in ["true", "false"] or options.pilot not in ["true", "false"] or int(options.generations) < 1 or int(options.population) < 3 or int(options.pairs) < 1:
		push_error("Choose a school, realm 1-9, population >= 3, positive generations/pairs and true/false flags.")
		quit(1)
		return
	if options.isolated not in ["true", "false"] or (options.study != "" and options.isolated != "true"):
		quit(1)
		return
	if options.isolated == "false" and DirAccess.make_dir_recursive_absolute(OUTPUT) != OK:
		quit(1)
		return
	quit(_train(options, realm))


func _train(options: Dictionary, realm: int) -> int:
	var school: String = options.school
	var boss: bool = options.boss == "true"
	var pilot: bool = options.pilot == "true"
	var cards: Dictionary = preload("res://services/cardDatabase.gd").build_default_cards()
	var trainer := GeneticAlgorithm.new()
	trainer.pilot = pilot
	trainer.generations = int(options.generations)
	trainer.population_size = int(options.population)
	trainer.pairs = int(options.pairs)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(options.seed)
	var incumbent: EnemyGenome
	var engineering_check := false
	var validation_schools: Array[String] = []
	var validation_deals := 0
	if options.study != "":
		var request: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(options.study))
		trainer.win_rate_only = request.get("objective", "") == "win_rate"
		if request.has("validation_schools"):
			if not trainer.win_rate_only or pilot:
				return 1
			validation_schools.assign(request.validation_schools)
			validation_deals = int(request.validation_deals)
			if validation_schools.is_empty() or validation_deals < 1 or validation_deals > Tournament.FULL_DEALS:
				return 1
		engineering_check = request.check and (pilot or not validation_schools.is_empty())
		incumbent = Study.original(request.subject, realm + 1)
		if not request.previous.is_empty():
			incumbent = Study.restore(request.subject, realm + 1, request.previous, cards)
		if incumbent == null or incumbent.is_boss != boss:
			return 1
		if trainer.win_rate_only and not GeneticAlgorithm.same_loadout(Study.original(request.subject, realm + 1), incumbent):
			push_error("Research input changed a fixed combat setting")
			return 1
		options.school = incumbent.main_school
		trainer.preserve_boss_loadout = boss
		if engineering_check:
			trainer.training_nodes = 80
	else:
		incumbent = Profiles.champion(school, realm, boss, cards)
	if incumbent == null:
		incumbent = Profiles.baseline(school, realm, boss)
	var name := Profiles.path_for(school, realm, boss).get_file()
	var archive := Profiles.ROOT + "archive/"
	if options.study == "" and DirAccess.dir_exists_absolute(archive):
		for file: String in DirAccess.get_files_at(archive):
			if file.ends_with(".tres"):
				var previous := load(archive + file) as EnemyGenome
				if Profiles.valid(previous, cards) and previous.realm == realm:
					trainer.champions.append(previous)
	var tournament := Tournament.new(cards, trainer.win_rate_only)
	if trainer.win_rate_only:
		var folder: String = options.study.get_base_dir().path_join("evaluations")
		if DirAccess.make_dir_recursive_absolute(folder) != OK:
			return 1
		tournament = StudyTournament.new(cards, folder)
	var elites := trainer.evolve_population([incumbent], rng, tournament)
	if elites.is_empty():
		push_error("Invalid seed genome or incomplete training match.")
		return 1
	var panel := trainer.make_panel(realm, 0, 1 if pilot else SchoolCards.NAMES.size())
	if not validation_schools.is_empty():
		panel.clear()
		for validation_school: String in validation_schools:
			if validation_school not in SchoolCards.NAMES:
				return 1
			panel.append(Profiles.baseline(validation_school, realm))
	panel.append(incumbent)
	var validation := Tournament.seeds(int(options.seed), incumbent, Tournament.Split.VALIDATION, pilot, panel.size())
	if validation_deals > 0:
		validation.resize(panel.size() * validation_deals)
	var budget := trainer.training_nodes if pilot or engineering_check else Config.ARENA_AI_NODE_CAP
	if trainer.win_rate_only and not engineering_check:
		budget = 16000
	var baseline := tournament.evaluate(incumbent, panel, validation, budget)
	var report := {"options": options, "training": trainer.history, "seed_version": Tournament.SEED_VERSION,
		"validation_seeds": validation, "opponents": Tournament.opponent_ids(panel), "training_nodes": trainer.training_nodes,
		"validation_nodes": budget, "incumbent": baseline, "elites": [], "approved": false}
	if options.study != "":
		report.initial = Study.inputs(incumbent)
	if trainer.win_rate_only:
		report.objective = "win_rate"
	for elite: EnemyGenome in elites:
		var result := tournament.evaluate(elite, panel, validation, budget)
		result["candidate"] = {"deck": elite.deck, "tactics": elite.tactics, "beam_width": elite.beam_width,
			"combo_priority": elite.combo_priority, "shares": [elite.share_a, elite.share_b, elite.share_c, elite.share_d]}
		report.elites.append(result)
	var complete: bool = baseline.aborted == 0 and report.elites.all(func(result: Dictionary) -> bool: return result.aborted == 0)
	if complete:
		# Lock the decision before drawing the first test hand. The test can
		# invalidate an interrupted run, but its scores never rank candidates.
		var selected := Tournament.select_by_wins(report.elites, baseline) if trainer.win_rate_only else Tournament.select_finalist(report.elites, baseline, boss)
		report.selected = selected
		var frozen := incumbent if selected < 0 else elites[selected]
		if options.study != "":
			report.checkpoint = Study.inputs(frozen)
		var test := Tournament.seeds(int(options.seed), incumbent, Tournament.Split.TEST, pilot, panel.size())
		if validation_deals > 0:
			test.resize(panel.size() * validation_deals)
		var measured := tournament.evaluate(frozen, panel, test, budget)
		report.test = {"seeds": test, "nodes": budget, "selected": measured,
			"mode": "rehearsal" if pilot else "final"}
		complete = measured.aborted == 0
		if selected >= 0:
			report.test.incumbent = tournament.evaluate(incumbent, panel, test, budget)
			complete = complete and report.test.incumbent.aborted == 0
	var path := OUTPUT + name.get_basename() + "_" + str(int(Time.get_unix_time_from_system())) + "_" + str(Time.get_ticks_usec()) + "/"
	if options.isolated == "true":
		path = "user://"
	if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path)) != OK:
		return 1
	if complete and not pilot and not trainer.win_rate_only and report.selected >= 0:
		if ResourceSaver.save(elites[report.selected], path + name) != OK:
			return 1
		report.approved = true
	if tournament is StudyTournament:
		report.evaluations = tournament.evaluated
		report.restored = tournament.restored
	var log := FileAccess.open(path + "report.json", FileAccess.WRITE)
	if log == null:
		return 1
	log.store_string(JSON.stringify(report, "  "))
	log.close()
	if options.isolated == "true":
		print("PLAYTEST ", JSON.stringify({"type": "training", "report": report}))
	print("Report ", path, "report.json · approved ", report.approved, " · pilot ", pilot)
	return 0 if complete else 1
