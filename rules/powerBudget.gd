class_name PowerBudget
extends RefCounted

const STACK_REFERENCE: int = 3


static func allowance(card: CardDef) -> float:
	var points: float = 60.0 + 45.0 * card.qi_cost + 8.0 * card.cooldown
	return points * (1.20 * 1.30 if card.exhaust else 1.0)


static func loadout(card: CardDef) -> float:
	return _effect_points(card) + 100.0 * card.hit_count * card.power


static func fit(card: CardDef) -> void:
	var scale: float = 100.0 * card.hit_count
	if card.power > 0.0 and scale > 0.0 and loadout(card) > allowance(card):
		card.power = maxf(0.0, floorf((allowance(card) - _effect_points(card)) * 100.0 / scale) / 100.0)
		if not card.school_effects:
			card.effect_text = "%d%% ATK × %d. %d Intent, %d Bleed, draw %d." % [
				roundi(card.power * 100), card.hit_count, card.intent_gain, card.bleed_apply, card.draw_cards,
			]


static func _effect_points(card: CardDef) -> float:
	var enemy_reference: int = mini(STACK_REFERENCE, card.consume_enemy) if card.consume_enemy > 0 else STACK_REFERENCE
	var enemy_stack_cost: float = 18.0 if card.school_id == "fire" else 20.0
	return (
		card.shield_power * 100.0 + card.heal_fraction * 700.0
		+ (card.enemy_stacks + card.bleed_apply) * enemy_stack_cost + (card.self_stacks + card.intent_gain) * 20.0
		+ card.draw_cards * 40.0 + card.qi_gain * 50.0 + card.cleanse * 15.0
		+ (75.0 if card.evade else 0.0) - card.hp_cost * 600.0
		+ 100.0 * (enemy_reference * card.enemy_stack_bonus + STACK_REFERENCE * card.self_stack_bonus)
	)
