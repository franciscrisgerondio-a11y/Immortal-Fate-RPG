class_name GeneticAlgorithm
extends RefCounted


const POPULATION: int = 12
const ELITES: int = 2
const OFFLINE_GENERATIONS: int = 30
const TOURNAMENT_SIZE: int = 3
const MATCH_PAIRS: int = 8


const Profiles = preload("res://ai/profiles.gd")
const Tournament = preload("res://ai/tournament.gd")
var generations := OFFLINE_GENERATIONS
var population_size := POPULATION
var training_nodes := 900
var pilot := false
var preserve_boss_loadout := false
var win_rate_only := false
var pairs := MATCH_PAIRS
var reseeds := 0
var history: Array[Dictionary] = []
var champions: Array[EnemyGenome] = []


func evolve_population(seed_genomes: Array[EnemyGenome], rng: RandomNumberGenerator,
		tournament: Tournament = null) -> Array[EnemyGenome]:
	if seed_genomes.is_empty() or population_size < 3 or generations < 1 or pairs < 1:
		return []
	var cards: Dictionary = preload("res://services/cardDatabase.gd").build_default_cards()
	if tournament == null:
		tournament = Tournament.new(cards, win_rate_only)
	var first := seed_genomes[0]
	var root := rng.seed
	var population: Array[EnemyGenome] = []
	history.clear()
	reseeds = 0
	for genome: EnemyGenome in seed_genomes:
		if win_rate_only and not same_loadout(first, genome):
			return []
		if genome.main_school != first.main_school or genome.realm != first.realm or genome.is_boss != first.is_boss or not Profiles.valid(genome, cards):
			return []
		if population.size() < population_size:
			population.append(genome.duplicate(true) as EnemyGenome)
	var stagnant := 0
	var best := -INF
	for generation: int in range(generations):
		var seen: Dictionary = {}
		var unique: Array[EnemyGenome] = []
		for member: EnemyGenome in population:
			var signature := fingerprint(member)
			if not seen.has(signature):
				seen[signature] = true
				unique.append(member)
		reseeds += population.size() - unique.size()
		population = unique
		var refresh := stagnant >= 3
		if refresh:
			population.resize(1)
			reseeds += population_size - 1
			stagnant = 0
		while population.size() < population_size:
			# An authored boss keeps its encounter loadout even during a reseed.
			var fresh := Profiles.baseline(first.main_school, first.realm, first.is_boss)
			if win_rate_only or (first.is_boss and preserve_boss_loadout):
				fresh = first.duplicate(true)
			_mutate(fresh, cards, rng)
			var signature := fingerprint(fresh)
			if not seen.has(signature):
				seen[signature] = true
				population.append(fresh)
		var ranked: Array[Dictionary] = []
		var panel := make_panel(first.realm, generation, pairs)
		var deals := Tournament.seeds(root, first, Tournament.Split.TRAIN, pilot, panel.size(), generation)
		for genome: EnemyGenome in population:
			if win_rate_only and not same_loadout(first, genome):
				return []
			var stats := tournament.evaluate(genome, panel, deals, training_nodes)
			if stats.aborted > 0:
				return []
			ranked.append({"genome": genome, "score": stats.score, "stats": stats})
		ranked.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a.score) > float(b.score))
		history.append({"generation": generation + 1, "seeds": deals,
			"opponents": Tournament.opponent_ids(panel), "unique": population.size(),
			"reseeds": reseeds, "best": ranked[0].stats})
		stagnant = 0 if float(ranked[0].score) > best else stagnant + 1
		best = maxf(best, ranked[0].score)
		population.clear()
		for index: int in range(ELITES):
			population.append(ranked[index].genome)
		if generation == generations - 1:
			return population
		while population.size() < population_size:
			var parent := _tournament(ranked, rng)
			var partner := _tournament(ranked, rng)
			var child := parent.duplicate(true) as EnemyGenome
			if not win_rate_only and not child.is_boss:
				var cut := rng.randi_range(0, child.deck.size() - 1)
				for index: int in range(cut, child.deck.size()):
					child.deck[index] = partner.deck[index]
				if not Profiles.valid(child, cards):
					child.deck = parent.deck.duplicate()
			for index: int in range(child.tactics.size()):
				if rng.randf() < 0.5:
					child.tactics[index] = partner.tactics[index]
			if not win_rate_only:
				child.combo_priority = lerpf(parent.combo_priority, partner.combo_priority, 0.5)
			_mutate(child, cards, rng)
			population.append(child)
	return []


static func same_loadout(original: EnemyGenome, candidate: EnemyGenome) -> bool:
	# Include authored starting conditions and any future exported settings.
	for field: Dictionary in original.get_property_list():
		if field.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and field.name != "tactics":
			if original.get(field.name) != candidate.get(field.name):
				return false
	return true


func make_panel(realm: int, offset: int, count: int) -> Array[EnemyGenome]:
	var result: Array[EnemyGenome] = []
	var schools := SchoolCards.NAMES.keys()
	for i: int in range(count):
		result.append(Profiles.baseline(schools[(offset + i) % schools.size()], realm))
	for opponent: EnemyGenome in champions:
		if opponent.realm == realm:
			result.append(opponent)
	return result


# Quantize nearby weights and ignore deck order so superficial variants
# cannot occupy the entire population.
static func fingerprint(genome: EnemyGenome) -> String:
	var cards := genome.deck.duplicate()
	cards.sort()
	var genes: Array[int] = [genome.beam_width]
	for value: float in genome.tactics + [genome.combo_priority, genome.share_a, genome.share_b, genome.share_c, genome.share_d]:
		genes.append(roundi(value * 10.0))
	return str([cards, genes])


func _tournament(ranked: Array[Dictionary], rng: RandomNumberGenerator) -> EnemyGenome:
	var index: int = ranked.size() - 1
	for pick: int in range(TOURNAMENT_SIZE):
		index = mini(index, rng.randi_range(0, ranked.size() - 1))
	return ranked[index]["genome"]


func _mutate(genome: EnemyGenome, cards: Dictionary, rng: RandomNumberGenerator) -> void:
	for index: int in range(genome.tactics.size()):
		genome.tactics[index] = clampf(genome.tactics[index] + rng.randfn(0.0, 0.14), 0.1, 2.0)
	if win_rate_only:
		return
	genome.combo_priority = clampf(genome.combo_priority + rng.randfn(0.0, 0.2), 0.3, 2.0)
	genome.beam_width = clampi(genome.beam_width + rng.randi_range(-2, 2), 4, Config.AI_BEAM_WIDTH)
	# Boss deployments preserve authored stats and decks.
	if genome.is_boss:
		return
	var keys := ["share_a", "share_b", "share_c", "share_d"]
	var source: String = keys.pop_at(rng.randi_range(0, 3))
	var target: String = keys[rng.randi_range(0, 2)]
	var delta := minf(rng.randf_range(0.01, 0.05), minf(float(genome.get(source)) - 0.15, 0.40 - float(genome.get(target))))
	genome.set(source, float(genome.get(source)) - delta)
	genome.set(target, float(genome.get(target)) + delta)
	for attempt: int in range(12):
		var index := rng.randi_range(0, genome.deck.size() - 1)
		var original := genome.deck[index]
		var school := genome.main_school
		if rng.randf() < 0.3:
			school = SchoolCards.NAMES.keys()[rng.randi_range(0, SchoolCards.NAMES.size() - 1)]
		var slot := rng.randi_range(0, SchoolCards.SLOTS.size() - 1)
		genome.deck[index] = school + "_" + SchoolCards.SLOTS[slot]
		if genome.deck[index] != original and Profiles.valid(genome, cards):
			break
		genome.deck[index] = original


func create_default_genome() -> EnemyGenome:
	var genome: EnemyGenome = EnemyGenome.new()
	genome.id = "starting_genome"
	genome.display_name = "Cultivator"
	genome.deck = RealmPreview.make_deck("sword", 0)
	return genome
