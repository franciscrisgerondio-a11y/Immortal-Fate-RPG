class_name SchoolCombat
extends RefCounted

const RULES: Dictionary = {
	"blade": ["gash", 6, "ferocity", 6, 0.05],
	"spear": ["rend", 5, "momentum", 4, 0.06],
	"sword": ["bleed", 8, "intent", 6, Config.INTENT_DMG_PCT_PER_STACK],
	"fist": ["fracture", 6, "", 0, 0.0],
	"palm": ["injury", 6, "inner_force", 6, 0.05],
	"finger": ["seal", 6, "meridian", 5, 0.06],
	"fire": ["burn", 6, "kindle", 5, 0.06],
	"water": ["frost", 5, "tide", 5, 0.06],
	"thunder": ["shock", 4, "static", 5, 0.06],
	"wind": ["buffet", 4, "tailwind", 4, 0.04],
	"earth": ["sluggish", 4, "stone_skin", 5, 0.0],
	"wood": ["poison", 8, "bloom", 5, 0.0],
}
const ELEMENTS: Array[String] = ["thunder", "water", "fire", "wood", "earth", "wind"]
const STATUS_DURATION: int = 3
const FINISHER_STACK_CAP: int = 4
const POISON_HP_PER_STACK := 0.01
const BLOOM_HP_PER_STACK := 0.0075


static func enemy_status(school: String) -> String:
	var rule: Array = RULES.get(school, [])
	return "" if rule.is_empty() else str(rule[0])


static func self_status(school: String) -> String:
	var rule: Array = RULES.get(school, [])
	return "" if rule.is_empty() else str(rule[2])


static func stacks(fighter: Dictionary, key: String) -> int:
	var statuses: Dictionary = fighter["statuses"]
	var entry: Dictionary = statuses.get(key, {})
	return int(entry.get("count", 0))


static func clear(fighter: Dictionary, key: String) -> void:
	var statuses: Dictionary = fighter["statuses"]
	statuses.erase(key)


static func add(fighter: Dictionary, key: String, count: int, cap: int, duration: int = STATUS_DURATION) -> void:
	if key.is_empty() or count <= 0:
		return
	var statuses: Dictionary = fighter["statuses"]
	statuses[key] = {"count": mini(cap, stacks(fighter, key) + count), "turns": duration}


static func card_cost(state: BattleState, fighter: Dictionary, card: CardDef) -> int:
	return card.qi_cost + (1 if state.cards_played_this_turn == 0 and stacks(fighter, "buffet") >= 2 else 0)


static func start_turn(actor: Dictionary) -> int:
	var play_penalty: int = (2 if stacks(actor, "freeze") > 0 else 0) + (1 if stacks(actor, "sluggish") >= 2 else 0)
	if stacks(actor, "seal") >= 3 and int(actor["qi"]) > 0:
		spend(actor, "seal", 3)
		actor["qi"] = int(actor["qi"]) - 1
	_heal(actor, stacks(actor, "bloom") * BLOOM_HP_PER_STACK)
	return maxi(3, Config.MAX_CARDS_PER_TURN - play_penalty)


static func tick_damage(actor: Dictionary, foe: Dictionary, budget: int, report: Dictionary = {}) -> int:
	var burn: int = stacks(actor, "burn")
	var poison: int = stacks(actor, "poison")
	var burn_damage: int = mini(budget, roundi(burn * int(foe["atk"]) * 0.045))
	var poison_damage: int = mini(budget - burn_damage, roundi(poison * int(actor["max_hp"]) * POISON_HP_PER_STACK))
	var blocked: int = mini(poison_damage, int(actor["shield"]))
	if burn_damage > 0 or poison_damage > 0:
		report["burn"] = mini(int(actor["hp"]), burn_damage)
		report["burn_shielded"] = report["burn"] if int(actor["shield"]) > 0 else 0
		report["poison"] = mini(int(actor["hp"]) - int(report["burn"]), poison_damage - blocked)
		report["blocked"] = blocked
	actor["shield"] = int(actor["shield"]) - blocked
	var damage: int = burn_damage + poison_damage - blocked
	actor["hp"] = maxi(0, int(actor["hp"]) - damage)
	if burn > 0:
		spend(actor, "burn", 1)
	return damage


static func expire(actor: Dictionary) -> void:
	var statuses: Dictionary = actor["statuses"]
	for key: String in statuses.keys():
		var entry: Dictionary = statuses[key]
		entry["turns"] = int(entry["turns"]) - 1
		if int(entry["turns"]) <= 0:
			statuses.erase(key)


static func damage_card(actor: Dictionary, target: Dictionary, card: CardDef, report: Dictionary = {}) -> int:
	var school: String = card.school_id
	var enemy_key: String = enemy_status(school)
	var own_key: String = self_status(school)
	var enemy_limit: int = card.consume_enemy if card.consume_enemy > 0 else FINISHER_STACK_CAP
	var enemy_stacks: int = mini(stacks(target, enemy_key), enemy_limit)
	var own_stacks: int = stacks(actor, own_key) if card.consume_self else 0
	var bonus_power: float = enemy_stacks * card.enemy_stack_bonus + own_stacks * card.self_stack_bonus
	if card.hp_cost > 0.0:
		actor["hp"] = maxi(1, int(actor["hp"]) - roundi(int(actor["max_hp"]) * card.hp_cost))
		report["hp_after_cost"] = actor["hp"]
	var budget: int = floori(int(target["max_hp"]) * Config.PER_CARD_HP_CAP_RATIO)
	var dealt: int = 0
	var landed_hits: int = 0
	var total_blocked: int = 0
	for attempt: int in range(card.hit_count):
		if card.power <= 0.0 or budget <= 0 or int(target["hp"]) <= 0:
			break
		if evade_hit(target):
			continue
		var first_contact: bool = landed_hits == 0
		var power: float = card.power
		if first_contact:
			if card.consume_enemy > 0:
				spend(target, enemy_key, enemy_stacks)
			if card.consume_self:
				spend(actor, own_key, own_stacks)
				report["spent_stance"] = own_stacks
			var old_shield: int = actor["shield"]
			power += bonus_power + _convert_shield(actor, target, card)
			if old_shield > int(actor["shield"]):
				report["converted"] = old_shield - int(actor["shield"])
		var amount: int = mini(budget, hit_damage(actor, target, power, card, first_contact))
		var bypass: int = roundi(amount * (0.50 if card.slot_code == "D1" else 0.25)) if school == "palm" else 0
		var blocked: int = mini(amount - bypass, int(target["shield"]))
		if int(target["shield"]) > 0:
			report["shielded"] = int(report.get("shielded", 0)) + mini(amount, int(target["hp"]) + blocked)
		target["shield"] = int(target["shield"]) - blocked
		target["hp"] = maxi(0, int(target["hp"]) - (amount - blocked))
		dealt += amount
		landed_hits += int(amount > 0)
		total_blocked += blocked
		budget -= amount
	if school == "blade":
		var before: int = actor["hp"]
		actor["hp"] = mini(int(actor["max_hp"]), int(actor["hp"]) + roundi(dealt * (0.20 if card.slot_code == "D1" else 0.10)))
		report["lifesteal"] = int(actor["hp"]) - before
	if school == "fist":
		actor["shield"] = int(actor["shield"]) + roundi(dealt * 0.10)
	if school == "sword" and landed_hits >= 2 and not bool(actor["school_passive_used"]):
		actor["school_passive_used"] = true
		add(actor, "intent", 1, 6)
	report["hits"] = landed_hits
	report["blocked"] = total_blocked
	if landed_hits > 0:
		if card.consume_enemy > 0 and enemy_stacks > 0:
			report["detonated"] = enemy_stacks
		if school == "finger" and card.slot_code == "S1":
			var drained: int = mini(int(target["qi"]), mini(enemy_stacks, 3))
			target["qi"] = int(target["qi"]) - drained
			if drained >= 2:
				_gain_qi(actor, 1)
		if school == "wood" and card.slot_code == "S2":
			_heal(actor, own_stacks * 0.02)
	return dealt


static func shield_conversion(card: CardDef) -> Vector3:
	if card.school_id == "fist":
		match card.slot_code:
			"S2": return Vector3(1.0, 1.0, 0.25)
			"S6": return Vector3(0.5, 1.5, 0.30)
			"D2": return Vector3(1.0, 1.5, 0.30)
	return Vector3.ZERO


static func _convert_shield(actor: Dictionary, target: Dictionary, card: CardDef) -> float:
	var conversion: Vector3 = shield_conversion(card)
	if conversion.x == 0.0:
		return 0.0
	var cap: int = floori(int(target["max_hp"]) * conversion.z)
	var spent: int = mini(floori(int(actor["shield"]) * conversion.x), ceili(cap / conversion.y))
	actor["shield"] = int(actor["shield"]) - spent
	var bonus: int = mini(roundi(spent * conversion.y), cap)
	return float(bonus) / maxi(1, int(actor["atk"]))


static func evade_hit(target: Dictionary) -> bool:
	if stacks(target, "evade") == 0:
		return false
	clear(target, "evade")
	return true


static func apply_dao(actor: Dictionary, school: String) -> void:
	if int(actor["realm"]) < 6 or bool(actor["dao_used"]) or actor["main_school"] != school or not RULES.has(school):
		return
	actor["dao_used"] = true
	if school == "fist":
		actor["shield"] = int(actor["shield"]) + roundi(int(actor["atk"]) * 0.15)
	else:
		var rule: Array = RULES[school]
		add(actor, str(rule[2]), 1, int(rule[3]))


static func apply_card(actor: Dictionary, target: Dictionary, card: CardDef, connected: bool, report: Dictionary = {}) -> int:
	var school: String = card.school_id
	var rule: Array = RULES.get(school, [])
	var gained_marks: int = 0
	if not rule.is_empty():
		if connected:
			var applied: int = card.enemy_stacks
			var enemy_key: String = str(rule[0])
			var existing: int = stacks(target, enemy_key)
			if school == "fire" and card.slot_code == "D2" and existing > 0:
				applied = existing
			if school == "water" and card.slot_code == "D2" and existing >= 4:
				applied = 1
			_apply_enemy(actor, target, school, applied)
			gained_marks = stacks(target, enemy_key) - existing
		add(actor, str(rule[2]), card.self_stacks, int(rule[3]))
		if school == "wood" and card.heal_fraction > 0.0:
			add(actor, "bloom", 1, 5)
	if card.evade:
		add(actor, "evade", 1, 1, 2)
	if school == "finger":
		if card.slot_code == "M" and stacks(target, "seal") >= 2 and int(target["qi"]) > 0:
			spend(target, "seal", 1)
			target["qi"] = int(target["qi"]) - 1
		elif connected and card.slot_code == "D2":
			var drain: int = 2 + int(stacks(target, "seal") >= 4)
			target["qi"] = maxi(0, int(target["qi"]) - drain)
	if school == "thunder" and card.slot_code == "S5":
		clear(actor, "shock")
	if card.heal_fraction > 0.0:
		var before: int = actor["hp"]
		_heal(actor, card.heal_fraction)
		report["card_heal"] = int(actor["hp"]) - before
	_gain_qi(actor, card.qi_gain)
	var remaining: int = card.cleanse
	for key: String in ["bleed", "burn", "poison", "frost", "rend", "fracture", "shock", "seal", "buffet", "sluggish", "gash", "injury"]:
		var removed: int = mini(remaining, stacks(actor, key))
		spend(actor, key, removed)
		remaining -= removed
		if remaining == 0:
			break
	if card.cleanse > 0:
		report["cleansed"] = card.cleanse - remaining
	return gained_marks


static func _apply_enemy(actor: Dictionary, target: Dictionary, school: String, count: int) -> void:
	var rule: Array = RULES.get(school, [])
	if rule.is_empty() or count <= 0:
		return
	add(target, str(rule[0]), count, int(rule[1]))
	if school == "water" and stacks(target, "frost") >= 5 and stacks(target, "freeze_immunity") == 0:
		add(target, "freeze", 1, 1, 1)
		add(target, "freeze_immunity", 1, 1, 3)
		_heal(actor, 0.03)


static func hit_damage(actor: Dictionary, target: Dictionary, power: float, card: CardDef = null,
	first_contact: bool = true) -> int:
	if power <= 0.0:
		return 0
	var school: String = card.school_id if card != null else ""
	var raw: float = power * int(actor["atk"]) * (1.10 if not school.is_empty() and school == actor["affinity"] else 1.0)
	var rule: Array = RULES.get(school, [])
	var bonus: float = 0.0
	if not rule.is_empty():
		bonus += stacks(actor, str(rule[2])) * float(rule[4])
	elif school.is_empty():
		bonus += stacks(actor, "intent") * Config.INTENT_DMG_PCT_PER_STACK
	if school == "fist":
		bonus += stacks(target, "fracture") * 0.04
	if school == "blade":
		bonus += stacks(target, "gash") * 0.025
	if school == "palm":
		bonus += stacks(target, "injury") * 0.07
	if school == "fire":
		bonus += stacks(target, "burn") * 0.045
	if school == "thunder" and first_contact and not bool(actor["school_passive_used"]):
		actor["school_passive_used"] = true
		bonus += 0.10
	var shock: int = stacks(target, "shock")
	if school == "thunder":
		bonus += shock * 0.075
	else:
		bonus += shock * 0.12
		clear(target, "shock")
	bonus -= stacks(actor, "frost") * 0.04
	var multiplier: float = clampf(1.0 + bonus, Config.BUFF_CLAMP_MIN, Config.BUFF_CLAMP_MAX)
	if card != null and card.true_damage:
		return maxi(1, roundi(raw * multiplier))
	var reduction: float = DamagePipeline.defense_reduction(int(target["def"]), float(target["base_b"]))
	reduction = minf(Config.DR_CAP, reduction + stacks(target, "stone_skin") * 0.06)
	reduction -= stacks(target, "rend") * 0.03 + (0.07 if school == "spear" else 0.0)
	if school == "spear" and card.slot_code == "D2":
		reduction *= 0.5
	return maxi(1, roundi(raw * multiplier * _ring(school, str(target["main_school"])) * (1.0 - maxf(0.0, reduction))))


static func _ring(attacker: String, defender: String) -> float:
	var index: int = ELEMENTS.find(attacker)
	var foe: int = ELEMENTS.find(defender)
	if index < 0 or foe < 0:
		return 1.0
	if (index + 1) % ELEMENTS.size() == foe:
		return 1.15
	if (foe + 1) % ELEMENTS.size() == index:
		return 0.90
	return 1.0


static func spend(fighter: Dictionary, key: String, count: int) -> void:
	if count <= 0:
		return
	var statuses: Dictionary = fighter["statuses"]
	var entry: Dictionary = statuses.get(key, {})
	if entry.is_empty():
		return
	entry["count"] = int(entry["count"]) - count
	if int(entry["count"]) <= 0:
		statuses.erase(key)


static func _gain_qi(fighter: Dictionary, amount: int) -> void:
	fighter["qi"] = mini(int(fighter["max_qi"]), int(fighter["qi"]) + amount)


static func _heal(fighter: Dictionary, fraction: float) -> void:
	var max_hp: int = int(fighter["max_hp"])
	fighter["hp"] = mini(max_hp, int(fighter["hp"]) + roundi(max_hp * fraction))
