extends Node

func _ready() -> void:
	for key: String in ["hero_male", "hero_female"]:
		var player := PlayerActor.new()
		player.asset_id = key
		add_child(player)
		var sprite := player.sprite
		for anim in sprite.sprite_frames.get_animation_names():
			var sizes := []
			for i in sprite.sprite_frames.get_frame_count(anim):
				var texture := sprite.sprite_frames.get_frame_texture(anim, i)
				var bounds := texture.get_image().get_used_rect()
				sizes.append([bounds, Vector2(bounds.size) * sprite.scale])
			print(key, " ", anim, " ", sizes)
		player.queue_free()
	get_tree().quit()
