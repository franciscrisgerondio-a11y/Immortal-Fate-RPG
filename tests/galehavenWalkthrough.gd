extends Node
var output := ""
var recording := false
var frame := 0
var segment := 0
var tracked_player: PlayerActor
var previous_feet := Vector2.INF
var largest_step := 0.0

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		output = args[0]
		if DirAccess.make_dir_recursive_absolute(output) != OK:
			push_error("Cannot create frame directory " + output)
			get_tree().quit(1)
			return
	var game := GameController.new()
	add_child(game)
	game._title_screen._new_story_button.pressed.emit()
	game._title_screen._begin_button.pressed.emit()
	while not game._story_scene_id.is_empty():
		game._dialogue_box.advance()
	await get_tree().process_frame
	tracked_player = game._player_actor
	RenderingServer.frame_post_draw.connect(capture)
	if args.has("--continuous"):
		await _market_to_bridge(game)
		return
	for scene in [[Vector2i(99,164),Vector2i.RIGHT,18], [Vector2i(128,205),Vector2i.UP,19],
			[Vector2i(128,33),Vector2i.DOWN,15], [Vector2i(9,117),Vector2i.DOWN,16],
			[Vector2i(246,117),Vector2i.DOWN,16]]:
		game._load_campaign_map("wind_city", scene[0])
		await RenderingServer.frame_post_draw
		game._player_actor.face_direction(scene[1], false)
		segment += 1
		frame = 0
		recording = true
		for i in scene[2]:
			var old := game._player_actor.tile_pos
			await game._handle_move_input(scene[1])
			if old == game._player_actor.tile_pos:
				push_error("Walkthrough blocked at tile %s in segment %d" % [old, segment])
				get_tree().quit(1)
				return
		await RenderingServer.frame_post_draw
		recording = false
		print("SEGMENT ",segment," frames ",frame," end ",game._player_actor.tile_pos)
	get_tree().quit()

func _market_to_bridge(game: GameController) -> void:
	game._load_campaign_map("wind_city", Vector2i(99, 164))
	await RenderingServer.frame_post_draw
	segment = 1
	recording = true
	game._player_actor.face_direction(Vector2i.RIGHT, false)
	for i in 18:
		await game._handle_move_input(Vector2i.RIGHT)
	if game._player_actor.tile_pos != Vector2i(117, 164):
		push_error("Rear market lane blocked")
		get_tree().quit(1)
		return
	var destination := Vector2i(128, 206)
	game._begin_approach(destination)
	for tick in 2400:
		if game._player_actor.tile_pos == destination and not game._player_actor.is_moving:
			break
		await get_tree().physics_frame
	await RenderingServer.frame_post_draw
	recording = false
	print("Continuous market-to-bridge walk: ", frame, " frames; maximum rendered displacement ", largest_step)
	get_tree().quit(0 if tracked_player.tile_pos == destination and largest_step <= 1.6 else 1)


func capture() -> void:
	if recording and segment == 1:
		var feet := tracked_player.global_position
		if previous_feet.is_finite():
			largest_step = maxf(largest_step, feet.distance_to(previous_feet))
		previous_feet = feet
	if recording and not output.is_empty():
		get_viewport().get_texture().get_image().save_jpg(output.path_join("%d-%04d.jpg" % [segment, frame]), 0.96)
		frame += 1
