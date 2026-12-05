class_name GeneticAlgorithm
extends RefCounted


const POPULATION: int = 12
const ELITES: int = 2
const OFFLINE_GENERATIONS: int = 30
const TOURNAMENT_SIZE: int = 3
const MATCH_PAIRS: int = 8


func preview_rival(realm: int, player_school: String, rng: RandomNumberGenerator) -> EnemyGenome:
	var schools: Array = SchoolCards.NAMES.keys()
	var school: String = schools[rng.randi_range(0, schools.size() - 1)]
	if school == player_school and rng.randf() < 0.30:
		school = schools[(schools.find(school) + 1) % schools.size()]
	var enemy: EnemyGenome = _archetype(school, realm)
	_mutate(enemy, rng)
	return enemy


func campaign_genome(school: String, realm: int, rng: RandomNumberGenerator) -> EnemyGenome:
	var enemy: EnemyGenome = _archetype(school, realm)
	_mutate(enemy, rng)
	return enemy


func evolve_population(seed_genomes: Array[EnemyGenome], rng: RandomNumberGenerator) -> Array[EnemyGenome]:
	if seed_genomes.is_empty():
		return []
	var cards: Dictionary = preload("res://services/cardDatabase.gd").build_default_cards()
	var first: EnemyGenome = seed_genomes[0]
	var panel: Array[EnemyGenome] = []
	for school: String in SchoolCards.NAMES:
		panel.append(_archetype(school, first.realm))
		if panel.size() == MATCH_PAIRS:
			break
	var population: Array[EnemyGenome] = []
	for genome: EnemyGenome in seed_genomes:
		if genome.realm == first.realm:
			population.append(_repair(genome.duplicate(true) as EnemyGenome, cards))
	while population.size() < POPULATION:
		population.append(preview_rival(first.realm, "", rng))
	for generation: int in range(OFFLINE_GENERATIONS):
		var ranked: Array[Dictionary] = []
		var shared_seed: int = rng.randi()
		for genome: EnemyGenome in population:
			ranked.append({"genome": genome, "score": _fitness(genome, panel, cards, shared_seed)})
		ranked.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["score"]) > float(b["score"]))
		if generation == OFFLINE_GENERATIONS - 1:
			var result: Array[EnemyGenome] = []
			for index: int in range(ELITES):
				result.append(ranked[index]["genome"])
			return result
		population.clear()
		for index: int in range(ELITES):
			population.append(ranked[index]["genome"])
		while population.size() < POPULATION:
			var parent: EnemyGenome = _tournament(ranked, rng)
			var partner: EnemyGenome = _tournament(ranked, rng)
			var child: EnemyGenome = parent.duplicate(true) as EnemyGenome
			var cut: int = rng.randi_range(0, child.deck.size() - 1)
			for index: int in range(cut, child.deck.size()):
				child.deck[index] = partner.deck[index]
			for index: int in range(child.tactics.size()):
				if rng.randf() < 0.5:
					child.tactics[index] = partner.tactics[index]
			child.share_a = lerpf(parent.share_a, partner.share_a, rng.randf_range(-0.25, 1.25))
			child.share_b = lerpf(parent.share_b, partner.share_b, rng.randf_range(-0.25, 1.25))
			child.share_c = lerpf(parent.share_c, partner.share_c, rng.randf_range(-0.25, 1.25))
			child.share_d = lerpf(parent.share_d, partner.share_d, rng.randf_range(-0.25, 1.25))
			_mutate(child, rng)
			population.append(_repair(child, cards))
	return []


func _tournament(ranked: Array[Dictionary], rng: RandomNumberGenerator) -> EnemyGenome:
	var index: int = ranked.size() - 1
	for pick: int in range(TOURNAMENT_SIZE):
		index = mini(index, rng.randi_range(0, ranked.size() - 1))
	return ranked[index]["genome"]


func _archetype(school: String, realm: int) -> EnemyGenome:
	var enemy: EnemyGenome = EnemyGenome.new()
	enemy.id = "evolved_" + school
	enemy.display_name = school.capitalize() + " Sect Challenger"
	enemy.main_school = school
	enemy.schools = [school]
	enemy.realm = realm
	enemy.deck = RealmPreview.make_deck(school, realm)
	enemy.evolved = true
	return enemy


func _repair(genome: EnemyGenome, cards: Dictionary) -> EnemyGenome:
	var result: Dictionary = DeckRules.validate(genome.deck, genome.realm, cards)
	var main_count: int = 0
	for id: String in genome.deck:
		if id.begins_with(genome.main_school + "_"):
			main_count += 1
	var needed: int = floori(Config.deck_size(genome.realm) / 2.0)
	if not bool(result["ok"]) or main_count < needed:
		genome.deck = RealmPreview.make_deck(genome.main_school, genome.realm)
	return genome


func _mutate(genome: EnemyGenome, rng: RandomNumberGenerator) -> void:
	var shares: Array[float] = [genome.share_a, genome.share_b, genome.share_c, genome.share_d]
	var raw: Array[float] = []
	for value: float in shares:
		raw.append(value + rng.randf_range(-0.03, 0.03))
	var lower: float = -1.0
	var upper: float = 1.0
	for pass_index: int in range(32):
		var offset: float = (lower + upper) * 0.5
		var total: float = 0.0
		for index: int in range(raw.size()):
			shares[index] = clampf(raw[index] + offset, 0.15, 0.40)
			total += shares[index]
		if total < 1.0:
			lower = offset
		else:
			upper = offset
	genome.share_a = shares[0]
	genome.share_b = shares[1]
	genome.share_c = shares[2]
	genome.share_d = shares[3]
	for index: int in range(genome.tactics.size()):
		genome.tactics[index] = clampf(genome.tactics[index] + rng.randfn(0.0, 0.10), 0.10, 2.0)
	if not genome.deck.is_empty() and rng.randf() < 0.08:
		var first: int = rng.randi_range(0, genome.deck.size() - 1)
		var second: int = rng.randi_range(0, genome.deck.size() - 1)
		var id: String = genome.deck[first]
		genome.deck[first] = genome.deck[second]
		genome.deck[second] = id


func _fitness(genome: EnemyGenome, panel: Array[EnemyGenome], cards: Dictionary, seed_value: int) -> float:
	var wins: int = 0
	var rounds: int = 0
	var wrath: int = 0
	var too_short: bool = false
	for index: int in range(panel.size()):
		for side: int in range(2):
			var first: EnemyGenome = genome if side == 0 else panel[index]
			var second: EnemyGenome = panel[index] if side == 0 else genome
			var board: BattleState = _spar(first, second, cards, seed_value + index)
			wins += int(board.winner_side == side)
			rounds += board.round_number
			wrath += int(board.round_number >= Config.WRATH_START_ROUND)
			too_short = too_short or board.round_number <= 1
	var games: float = panel.size() * 2.0
	var target: float = 0.65 if genome.is_boss else 0.50
	var average: float = rounds / games
	var poor_length: float = maxf(0.0, maxf(6.0 - average, average - 12.0))
	var distinct: Dictionary = {}
	for id: String in genome.deck:
		distinct[id] = true
	return (
		100.0 - 200.0 * maxf(0.0, absf(wins / games - target) - 0.05)
		+ 15.0 * distinct.size() / genome.deck.size() + 10.0 * maxf(0.0, 1.0 - poor_length / 6.0)
		- (20.0 if too_short or wrath / games > 0.15 else 0.0)
	)


func _spar(first: EnemyGenome, second: EnemyGenome, cards: Dictionary, seed_value: int) -> BattleState:
	var profile: PlayerProfile = PlayerProfile.new()
	profile.realm = first.realm
	profile.deck = first.deck
	profile.main_school = first.main_school
	profile.hp = profile.get_max_hp()
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_value
	var board: BattleState = BattleEngine.create_initial_state(profile, second, cards, rng)
	var fighter: Dictionary = board.combatants[0]
	var budget: float = float(fighter["base_b"])
	fighter["max_hp"] = DamagePipeline.compute_hp(budget, first.share_a)
	fighter["hp"] = fighter["max_hp"]
	fighter["atk"] = DamagePipeline.compute_atk(budget, first.share_b)
	fighter["def"] = DamagePipeline.compute_def(budget, first.share_c)
	fighter["qi_regen"] = DamagePipeline.compute_qi_regen(first.share_d)
	for turn: int in range(Config.AI_MAX_TURN_SAFETY):
		if board.battle_over:
			break
		var side: int = board.active_side
		BattleEngine.start_turn(board, side, rng)
		for play: int in range(Config.MAX_CARDS_PER_TURN):
			var hand: Array = board.combatants[side]["hand"]
			var playable: int = -1
			for index: int in range(hand.size()):
				if BattleEngine.can_play_card(board, side, index, cards):
					playable = index
					break
			if playable < 0:
				break
			BattleEngine.play_card(board, side, playable, cards, rng)
		if BattleEngine.can_basic_strike(board, side):
			BattleEngine.play_basic_strike(board, side)
		if not board.battle_over:
			BattleEngine.play_meditate(board, side, rng)
	return board


func create_default_genome() -> EnemyGenome:
	var genome: EnemyGenome = EnemyGenome.new()
	genome.id = "starting_genome"
	genome.display_name = "Cultivator"
	genome.deck = RealmPreview.make_deck("sword", 0)
	return genome
