extends Node

signal scene_change_requested(scene_id: StringName)
signal battle_requested(enemy_id: StringName, is_boss: bool)
signal battle_finished(won: bool)
signal dialogue_requested(lines: Array[String])
signal map_change_requested(map_id: StringName, entry_id: StringName)
signal slot_used(slots_left: int)
signal day_advanced(day: int)
signal month_ended(month: int)
signal xp_changed(xp: int, needed: int)
signal stage_changed(realm: int, stage: int)
signal save_requested()
signal load_requested()
signal card_play_requested(card_id: StringName)


func _ready() -> void:
	InputSetup.register()
