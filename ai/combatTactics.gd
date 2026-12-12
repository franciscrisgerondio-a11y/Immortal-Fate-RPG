extends RefCounted

# These public facts travel with a cloned battle. Simulation never updates the live model.
const PREPARE := "Prepare"
const PRESS := "Press"
const LAST_STAND := "Last stand"
const SIGNATURES := {
	"blade": ["a3", "s1"], "spear": ["a3", "s4"], "sword": ["a3", "s2"],
	"fist": ["a2", "s2"], "palm": ["a2", "s2"], "finger": ["a3", "s1"],
	"fire": ["a3", "s3"], "water": ["a1", "a3"], "thunder": ["a3", "s3"],
	"wind": ["a2", "s2"], "earth": ["a2", "s2"], "wood": ["a2", "s2"],
}


static func initialize(fighter: Dictionary, boss: bool) -> void:
	fighter["boss"] = boss
	fighter["phase"] = PREPARE if boss else ""
	fighter["surge"] = "idle"
	fighter["last_heavy_turn"] = -1
	fighter["observed"] = {"attack": 0, "guard": 0, "setup": 0, "saved": 0, "turns": 0,
		"spent": 0, "overflow": 0, "combos": 0, "finishers": 0}
	update_phase(fighter)


static func update_phase(fighter: Dictionary) -> void:
	if not fighter["boss"]:
		return
	var health := float(fighter["hp"]) / int(fighter["max_hp"])
	if health <= 0.30:
		fighter["phase"] = LAST_STAND
	elif health <= 0.65 and fighter["phase"] == PREPARE:
		fighter["phase"] = PRESS
	if fighter["surge"] == "charging" and int(fighter["hp"]) <= int(fighter["break_hp"]):
		fighter["surge"] = "broken"


static func end_turn(fighter: Dictionary, qi_before_recovery: int, gain: int) -> void:
	var history: Dictionary = fighter["observed"]
	history["turns"] += 1
	history["saved"] += int(qi_before_recovery >= 2)
	history["overflow"] += maxi(0, qi_before_recovery + gain - int(fighter["max_qi"]))
	if fighter["boss"]:
		fighter["surge"] = "idle"
		if int(history["turns"]) % 3 == 1 and int(fighter["hp"]) > ceili(int(fighter["max_hp"]) * 0.10):
			fighter["surge"] = "charging"
			fighter["break_hp"] = int(fighter["hp"]) - ceili(int(fighter["max_hp"]) * 0.10)


static func intent(fighter: Dictionary) -> String:
	if fighter["boss"]:
		match fighter["surge"]:
			"charging":
				return "%s · Heavy art · Break with %d HP damage" % [
					fighter["phase"], int(fighter["hp"]) - int(fighter["break_hp"])]
			"releasing": return "%s · Heavy art" % fighter["phase"]
			"broken": return "%s · Interrupted · Guard" % fighter["phase"]
		match fighter["phase"]:
			LAST_STAND: return "Last stand · Finish the duel"
			PRESS: return "Press · Attack"
			_: return "Prepare · Build a combo"
	if int(fighter["hp"]) * 4 <= int(fighter["max_hp"]):
		return "Guard · Survive"
	return "Build " + SchoolCombat.enemy_status(fighter["main_school"]).capitalize() if SIGNATURES.has(fighter["main_school"]) else "Attack"


static func category(card: CardDef) -> String:
	if card == null:
		return "attack"
	if card.evade or card.shield_power > 0 or card.heal_fraction > 0:
		return "guard"
	if card.enemy_stacks > 0 or card.self_stacks > 0:
		return "setup"
	return "attack"


static func observe(actor: Dictionary, card: CardDef, cost: int, combo: bool) -> void:
	var history: Dictionary = actor["observed"]
	history[category(card)] += 1
	history["spent"] += cost
	if card != null:
		if card.exhaust or (card.power > 0.0 and card.qi_cost >= Config.HEAVY_ATTACK_QI_MIN):
			actor["last_heavy_turn"] = history["turns"]
		history["finishers"] += int(is_finisher(card))
		history["combos"] += int(combo)


static func predict(fighter: Dictionary) -> String:
	var history: Dictionary = fighter["observed"]
	var best := "balanced"
	var count := 1
	for key: String in ["attack", "guard", "setup"]:
		if int(history[key]) > count:
			best = key
			count = history[key]
	if int(history["turns"]) >= 2 and int(history["saved"]) * 2 > int(history["turns"]):
		return "saving"
	return best


static func is_finisher(card: CardDef) -> bool:
	return card.consume_enemy > 0 or card.consume_self or card.enemy_stack_bonus > 0 or SchoolCombat.shield_conversion(card).x > 0


static func primed(actor: Dictionary, target: Dictionary, card: CardDef) -> bool:
	return (card.enemy_stack_bonus > 0 and SchoolCombat.stacks(target, SchoolCombat.enemy_status(card.school_id)) > 0
		or card.consume_self and SchoolCombat.stacks(actor, SchoolCombat.self_status(card.school_id)) > 0
		or SchoolCombat.shield_conversion(card).x > 0 and int(actor["shield"]) > 0)


# Reserve promising openers even when their immediate score is low. Shared
# mark/Shield rules let off-school cards participate in mixed decks.
static func setup_value(actor: Dictionary, card: CardDef, cards: Dictionary) -> float:
	if not SIGNATURES.has(card.school_id) and card.shield_power <= 0:
		return 0.0
	var pair: Array = SIGNATURES.get(card.school_id, [])
	var value := 0.0
	for id: String in actor["hand"]:
		var next: CardDef = cards[id]
		if id == card.id or int(actor["cooldowns"].get(id, 0)) > 1:
			continue
		if card.shield_power > 0 and SchoolCombat.shield_conversion(next).x > 0:
			value = 1.0
		if next.school_id != card.school_id:
			continue
		if not pair.is_empty() and card.slot_code.to_lower() == pair[0] and next.slot_code.to_lower() == pair[1]:
			return 1.5
		if card.enemy_stacks > 0 and next.enemy_stack_bonus > 0 or card.self_stacks > 0 and next.consume_self:
			value = 1.0
	return value


static func status_value(actor: Dictionary, target: Dictionary) -> float:
	var value := 0.0
	for key: String in target["statuses"]:
		var count := SchoolCombat.stacks(target, key)
		match key:
			"seal": value += 0.10 * floori(count / 3.0) + 0.012 * (count % 3)
			"buffet", "sluggish": value += 0.07 if count >= 2 else 0.01
			"freeze": value += 0.12
			"bleed", "burn": value += float(actor["atk"]) * count * (0.035 if key == "bleed" else 0.045) / int(target["max_hp"])
			"poison": value += SchoolCombat.POISON_HP_PER_STACK * count * int(target["statuses"][key]["turns"])
			"shock": value += count * (0.04 if actor["main_school"] == "thunder" else 0.022)
			"gash", "fracture", "rend", "injury", "frost": value += count * 0.025
	for key: String in actor["statuses"]:
		var count := SchoolCombat.stacks(actor, key)
		match key:
			"evade": value += 0.07
			"bloom": value += minf(1.0 - float(actor["hp"]) / int(actor["max_hp"]), SchoolCombat.BLOOM_HP_PER_STACK * count * int(actor["statuses"][key]["turns"]))
			"stone_skin": value += 0.032 * count
			"ferocity", "momentum", "intent", "inner_force", "meridian", "kindle", "tide", "static", "tailwind": value += 0.022 * count
	return value
