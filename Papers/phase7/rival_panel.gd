extends SceneTree

# Offline balance review of fixed three-cycle profiles. Each worker plays one
# deal against the entire panel, with both opening orders.
const Profiles = preload("res://ai/profiles.gd")
const Tournament = preload("res://ai/tournament.gd")
const Study = preload("res://tools/studyProfiles.gd")


class PanelTournament:
	extends "res://ai/tournament.gd"

	var sequences: Dictionary

	func _spar(candidate: EnemyGenome, opponent: EnemyGenome, seed_value: int, opener: int,
			nodes: int, totals: Dictionary, times: Array[int], openings: Dictionary) -> BattleState:
		sequences = openings
		return super._spar(candidate, opponent, seed_value, opener, nodes, totals, times, openings)


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var request: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(args[0]))
	var cards := preload("res://services/cardDatabase.gd").build_default_cards()
	var school: String = request.school
	var realm := int(request.realm) - 1
	var standard := Profiles.baseline(school, realm)
	var fighter := Study.restore(school, realm + 1, request.profile, cards)
	if fighter == null or not GeneticAlgorithm.same_loadout(standard, fighter):
		quit(1)
		return
	# Measure the exact precision a player will get after resource serialization.
	var path := "user://" + Profiles.path_for(school, realm, false).get_file()
	if ResourceSaver.save(fighter, path) != OK:
		quit(1)
		return
	fighter = ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE) as EnemyGenome
	if not Profiles.valid(fighter, cards) or not GeneticAlgorithm.same_loadout(standard, fighter):
		quit(1)
		return
	var panel := GeneticAlgorithm.new().make_panel(realm, 0, SchoolCards.NAMES.size())
	panel.append(standard)
	var split := Tournament.Split.VALIDATION if request.stage == "validation" else Tournament.Split.TEST
	var seeds := Tournament.seeds(int(request.seed), standard, split, false, panel.size())
	var first := int(request.deal) * panel.size()
	var deals := seeds.slice(first, first + panel.size())
	var tournament := PanelTournament.new(cards)
	var result := tournament.evaluate(fighter, panel, deals, Config.ARENA_AI_NODE_CAP)
	if result.aborted or result.games != panel.size() * 2:
		quit(1)
		return
	print("PLAYTEST ", JSON.stringify({"result": result, "sequences": tournament.sequences.keys(),
		"seeds": deals, "opponents": Tournament.opponent_ids(panel), "weights": fighter.tactics,
		"budget": Config.ARENA_AI_NODE_CAP}, "", true, true))
	quit()
