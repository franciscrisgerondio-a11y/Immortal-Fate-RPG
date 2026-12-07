class_name SchoolCombat
extends RefCounted

const RULES: Dictionary = {
	"blade": ["gash", 6, "ferocity", 6, 0.05],
	"spear": ["rend", 5, "momentum", 4, 0.06],
	"sword": ["bleed", 8, "intent", 6, 0.04],
	"fist": ["fracture", 6, "", 0, 0.0],
	"palm": ["injury", 6, "inner_force", 6, 0.05],
	"finger": ["seal", 6, "meridian", 5, 0.06],
	"fire": ["burn", 6, "kindle", 5, 0.06],
	"water": ["frost", 5, "tide", 5, 0.06],
	"thunder": ["shock", 4, "static", 5, 0.06],
	"wind": ["buffet", 4, "tailwind", 4, 0.05],
	"earth": ["sluggish", 4, "stone_skin", 5, 0.0],
	"wood": ["poison", 8, "bloom", 5, 0.0],
}
const ELEMENTS: Array[String] = ["thunder", "water", "fire", "wood", "earth", "wind"]
const STATUS_DURATION: int = 3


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


static func start_turn(actor: Dictionary, foe: Dictionary) -> int:
	var play_penalty: int = (2 if stacks(actor, "freeze") > 0 else 0) + (1 if stacks(actor, "sluggish") >= 2 else 0)
	var seal: int = mini(3, floori(stacks(actor, "seal") / 2.0))
	if seal > 0:
		var drained: int = mini(seal, int(actor["qi"]))
		actor["qi"] = int(actor["qi"]) - drained
		if drained > 0:
			_gain_qi(foe, 1)
	_heal(actor, stacks(actor, "bloom") * 0.01)
	return maxi(3, Config.MAX_CARDS_PER_TURN - play_penalty)


static func tick_damage(actor: Dictionary, foe: Dictionary, budget: int) -> int:
	var burn: int = stacks(actor, "burn")
	var poison: int = stacks(actor, "poison")
	var burn_damage: int = mini(budget, roundi(burn * int(foe["atk"]) * 0.03))
	var poison_damage: int = mini(budget - burn_damage, roundi(poison * int(actor["max_hp"]) * 0.01))
	var blocked: int = mini(poison_damage, int(actor["shield"]))
	actor["shield"] = int(actor["shield"]) - blocked
	var damage: int = burn_damage + poison_damage - blocked
	actor["hp"] = maxi(0, int(actor["hp"]) - damage)
	if burn > 0:
		_reduce(actor, "burn", 1)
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
	var power: float = card.power
	var hits: int = card.hit_count
	var enemy_key: String = enemy_status(school)
	var own_key: String = self_status(school)
	var own_count: int = stacks(actor, own_key)
	if school == "sword":
		own_count += int(actor["intent_stacks"])
	if card.consume_enemy > 0:
		var used: int = mini(card.consume_enemy, stacks(target, enemy_key))
		_reduce(target, enemy_key, used)
		if school == "sword":
			var starter_bleed: int = mini(card.consume_enemy - used, int(target["bleed_stacks"]))
			target["bleed_stacks"] -= starter_bleed
			used += starter_bleed
		if school == "finger" and card.slot_code == "S1":
			target["qi"] = maxi(0, int(target["qi"]) - mini(used, 3))
			power = 0.20
		if card.slot_code == "S4":
			hits += floori(used / 2.0)
		elif used > 0:
			hits = used
			power = 0.50 if card.slot_code == "S3" else power
		else:
			power = 0.40 if card.slot_code == "S3" else 0.30
			if card.slot_code == "S1":
				_gain_qi(actor, 1)
	if card.consume_self:
		clear(actor, own_key)
		if school == "sword":
			actor["intent_stacks"] = 0
		power += own_count * 0.25
		if school == "fist":
			var shield: int = int(actor["shield"])
			actor["shield"] = 0
			power = float(mini(shield, floori(int(target["max_hp"]) * 0.25))) / maxi(1, int(actor["atk"]))
	if school == "fist" and (card.slot_code == "S6" or card.slot_code == "D2"):
		var shield: int = int(actor["shield"])
		var spent: int = floori(shield * 0.50) if card.slot_code == "S6" else shield
		var bonus: int = mini(roundi(spent * 1.50), floori(int(target["max_hp"]) * 0.30))
		actor["shield"] = shield - spent
		power += float(bonus) / maxi(1, int(actor["atk"]))
	if card.slot_code == "S6":
		_apply_enemy(actor, target, school, card.enemy_stacks)
		power *= stacks(target, enemy_key)
	if card.hp_cost > 0.0:
		actor["hp"] = maxi(1, int(actor["hp"]) - roundi(int(actor["max_hp"]) * card.hp_cost))
	var budget: int = floori(int(target["max_hp"]) * Config.PER_CARD_HP_CAP_RATIO)
	var dealt: int = 0
	var landed_hits: int = 0
	var total_blocked: int = 0
	for hit: int in range(hits):
		if power <= 0.0 or budget <= 0 or int(target["hp"]) <= 0:
			break
		if stacks(target, "evade") > 0:
			clear(target, "evade")
			continue
		var amount: int = mini(budget, _hit(actor, target, card, power, hit))
		var bypass: int = roundi(amount * (0.50 if card.slot_code == "D1" else 0.25)) if school == "palm" else 0
		var blocked: int = mini(amount - bypass, int(target["shield"]))
		target["shield"] = int(target["shield"]) - blocked
		target["hp"] = maxi(0, int(target["hp"]) - (amount - blocked))
		dealt += amount
		landed_hits += int(amount > 0)
		total_blocked += blocked
		budget -= amount
	if school == "blade":
		actor["hp"] = mini(int(actor["max_hp"]), int(actor["hp"]) + roundi(dealt * (0.20 if card.slot_code == "D1" else 0.10)))
	if school == "fist":
		actor["shield"] = int(actor["shield"]) + roundi(dealt * 0.10)
	if school == "sword" and hits >= 3 and not bool(actor["school_passive_used"]):
		actor["school_passive_used"] = true
		add(actor, "intent", 1, 6)
	report["hits"] = landed_hits
	report["blocked"] = total_blocked
	return dealt


static func apply_dao(actor: Dictionary, school: String) -> void:
	if int(actor["realm"]) < 6 or bool(actor["dao_used"]) or actor["main_school"] != school or not RULES.has(school):
		return
	actor["dao_used"] = true
	if school == "fist":
		actor["shield"] = int(actor["shield"]) + roundi(int(actor["atk"]) * 0.15)
	else:
		var rule: Array = RULES[school]
		add(actor, str(rule[2]), 1, int(rule[3]))


static func apply_card(actor: Dictionary, target: Dictionary, card: CardDef) -> void:
	var school: String = card.school_id
	var rule: Array = RULES.get(school, [])
	if not rule.is_empty():
		if card.slot_code != "S6":
			_apply_enemy(actor, target, school, card.enemy_stacks)
		add(actor, str(rule[2]), card.self_stacks, int(rule[3]))
		if school == "wood" and card.heal_fraction > 0.0:
			add(actor, "bloom", 1, 5)
	if card.evade:
		add(actor, "evade", 1, 1, 2)
	if school == "finger" and (card.slot_code == "M" or card.slot_code == "D2"):
		target["qi"] = maxi(0, int(target["qi"]) - (1 if card.slot_code == "M" else 3))
	if school == "fire" and card.slot_code == "D2":
		add(target, "burn", stacks(target, "burn"), 6)
	if school == "water" and card.slot_code == "D2" and stacks(target, "frost") >= 4:
		_apply_enemy(actor, target, school, 1)
	_heal(actor, card.heal_fraction)
	_gain_qi(actor, card.qi_gain)
	var remaining: int = card.cleanse
	for key: String in ["bleed", "burn", "poison", "frost", "rend", "fracture", "shock", "seal", "buffet", "sluggish", "gash", "injury"]:
		var removed: int = mini(remaining, stacks(actor, key))
		_reduce(actor, key, removed)
		remaining -= removed
		if remaining == 0:
			break


static func _apply_enemy(actor: Dictionary, target: Dictionary, school: String, count: int) -> void:
	var rule: Array = RULES.get(school, [])
	if rule.is_empty() or count <= 0:
		return
	add(target, str(rule[0]), count, int(rule[1]))
	if school == "water" and stacks(target, "frost") >= 5 and stacks(target, "freeze_immunity") == 0:
		clear(target, "frost")
		add(target, "freeze", 1, 1, 1)
		add(target, "freeze_immunity", 1, 1, 3)
		_heal(actor, 0.03)


static func _hit(actor: Dictionary, target: Dictionary, card: CardDef, power: float, hit: int) -> int:
	var school: String = card.school_id
	var raw: float = power * int(actor["atk"]) * (1.10 if school == actor["affinity"] else 1.0)
	if card.true_damage:
		return maxi(0, roundi(raw))
	var rule: Array = RULES.get(school, [])
	var bonus: float = 0.0
	if not rule.is_empty():
		bonus += stacks(actor, str(rule[2])) * float(rule[4])
	if school == "sword":
		bonus += int(actor["intent_stacks"]) * Config.INTENT_DMG_PCT_PER_STACK
	if school == "fist":
		bonus += stacks(target, "fracture") * 0.04
	if school == "thunder" and hit == 0 and not bool(actor["school_passive_used"]):
		actor["school_passive_used"] = true
		bonus += 0.10
	bonus += stacks(target, "shock") * 0.12
	clear(target, "shock")
	bonus -= stacks(actor, "frost") * 0.06
	var defense: float = float(target["def"])
	var reduction: float = minf(Config.DR_CAP, defense / (defense + Config.DR_DENOM_B_MULT * float(target["base_b"])) + stacks(target, "stone_skin") * 0.08)
	reduction -= stacks(target, "rend") * 0.03 + (0.10 if school == "spear" else 0.0)
	var multiplier: float = clampf(1.0 + bonus, Config.BUFF_CLAMP_MIN, Config.BUFF_CLAMP_MAX)
	return maxi(0, roundi(raw * multiplier * _ring(school, str(target["main_school"])) * (1.0 - maxf(0.0, reduction))))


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


static func _reduce(fighter: Dictionary, key: String, count: int) -> void:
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
