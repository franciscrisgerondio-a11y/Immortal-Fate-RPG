class_name BattleEvent
extends RefCounted

var type: String = ""
var actor_side: int = 0
var target_side: int = 0
var card_id: String = ""
var amount: int = 0
var message: String = ""
var animation_ms: int = 0
var details: Dictionary = {}


func _init(
	p_type: String = "",
	p_actor_side: int = 0,
	p_target_side: int = 0,
	p_card_id: String = "",
	p_amount: int = 0,
	p_message: String = "",
	p_animation_ms: int = 0
) -> void:
	type = p_type
	actor_side = p_actor_side
	target_side = p_target_side
	card_id = p_card_id
	amount = p_amount
	message = p_message
	animation_ms = p_animation_ms


func to_dict() -> Dictionary:
	return {
		"type": type,
		"actor_side": actor_side,
		"target_side": target_side,
		"card_id": card_id,
		"amount": amount,
		"message": message,
		"animation_ms": animation_ms,
	}


func hp_damage() -> int:
	return int(details.get("hp_damage", maxi(0, amount - int(details.get("blocked", 0)))))
