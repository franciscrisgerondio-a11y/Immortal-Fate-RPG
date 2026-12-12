class_name SchoolCards
extends RefCounted

const NAMES: Dictionary = {
	"blade": "Crescent Cut|Rending Edge|Triple Draw|Shadow Step|Notch and Slice|Butcher's Reckoning|Bloodrage Cleave|Thousand Cuts|Sky Splitting Slash|Crimson Guard|Blood Oath|Hundred Demon Blade",
	"spear": "Thrusting Spear|Coiled Stance|Triple Lunge|Skirmisher's Hop|Quick Pierce|Armor Shatter Impale|Charging Dragon|Barrage of Thorns|Dragon Impale|Planted Bulwark|Siege Breaker|Heaven Piercer",
	"sword": "Dawn Edge|Poised Stance|Twin Gleam|Gleam Dash|Quick Reaping|Phantom Blade Rain|Intent Release|Orbiting Swords|Falling Star Sword|Sword Heart Guard|Sword Tide|Heaven Sundering Array",
	"fist": "Iron Knuckle|Stone Stance|Rapid Barrage|Stone Footwork|Quick Break|Bone Cracking Blow|Shield Burst|Meteor Fists|Sky Rattling Fist|Immovable Guard|Titan's Tempering|Mountain Fall Fist",
	"palm": "Gentle Wave Palm|Gather Breath|Triple Wave|Floating Cloud Step|Echo Palm|Organ Rattling Strike|Surge Release|Cascading Palms|Ocean Churning Palm|Calming Breath|Hidden Seven Wounds|Heaven Collapsing Palm",
	"finger": "Piercing Point|Open the Gate|Triple Jab|Phantom Point Step|Quick Seal|Void Burst Strike|Meridian Cascade|Flurry of Points|Heavenly Seal Strike|Qi Circulation|Soul Locking Technique|Void Sundering Finger",
	"fire": "Ember Dart|Kindle Flame|Triple Spark|Flame Leap|Flicker Burst|Ember Detonation|Furnace Roar|Meteor Shower|Crimson Lotus Fire|Heat Haze|Wildfire Sweep|Sun Scorching Pillar",
	"water": "Ice Needle|Gathering Tide|Triple Droplet|Ripple Slip|Shatter Chip|Glacier Crash|Tidal Surge|Hail Barrage|Nine Springs Torrent|Mist Veil|Frozen Domain|Absolute Zero",
	"thunder": "Spark Bolt|Charge Up|Triple Arc|Lightning Step|Quick Crackle|Storm Discharge|Overload|Chain Lightning|Wrath Bolt|Grounding Aura|Tempest Call|Nine Heavens Bolt",
	"wind": "Cutting Gust|Rising Breeze|Triple Squall|Wind Walk|Quick Gust|Cyclone Rupture|Hurricane Release|Razor Storm|Storm Dragon Descent|Eye of the Storm|Tempest Cage|Skyfall Typhoon",
	"earth": "Pebble Shot|Harden Skin|Triple Boulder|Burrow Slip|Tremor Chip|Quake Rupture|Avalanche|Landslide|Mountain Crusher|Mountain Bastion|Sinking Ground|World Shaker",
	"wood": "Thorn Seed|Sprout|Triple Seedling|Vine Sway|Quick Wilt|Withering Bloom|Verdant Burst|Briar Storm|Ancient Tree Judgment|Rebirth Blossom|Thorn Prison|Ten Thousand Flowers",
}
const SLOTS: Array[String] = ["a1", "a2", "a3", "m", "s3", "s1", "s2", "s4", "d1", "s5", "s6", "d2"]
const REALMS: Array[int] = [1, 1, 1, 1, 3, 4, 4, 4, 5, 7, 7, 8]
const COSTS: Array[int] = [1, 1, 2, 1, 2, 3, 3, 3, 5, 2, 4, 6]
const COOLDOWNS: Array[int] = [0, 0, 1, 3, 2, 2, 2, 2, 3, 3, 3, 4]
const POWERS: Array[float] = [0.75, 0.60, 0.40, 0.0, 0.78, 1.00, 1.10, 0.30, 2.65, 0.0, 1.26, 3.55]


static func add_to(cards: Dictionary) -> void:
	for school: String in NAMES:
		var joined_names: String = NAMES[school]
		var names: PackedStringArray = joined_names.split("|")
		for i: int in range(SLOTS.size()):
			var slot: String = SLOTS[i]
			var id: String = school + "_" + slot
			# The four tutorial Sword arts retain their roles and cooldowns.
			if school == "sword" and i < 4:
				var original: CardDef = cards[id]
				original.school_effects = true
				original.enemy_stacks = 1 if slot == "a1" else original.bleed_apply
				original.self_stacks = original.intent_gain
				original.bleed_apply = 0
				original.intent_gain = 0
				# Only Twin Gleam gains Bleed and the multi-hit Intent passive.
				# The plain Beast and Bandit versions keep their template damage.
				if slot == "a3":
					original.power = 0.55
				PowerBudget.fit(original)
				original.effect_text = _description(original)
				continue
			var card: CardDef = CardDef.new()
			card.id = id
			card.display_name = names[i]
			card.school_id = school
			card.slot_code = slot.to_upper()
			card.required_realm = REALMS[i]
			card.qi_cost = COSTS[i]
			card.cooldown = COOLDOWNS[i]
			card.power = POWERS[i]
			card.school_effects = true
			_configure(card, slot)
			PowerBudget.fit(card)
			card.effect_text = _description(card)
			cards[id] = card


static func _configure(card: CardDef, slot: String) -> void:
	match slot:
		"a1":
			card.enemy_stacks = 1
		"a2":
			card.self_stacks = 1
		"a3":
			card.hit_count = 3
			card.enemy_stacks = 2
		"m":
			card.card_type = CardDef.CardType.MOVEMENT
			card.evade = true
			card.self_stacks = 1
		"s3", "s1":
			card.consume_enemy = 2 if slot == "s3" else 4
			card.enemy_stack_bonus = 0.25 if slot == "s3" else 0.34
		"s2":
			card.consume_self = true
			card.self_stack_bonus = 0.25
		"s4":
			card.hit_count = 5
			# These are the first independent finishers available to earn S1.
			card.consume_enemy = {"sword": 5, "fire": 6}.get(card.school_id, 4)
			card.enemy_stack_bonus = 0.18
			# A visiting student can earn Razor Storm before Hurricane Release.
			if card.school_id == "wind":
				card.consume_self = true
				card.self_stack_bonus = 0.15
		"d1", "d2":
			card.exhaust = true
			card.enemy_stack_bonus = 0.18 if slot == "d1" else 0.22
		"s5":
			card.card_type = CardDef.CardType.DEFENSE
			card.shield_power = 0.50
			card.self_stacks = 1
		"s6":
			card.enemy_stacks = 2
			card.enemy_stack_bonus = 0.24
	if card.school_id == "fist":
		if slot == "a1":
			card.power = 0.57
			card.shield_power = 0.24
		if slot == "a2" or slot == "m":
			card.self_stacks = 0
			card.shield_power = 0.44 if slot == "a2" else 0.20
			card.power = 0.45 if slot == "a2" else 0.0
		if slot == "s5":
			card.self_stacks = 0
			card.shield_power = 0.90
		if slot == "s2":
			card.power = 0.90
			card.self_stack_bonus = 0.0
		if slot == "d1":
			card.shield_power = 1.0
	if card.school_id == "blade":
		if slot == "a2":
			card.power = 0.55
			card.heal_fraction = 0.02
		if slot == "s2" or slot == "s5":
			card.hp_cost = 0.05
		if slot == "s5":
			card.shield_power = 0.60
	if slot == "s5":
		match card.school_id:
			"palm", "wood":
				card.shield_power = 0.0
				card.heal_fraction = 0.06 if card.school_id == "palm" else 0.12
				card.cleanse = 3 if card.school_id == "wood" else 0
			"finger":
				card.shield_power = 0.0
				card.power = 0.45
				card.qi_gain = 2
			"water":
				card.shield_power = 0.60
				card.cleanse = 1
			"wind":
				card.shield_power = 0.40
				card.draw_cards = 1
			"earth":
				card.shield_power = 0.70
	if slot == "m" and card.school_id == "wind":
		card.self_stacks = 0
		card.draw_cards = 1
	if slot == "d2" and card.school_id == "thunder":
		card.true_damage = true
	if slot == "d2" and card.school_id == "wind":
		card.qi_gain = 2
	if slot == "d2" and card.school_id == "wood":
		card.heal_fraction = 0.15
		card.self_stacks = 3
	if slot == "s6" and card.school_id == "blade":
		card.self_stacks = 2
	if slot == "s6" and card.school_id == "sword":
		card.self_stacks = 2
	if slot == "a1":
		match card.school_id:
			"fire", "thunder": card.enemy_stacks = 2
			"earth": card.power = 0.83
			"finger": card.power = 0.78
	if slot == "a2":
		if card.school_id in ["thunder", "finger", "fire"]:
			card.power = 0.70
		elif card.school_id == "earth":
			card.power = 0.72
	if slot == "s1" and card.school_id == "thunder":
		card.enemy_stack_bonus = 0.42
	if slot == "s2" and card.school_id == "thunder":
		card.self_stack_bonus = 0.32
	if slot == "d1" and card.school_id in ["sword", "thunder"]:
		card.enemy_stack_bonus = 0.32
	if slot == "d1":
		match card.school_id:
			"spear", "finger", "water", "thunder", "wind": card.enemy_stacks = 2
			"fire", "sword", "wood": card.enemy_stacks = 3
			"earth": card.shield_power = 0.45
	if slot == "d2":
		match card.school_id:
			"blade", "palm", "sword":
				card.consume_self = true
				card.self_stack_bonus = 0.15
				if card.school_id == "sword":
					card.hit_count = 7
					card.power = 0.52
					card.self_stack_bonus = 0.18
			"earth": card.enemy_stacks = 2
			"fire": card.enemy_stacks = 2


static func _description(card: CardDef) -> String:
	var parts: Array[String] = []
	if card.power > 0.0:
		parts.append("%d%% ATK × %d" % [roundi(card.power * 100), card.hit_count])
	var enemy_stack: String = SchoolCombat.enemy_status(card.school_id).capitalize()
	var self_stack: String = SchoolCombat.self_status(card.school_id).capitalize()
	if card.consume_enemy > 0:
		parts.append("Detonate up to %d %s for +%d%% ATK each" % [
			card.consume_enemy, enemy_stack, roundi(card.enemy_stack_bonus * 100),
		])
	elif card.enemy_stack_bonus > 0.0:
		parts.append("+%d%% ATK per existing %s (max %d)" % [
			roundi(card.enemy_stack_bonus * 100), enemy_stack, SchoolCombat.FINISHER_STACK_CAP,
		])
	if card.self_stack_bonus > 0.0:
		parts.append("Spend %s for +%d%% ATK each" % [self_stack, roundi(card.self_stack_bonus * 100)])
	var shield_conversion: Vector3 = SchoolCombat.shield_conversion(card)
	if shield_conversion.x > 0.0:
		parts.append("Convert %d%% of Shield to damage at %d%% value (max %d%% target HP)" % [
			roundi(shield_conversion.x * 100), roundi(shield_conversion.y * 100), roundi(shield_conversion.z * 100),
		])
	if card.enemy_stacks > 0:
		parts.append("Double Burn, or apply 2 at zero" if card.school_id == "fire" and card.slot_code == "D2"
			else "Apply %d %s" % [card.enemy_stacks, enemy_stack])
	if card.self_stacks > 0:
		parts.append("Gain %d %s" % [card.self_stacks, self_stack])
	if card.shield_power > 0.0:
		parts.append("Shield %d%% ATK" % roundi(card.shield_power * 100))
	if card.heal_fraction > 0.0:
		parts.append("Heal %d%% max HP" % roundi(card.heal_fraction * 100))
	if card.evade:
		parts.append("Evade next hit")
	if card.cleanse > 0:
		parts.append("Cleanse %d" % card.cleanse)
	if card.qi_gain > 0:
		parts.append("Gain %d Qi" % card.qi_gain)
	if card.hp_cost > 0.0:
		parts.append("Spend %d%% max HP" % roundi(card.hp_cost * 100))
	if card.draw_cards > 0:
		parts.append("Draw %d" % card.draw_cards)
	if card.true_damage:
		parts.append("True damage")
	match "%s_%s" % [card.school_id, card.slot_code]:
		"spear_D2": parts.append("Halve enemy damage reduction")
		"blade_D1": parts.append("Double lifesteal")
		"palm_D1": parts.append("50% bypasses Shield")
		"finger_M": parts.append("At 2 Seal, spend 1 to drain 1 Qi")
		"finger_S1": parts.append("Drain 1 Qi per Seal spent, max 3. Gain 1 Qi if 2 or more drained")
		"finger_D2": parts.append("Drain 2 Qi; 3 at 4 Seal")
		"water_D2": parts.append("Add 1 Frost at 4 Frost")
		"thunder_S5": parts.append("Clear own Shock")
		"wood_S2": parts.append("Heal 2% max HP per Bloom spent")
	if card.exhaust:
		parts.append("Exhaust")
	return ". ".join(parts)
