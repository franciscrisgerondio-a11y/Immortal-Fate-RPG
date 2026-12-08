class_name RealmPreview
extends RefCounted

const GUARDIAN_SCHOOLS: Array[String] = ["spear", "water", "fire", "wood", "fist", "wind", "earth", "thunder"]
const GUARDIAN_NAMES: Array[String] = [
	"Foundation Guardian", "Crystal Keeper", "Golden Forge Warden", "Keeper of the Soul Grove",
	"Severing Mountain Sentinel", "Dao Wind Arbiter", "Void Gate Keeper", "Ascension Arbiter",
]
const MATERIAL_COUNTS: Array[int] = [1, 5, 5, 2, 5, 3, 1, 1]
const QI_TYPES: Array[String] = ["Fire", "Water", "Thunder", "Wind", "Earth", "Wood"]
const TREASURES: Array[String] = ["sunward_jade", "moonward_pearl", "starward_ore"]


static func guardian(target_realm: int) -> EnemyGenome:
	var index: int = target_realm - 1
	var enemy: EnemyGenome = EnemyGenome.new()
	enemy.id = "tribulation_%d" % target_realm
	enemy.display_name = GUARDIAN_NAMES[index]
	enemy.realm = target_realm
	enemy.main_school = GUARDIAN_SCHOOLS[index]
	enemy.schools = [enemy.main_school]
	enemy.deck = make_deck(enemy.main_school, target_realm)
	enemy.is_boss = true
	enemy.xp_mult = Config.BOSS_XP_MULT
	enemy.evolved = true
	return enemy


static func make_deck(school: String, realm_index: int, secondary: String = "") -> Array[String]:
	var deck: Array[String] = [
		school + "_a1", school + "_a1", school + "_a2", school + "_a2",
		school + "_a3", school + "_m", "universal_qi_shield", "universal_qi_shield",
	]
	if realm_index >= 1:
		deck.append_array([school + "_a3", school + "_m"])
	if realm_index >= 2:
		deck[9] = school + "_s3"
	if realm_index >= 3:
		if secondary.is_empty() or secondary == school:
			deck.append_array([school + "_s1", school + "_s2"])
		else:
			deck.append_array([secondary + "_a1", secondary + "_a2"])
	if realm_index >= 4:
		deck[8] = school + "_d1"
	if realm_index >= 6:
		deck[3] = school + "_s5"
		deck[7] = school + "_s6"
	if realm_index >= 7:
		deck[1] = school + "_d2"
		deck[3] = school + "_a2"
	return deck


static func material_count(realm: int) -> int:
	return MATERIAL_COUNTS[mini(realm, MATERIAL_COUNTS.size() - 1)]


static func path_options(profile: PlayerProfile) -> Array[String]:
	match profile.realm + 1:
		1, 4:
			return ["Mortal", "Earthly", "Heavenly"]
		2:
			var affinities: Array[String] = []
			for school: String in profile.schools:
				affinities.append(school.capitalize())
			return affinities
		3:
			return ["Grade I", "Grade II", "Grade III", "Grade IV", "Grade V"]
		5:
			return ["Iron Spirit", "Clear Spirit", "Living Spirit"]
		7:
			return ["HP + ATK", "HP + DEF", "ATK + DEF"]
	return []


static func requirements(profile: PlayerProfile, choice: String) -> Dictionary:
	var required: Dictionary = {}
	var realm: int = profile.realm + 1
	if realm == 1 or realm == 4:
		if choice == "Earthly":
			var gathered: int = 0
			for element: String in QI_TYPES:
				var id: String = "qi_" + element.to_lower()
				if profile.get_item_count(id) > 0:
					required[id] = 1
					gathered += 1
					if gathered == 3:
						break
			if gathered < 3:
				required["three_elemental_qi"] = 1
		elif choice == "Heavenly":
			for element: String in QI_TYPES:
				required["qi_" + element.to_lower()] = 1
			for treasure: String in TREASURES:
				required[treasure] = 1
	elif realm == 3:
		var grade: int = path_options(profile).find(choice)
		if grade > 0:
			required["core_orb"] = grade
	return required


static func can_choose(profile: PlayerProfile, choice: String) -> bool:
	if choice not in path_options(profile):
		return false
	var required: Dictionary = requirements(profile, choice)
	for id: String in required:
		if profile.get_item_count(id) < int(required[id]):
			return false
	return true


static func commit_next_path(profile: PlayerProfile) -> void:
	var options: Array[String] = path_options(profile)
	if options.is_empty():
		return
	var choice: String = profile.next_gate_choice
	if not can_choose(profile, choice):
		choice = options[0]
	var required: Dictionary = requirements(profile, choice)
	for id: String in required:
		profile.add_item(id, -int(required[id]))
	var target: int = profile.realm + 1
	profile.realm_choices[str(target)] = choice
	if target == 1 or target == 4:
		profile.path_bonus += [0.03, 0.06, 0.10][options.find(choice)]
	if target == 3:
		profile.core_qi_bonus = options.find(choice)
	profile.next_gate_choice = ""


static func grant_path_material(profile: PlayerProfile) -> void:
	profile.gate_victories += 1
	var index: int = profile.gate_victories - 1
	var element: String = QI_TYPES[index % QI_TYPES.size()]
	if profile.get_item_count("qi_" + element.to_lower()) < 2:
		profile.add_item("qi_" + element.to_lower(), 1)
	if index % 2 == 0:
		var treasure: String = TREASURES[posmod(floori(index / 2.0), TREASURES.size())]
		if profile.get_item_count(treasure) < 2:
			profile.add_item(treasure, 1)
	if profile.realm == 2 and profile.get_item_count("core_orb") < 4:
		profile.add_item("core_orb", 1)


static func apply_unlocks(profile: PlayerProfile) -> void:
	var slots: int = 3 if profile.realm >= 5 else (2 if profile.realm >= 1 else 1)
	for school: String in SchoolCards.NAMES:
		if profile.schools.size() >= slots:
			break
		if school not in profile.schools:
			profile.schools.append(school)

	var new_deck: Array[String] = make_deck(profile.main_school, profile.realm)
	for id: String in new_deck:
		profile.collection[id] = maxi(int(profile.collection.get(id, 0)), new_deck.count(id))
	for school: String in profile.schools:
		for slot: String in ["a1", "a2", "a3", "m"]:
			var id: String = school + "_" + slot
			profile.collection[id] = maxi(1, int(profile.collection.get(id, 0)))
	for id: String in new_deck:
		if profile.deck.size() < Config.deck_size(profile.realm) and profile.deck.count(id) < new_deck.count(id):
			profile.deck.append(id)
