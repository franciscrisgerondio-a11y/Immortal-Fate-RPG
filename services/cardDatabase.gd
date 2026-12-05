extends Node

var _cards: Dictionary = {}
var _schools: Dictionary = {}


func _ready() -> void:
	_cards = build_default_cards()
	_schools = build_default_schools()


func get_card(card_id: String) -> CardDef:
	if _cards.has(card_id):
		return _cards[card_id]
	return null


func get_all_cards() -> Dictionary:
	return _cards


func get_school(school_id: String) -> SchoolDef:
	if _schools.has(school_id):
		return _schools[school_id]
	return null


func get_all_schools() -> Dictionary:
	return _schools


func get_usable_cards_for_realm(realm_one_based: int) -> Array[CardDef]:
	var result: Array[CardDef] = []
	for cid: Variant in _cards.keys():
		var card: CardDef = _cards[cid]
		if not DeckRules.is_player_school(card.school_id):
			continue
		if not card.is_stub and card.required_realm <= realm_one_based:
			result.append(card)
	return result


static func build_default_schools() -> Dictionary:
	var schools: Dictionary = {}
	var names: Array[String] = [
		"Blade", "Spear", "Sword", "Fist", "Palm", "Finger",
		"Fire", "Water", "Thunder", "Wind", "Earth", "Wood"
	]
	var slots: Array[String] = ["A1", "A2", "A3", "M", "S3", "S1", "S2", "S4", "D1", "S5", "S6", "D2"]
	for sname: String in names:
		var def: SchoolDef = SchoolDef.new()
		def.id = sname.to_lower()
		def.display_name = sname
		def.is_implemented = true
		def.slot_order = slots.duplicate()
		schools[def.id] = def
	return schools


static func build_default_cards() -> Dictionary:
	var cards: Dictionary = {}

	cards["universal_qi_shield"] = _make_card(
		"universal_qi_shield", "Qi Shield", "universal", "U1",
		CardDef.CardType.DEFENSE, 1, 1, 0.0, 1, 0.60, 0, 0, 0, 1, false,
		"Gain 60% ATK as Shield. Cooldown 1."
	)
	cards["sword_a1"] = _make_card(
		"sword_a1", "Dawn Edge", "sword", "A1",
		CardDef.CardType.ATTACK, 1, 0, 1.00, 1, 0.0, 0, 1, 0, 1, false,
		"Deal 100% ATK damage. Gain 1 Intent."
	)
	cards["sword_a2"] = _make_card(
		"sword_a2", "Poised Stance", "sword", "A2",
		CardDef.CardType.DEFENSE, 1, 1, 0.0, 1, 0.50, 0, 2, 0, 1, false,
		"Gain 50% ATK Shield and 2 Intent. Cooldown 1."
	)
	cards["sword_a3"] = _make_card(
		"sword_a3", "Twin Gleam", "sword", "A3",
		CardDef.CardType.ATTACK, 2, 1, 0.65, 2, 0.0, 2, 0, 0, 1, false,
		"Deal 65% ATK damage x2. Inflict 2 Bleed. Cooldown 1."
	)
	cards["sword_m"] = _make_card(
		"sword_m", "Gleam Dash", "sword", "M",
		CardDef.CardType.MOVEMENT, 1, 2, 0.70, 1, 0.0, 0, 1, 1, 1, false,
		"Deal 70% ATK damage, +1 Intent, draw 1. Cooldown 2."
	)

	cards["sword_s3"] = _make_card(
		"sword_s3", "Severing Arc", "sword", "S3",
		CardDef.CardType.ATTACK, 2, 1, 1.20, 1, 0.0, 2, 0, 0, 2, true,
		"[Stub] Foundation Sword Technique."
	)
	cards["sword_s1"] = _make_card(
		"sword_s1", "Cloud Piercer", "sword", "S1",
		CardDef.CardType.ATTACK, 1, 1, 1.10, 1, 0.0, 0, 1, 0, 2, true,
		"[Stub] Foundation Sword Technique."
	)
	cards["sword_s2"] = _make_card(
		"sword_s2", "Frost Sword Qi", "sword", "S2",
		CardDef.CardType.SKILL, 2, 2, 0.90, 1, 0.40, 0, 0, 0, 3, true,
		"[Stub] Crystal Condensation Sword Technique."
	)
	cards["sword_s4"] = _make_card(
		"sword_s4", "Crimson Tempest", "sword", "S4",
		CardDef.CardType.ATTACK, 3, 2, 0.80, 3, 0.0, 3, 0, 0, 4, true,
		"[Stub] Golden Core Sword Technique."
	)
	cards["sword_d1"] = _make_card(
		"sword_d1", "Ninefold Sword Array", "sword", "D1",
		CardDef.CardType.DEFENSE, 2, 2, 0.0, 1, 1.20, 0, 2, 0, 5, true,
		"[Stub] Nascent Soul Sword Technique."
	)
	cards["sword_s5"] = _make_card(
		"sword_s5", "Void Cleave", "sword", "S5",
		CardDef.CardType.ATTACK, 3, 3, 2.10, 1, 0.0, 0, 0, 0, 6, true,
		"[Stub] Spirit Severing Sword Technique."
	)
	cards["sword_s6"] = _make_card(
		"sword_s6", "Dao Sword Resonance", "sword", "S6",
		CardDef.CardType.SKILL, 2, 2, 1.40, 1, 0.0, 2, 2, 1, 7, true,
		"[Stub] Dao Comprehension Sword Technique."
	)
	cards["sword_d2"] = _make_card(
		"sword_d2", "Ascendant Heaven Blade", "sword", "D2",
		CardDef.CardType.ATTACK, 4, 3, 3.00, 1, 0.0, 4, 3, 0, 8, true,
		"[Stub] Void Refinement Sword Technique."
	)

	_add_plain_card(cards, "beast_claw", "Beast Claw", "beast", "sword_a1", "Deal 100% ATK damage.")
	_add_plain_card(cards, "beast_pounce", "Beast Pounce", "beast", "sword_a3", "Deal 65% ATK damage twice. Cooldown 1.")
	_add_plain_card(cards, "beast_hide", "Beast Hide", "beast", "sword_a2", "Gain 50% ATK Shield. Cooldown 1.")
	_add_plain_card(cards, "bandit_slash", "Bandit Slash", "bandit", "sword_a1", "Deal 100% ATK damage.")
	_add_plain_card(cards, "bandit_flurry", "Bandit Flurry", "bandit", "sword_a3", "Deal 65% ATK damage twice. Cooldown 1.")
	_add_plain_card(cards, "bandit_guard", "Bandit Guard", "bandit", "sword_a2", "Gain 50% ATK Shield. Cooldown 1.")
	SchoolCards.add_to(cards)
	return cards


static func _add_plain_card(
	cards: Dictionary, id: String, display_name: String, school: String, template_id: String, effect: String
) -> void:
	var template: CardDef = cards[template_id]
	var card: CardDef = template.duplicate() as CardDef
	card.id = id
	card.display_name = display_name
	card.school_id = school
	card.intent_gain = 0
	card.bleed_apply = 0
	card.effect_text = effect
	cards[id] = card


static func _make_card(
	p_id: String,
	p_name: String,
	p_school: String,
	p_slot: String,
	p_type: CardDef.CardType,
	p_cost: int,
	p_cd: int,
	p_power: float,
	p_hits: int,
	p_shield: float,
	p_bleed: int,
	p_intent: int,
	p_draw: int,
	p_req_realm: int,
	p_stub: bool,
	p_text: String
) -> CardDef:
	var c: CardDef = CardDef.new()
	c.id = p_id
	c.display_name = p_name
	c.school_id = p_school
	c.slot_code = p_slot
	c.card_type = p_type
	c.qi_cost = p_cost
	c.cooldown = p_cd
	c.power = p_power
	c.hit_count = p_hits
	c.shield_power = p_shield
	c.bleed_apply = p_bleed
	c.intent_gain = p_intent
	c.draw_cards = p_draw
	c.required_realm = p_req_realm
	c.is_stub = p_stub
	c.effect_text = p_text
	c.asset_id = ""
	return c
