extends SceneTree

# Verify the plan against game data without running a battle or drawing a hand.
const Profiles = preload("res://ai/profiles.gd")
const Tournament = preload("res://ai/tournament.gd")
var failed := false


func check(ok: bool, label: String) -> void:
	if not ok:
		push_error(label)
		failed = true


func _init() -> void:
	var p: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://Papers/phase2/protocol.json"))
	check(p.training.seed_version == Tournament.SEED_VERSION and Tournament.BLOCK == 1 << 40, "Seed version")
	check(p.training.population == GeneticAlgorithm.POPULATION and p.training.generations == GeneticAlgorithm.OFFLINE_GENERATIONS, "GA settings")
	check(p.budgets.arena.actions == Config.ARENA_AI_NODE_CAP and p.budgets.campaign.actions == Config.AI_NODE_CAP
		and p.budgets.campaign.target_ms == Config.AI_BUDGET_MSEC, "Search budgets")
	var cards := preload("res://services/cardDatabase.gd").build_default_cards()
	var mixed := 0
	var bosses := {}
	var hero := PlayerProfile.new()
	hero.main_school = "sword"
	for chapter: int in 8:
		hero.realm = chapter
		bosses["echo_%d" % (chapter + 1) + ("_sword" if chapter == 7 else "")] = TianxuWorld.echo(hero)
		bosses["lord_%d" % (chapter + 1)] = TianxuWorld.hunt_enemy(chapter, 10, 0)
	for phase: int in [1, 2]:
		bosses["ravak_%d" % phase] = TianxuWorld.final_enemy("defy", phase)
	check(bosses.size() == p.boss_cases.size(), "Boss count")
	for key: String in bosses:
		var boss: EnemyGenome = bosses[key]
		check(boss.is_boss and boss.realm + 1 == p.boss_cases.get(key) and DeckRules.validate(boss.deck, boss.realm, cards).ok, key)
	for i: int in p.schools.size():
		var school: String = p.schools[i]
		var secondary: String = p.schools[(i + 1) % p.schools.size()]
		for realm: int in range(3, Config.REALM_COUNT):
			var deck := RealmPreview.make_deck(school, realm, secondary)
			var result := DeckRules.validate(deck, realm, cards)
			check(result.ok, "%s + %s realm %d %s" % [school, secondary, realm + 1, result.errors])
			mixed += 1
	print("Checked %d boss encounters and %d mixed decks." % [bosses.size(), mixed])
	_check_seeds(p)
	quit(int(failed))


func _check_seeds(p: Dictionary) -> void:
	# Use the production seed function, including its generation offsets. Check
	# every possible school/realm/role key even if a boss shares a rival's school.
	var repeats: Array = p.study_roots.duplicate()
	repeats.append(p.stages.rehearsal.root)
	var seen := {}
	for root: int in repeats:
		for cycle: int in [1, 2, 3]:
			for school: String in p.schools:
				for realm: int in p.realms:
					for boss: bool in [false, true]:
						var fighter := Profiles.baseline(school, realm - 1, boss)
						var seed_root := 10 * root + cycle
						for gen: int in GeneticAlgorithm.OFFLINE_GENERATIONS:
							var deals := Tournament.seeds(seed_root, fighter, Tournament.Split.TRAIN, false, GeneticAlgorithm.MATCH_PAIRS, gen)
							_register(seen, deals, 1)
						for split: Tournament.Split in [Tournament.Split.VALIDATION, Tournament.Split.TEST]:
							_register(seen, Tournament.seeds(seed_root, fighter, split, false, p.schools.size() + 1), split)
	print("Checked %d distinct trainer deals across cycle roots." % seen.size())


func _register(seen: Dictionary, deals: Array[int], block: int) -> void:
	for deal: int in deals:
		if (deal >> 40) != block or seen.has(deal):
			check(false, "Wrong block or repeated training deal %d" % deal)
			return
		seen[deal] = true
