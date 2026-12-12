extends RefCounted

# Runtime only reads reviewed champions bundled with the game. No fitness
# matches, mutation, or writing to the player's save directory.
const ROOT := "res://data/champions/"


static func path_for(school: String, realm: int, boss: bool) -> String:
	return ROOT + "%s_%d_%s.tres" % [school, realm + 1, "boss" if boss else "rival"]


static func baseline(school: String, realm: int, boss: bool = false) -> EnemyGenome:
	var enemy := EnemyGenome.new()
	enemy.id = "evolved_" + school
	enemy.display_name = school.capitalize() + " Sect Challenger"
	enemy.main_school = school
	enemy.schools = [school]
	enemy.realm = realm
	enemy.is_boss = boss
	enemy.deck = RealmPreview.make_deck(school, realm)
	enemy.evolved = true
	match school:
		"blade", "spear", "fire": enemy.tactics = [1.2, 0.35, 0.3, 0.5, 1.7, 0.7]
		"earth", "fist", "wood": enemy.tactics = [1.0, 0.9, 0.3, 0.65, 1.0, 1.5]
		"finger", "water", "wind": enemy.tactics = [1.0, 0.6, 0.55, 0.9, 1.1, 1.1]
		_: enemy.combo_priority = 1.35
	return enemy


static func valid(enemy: EnemyGenome, cards: Dictionary) -> bool:
	if enemy == null or enemy.main_school not in SchoolCards.NAMES or enemy.realm < 0 or enemy.realm >= Config.REALM_COUNT:
		return false
	if enemy.tactics.size() != 6 or enemy.beam_width < 4 or enemy.beam_width > Config.AI_BEAM_WIDTH or not (enemy.combo_priority >= 0.3 and enemy.combo_priority <= 2.0):
		return false
	for weight: float in enemy.tactics:
		if not (weight >= 0.1 and weight <= 2.0):
			return false
	var total := 0.0
	for share: float in [enemy.share_a, enemy.share_b, enemy.share_c, enemy.share_d]:
		if not (share >= 0.14999 and share <= 0.40001):
			return false
		total += share
	var main_count := 0
	for id: String in enemy.deck:
		main_count += int(id.begins_with(enemy.main_school + "_"))
	return is_equal_approx(total, 1.0) and main_count * 2 >= enemy.deck.size() and DeckRules.validate(enemy.deck, enemy.realm, cards)["ok"]


static func champion(school: String, realm: int, boss: bool, cards: Dictionary) -> EnemyGenome:
	if school not in SchoolCards.NAMES:
		return null
	var path := path_for(school, realm, boss)
	if not ResourceLoader.exists(path):
		return null
	var saved := ResourceLoader.load(path) as EnemyGenome
	if valid(saved, cards) and saved.main_school == school and saved.realm == realm and saved.is_boss == boss:
		return saved.duplicate(true) as EnemyGenome
	push_warning("Ignoring invalid combat profile " + path)
	return null


static func rival(school: String, realm: int, cards: Dictionary, variant: int = 0) -> EnemyGenome:
	var saved := champion(school, realm, false, cards)
	if saved != null:
		return saved
	var fallback := baseline(school, realm)
	# Select a fixed dueling style from the encounter seed, without training.
	match posmod(variant, 3):
		1: fallback.tactics = [1.15, 0.4, 0.3, 0.6, 1.6, 0.8]
		2: fallback.tactics = [1.0, 0.85, 0.45, 0.7, 1.0, 1.4]
	return fallback


static func random_rival(realm: int, player_school: String, rng: RandomNumberGenerator, cards: Dictionary) -> EnemyGenome:
	var schools: Array = SchoolCards.NAMES.keys()
	var school: String = schools[rng.randi_range(0, schools.size() - 1)]
	if school == player_school and rng.randf() < 0.30:
		school = schools[(schools.find(school) + 1) % schools.size()]
	return rival(school, realm, cards, rng.randi())
