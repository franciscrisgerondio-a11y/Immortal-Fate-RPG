class_name PowerBudget
extends RefCounted

const STACK_REFERENCE: int = 3


static func allowance(card: CardDef) -> float:
	var points: float = 60.0 + 45.0 * card.qi_cost + 8.0 * card.cooldown
	return points * (1.20 * 1.30 if card.exhaust else 1.0)


static func loadout(card: CardDef) -> float:
	return _effect_points(card) + _power_scale(card) * card.power


static func fit(card: CardDef) -> void:
	var scale: float = _power_scale(card)
	if scale > 0.0 and loadout(card) > allowance(card):
		card.power = maxf(0.0, floorf((allowance(card) - _effect_points(card)) * 100.0 / scale) / 100.0)
		if not card.school_effects:
			card.effect_text = "%d%% ATK × %d. %d Intent, %d Bleed, draw %d." % [
				roundi(card.power * 100), card.hit_count, card.intent_gain, card.bleed_apply, card.draw_cards,
			]


static func _power_scale(card: CardDef) -> float:
	var hits: int = card.hit_count
	match card.slot_code:
		"S1", "S3":
			hits = mini(card.consume_enemy, STACK_REFERENCE)
		"S4":
			hits += floori(mini(card.consume_enemy, STACK_REFERENCE) / 2.0)
		"S6":
			hits = STACK_REFERENCE
	return 100.0 * hits


static func _effect_points(card: CardDef) -> float:
	return (
		card.shield_power * 100.0 + card.heal_fraction * 700.0
		+ (card.enemy_stacks + card.self_stacks + card.intent_gain + card.bleed_apply) * 25.0
		+ card.draw_cards * 40.0 + card.qi_gain * 50.0 + card.cleanse * 15.0
		+ (75.0 if card.evade else 0.0) - card.hp_cost * 600.0
		+ (STACK_REFERENCE * 25.0 if card.consume_self and card.school_id != "fist" else 0.0)
	)
