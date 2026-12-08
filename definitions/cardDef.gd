class_name CardDef
extends Resource

enum CardType {
	ATTACK,
	SKILL,
	DEFENSE,
	MOVEMENT,
}

@export var id: String = ""
@export var display_name: String = ""
@export var school_id: String = ""
@export var slot_code: String = ""
@export var card_type: CardType = CardType.ATTACK
@export var qi_cost: int = 0
@export var cooldown: int = 0
@export var power: float = 0.0
@export var hit_count: int = 1
@export var shield_power: float = 0.0
@export var bleed_apply: int = 0
@export var intent_gain: int = 0
@export var draw_cards: int = 0
@export var required_realm: int = 1
@export var is_stub: bool = false
@export var effect_text: String = ""
@export var school_effects: bool = false
@export var enemy_stacks: int = 0
@export var self_stacks: int = 0
@export var consume_enemy: int = 0
@export var consume_self: bool = false
@export var enemy_stack_bonus: float = 0.0
@export var self_stack_bonus: float = 0.0
@export var exhaust: bool = false
@export var evade: bool = false
@export var true_damage: bool = false
@export var heal_fraction: float = 0.0
@export var hp_cost: float = 0.0
@export var cleanse: int = 0
@export var qi_gain: int = 0
@export var asset_id: String = ""
