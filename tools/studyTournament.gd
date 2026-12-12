extends "res://ai/tournament.gd"

# A restarted study replays the seeded GA in order. Battles use their own RNG,
# so restoring a completed evaluation leaves the GA's random stream unchanged.
const Study = preload("res://tools/studyProfiles.gd")
var directory: String
var evaluated := 0
var restored := 0


func _init(database: Dictionary, folder: String) -> void:
	super(database, true)
	directory = folder


func _digest(inputs: Array, payload: PackedByteArray) -> PackedByteArray:
	var context := HashingContext.new()
	context.start(HashingContext.HASH_SHA256)
	context.update(var_to_bytes(inputs))
	context.update(payload)
	return context.finish()


func _failure(path: String) -> Dictionary:
	push_error("Invalid or unwritable training recovery checkpoint: " + path)
	return {"aborted": 1}


func evaluate(candidate: EnemyGenome, panel: Array[EnemyGenome], deals: Array[int], nodes: int) -> Dictionary:
	evaluated += 1
	var path := directory.path_join("%03d.bin" % evaluated)
	var inputs := [evaluated, Study.inputs(candidate), opponent_ids(panel), deals, nodes]
	for opponent: EnemyGenome in panel:
		inputs.append(Study.inputs(opponent))
	if FileAccess.file_exists(path):
		var saved := FileAccess.get_file_as_bytes(path)
		if saved.size() <= 32 or saved.slice(0, 32) != _digest(inputs, saved.slice(32)):
			return _failure(path)
		var stats: Variant = bytes_to_var(saved.slice(32))
		if not stats is Dictionary or stats.get("aborted", 1) != 0 or stats.get("games") != 2 * deals.size():
			return _failure(path)
		restored += 1
		return stats

	var result := super.evaluate(candidate, panel, deals, nodes)
	if result.aborted != 0:
		return result
	var payload := var_to_bytes(result)
	var record := _digest(inputs, payload) + payload
	var temp := path + ".tmp"
	var output := FileAccess.open(temp, FileAccess.WRITE)
	if output == null:
		return _failure(path)
	output.store_buffer(record)
	output.close()
	if FileAccess.get_file_as_bytes(temp) != record:
		return _failure(temp)
	if DirAccess.rename_absolute(temp, path) != OK:
		return _failure(temp)
	return result
