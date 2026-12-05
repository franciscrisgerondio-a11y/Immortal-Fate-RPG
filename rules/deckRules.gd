class_name DeckRules
extends RefCounted


static func is_player_school(school_id: String) -> bool:
	return school_id == "universal" or SchoolCards.NAMES.has(school_id)


static func validate(deck: Array[String], realm_index: int, cards: Dictionary) -> Dictionary:
	var errors: Array[String] = []
	var required_size: int = Config.deck_size(realm_index)
	if required_size != deck.size():
		errors.append("Deck needs %d cards." % required_size)
	var copies: Dictionary = {}
	var low_cost: int = 0
	var has_shield: bool = false
	var divine_count: int = 0
	var appliers: Dictionary = {}
	var sources: Dictionary = {}
	var detonators: Dictionary = {}
	var consumers: Dictionary = {}
	var has_heavy_attack: bool = false
	for id: String in deck:
		var count: int = int(copies.get(id, 0)) + 1
		copies[id] = count
		if count == Config.MAX_COPIES_PER_CARD + 1:
			errors.append("Too many copies of %s." % id)
		var card: CardDef = cards.get(id)
		if card == null or card.is_stub or not is_player_school(card.school_id) or card.required_realm > realm_index + 1:
			errors.append("Card %s is unavailable at this realm." % id)
			continue
		if card.qi_cost <= Config.LOW_COST_QI_MAX:
			low_cost += 1
		var school: String = card.school_id
		has_shield = has_shield or card.shield_power > 0.0 or card.evade or card.heal_fraction > 0.0
		if card.exhaust:
			divine_count += 1
		if card.enemy_stacks > 0 or card.bleed_apply > 0:
			appliers[school] = int(appliers.get(school, 0)) + 1
		if card.self_stacks > 0 or card.intent_gain > 0:
			sources[school] = int(sources.get(school, 0)) + 1
		if card.shield_power > 0.0:
			sources["fist"] = int(sources.get("fist", 0)) + 1
		if card.consume_enemy > 0:
			detonators[school] = true
		if card.consume_self:
			consumers[school] = true
		has_heavy_attack = has_heavy_attack or (
			card.card_type == CardDef.CardType.ATTACK and card.qi_cost >= Config.HEAVY_ATTACK_QI_MIN
		)
	if divine_count > (2 if realm_index >= 7 else 1):
		errors.append("Deck exceeds the Divine card limit.")
	for school: String in detonators:
		if int(appliers.get(school, 0)) < 2:
			errors.append("%s detonators need two appliers." % school.capitalize())
	for school: String in consumers:
		if int(sources.get(school, 0)) < 2:
			errors.append("%s consumers need two generators." % school.capitalize())
	if low_cost < Config.MIN_LOW_COST_CARDS:
		errors.append("Deck needs more low-cost cards.")
	if not has_shield:
		errors.append("Deck needs a defensive card.")
	if not has_heavy_attack:
		errors.append("Deck needs a high-cost attack card.")
	return {"ok": errors.is_empty(), "errors": errors}
