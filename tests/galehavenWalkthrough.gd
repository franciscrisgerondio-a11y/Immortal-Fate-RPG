extends Node
var output := ""
var recording := false
var frame := 0
var segment := 0

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() == 1:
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
	RenderingServer.frame_post_draw.connect(capture)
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

func capture() -> void:
	if recording and not output.is_empty():
		get_viewport().get_texture().get_image().save_jpg(output.path_join("%d-%04d.jpg" % [segment, frame]), 0.96)
		frame += 1
