class_name ActorBase
extends Node2D

signal turned(dir: Vector2i)
signal step_started(from_tile: Vector2i, to_tile: Vector2i)
signal step_finished(tile: Vector2i)
signal run_changed(is_running: bool)

@export var asset_id: String = ""

var portrait: Texture2D
var fallback_asset_id: String = ""
var tile_pos: Vector2i = Vector2i.ZERO
var facing_dir: Vector2i = Vector2i(0, 1)
var is_moving: bool = false
var is_running: bool = false:
	set(value):
		if is_running != value:
			is_running = value
			run_changed.emit(is_running)
			_update_animation(false)

var sprite: AnimatedSprite2D = null
var _move_tween: Tween = null
var _faces_left: bool = false


func _ready() -> void:
	sprite = AnimatedSprite2D.new()
	sprite.centered = true
	add_child(sprite)
	refresh_sprite_frames()


func refresh_sprite_frames() -> void:
	if sprite == null:
		return
	var key: String = asset_id if not asset_id.is_empty() else fallback_asset_id
	var frames: SpriteFrames = AssetRegistry.get_field_frames(key)
	if frames == null and key != fallback_asset_id:
		key = fallback_asset_id
		frames = AssetRegistry.get_field_frames(key)
	_faces_left = AssetRegistry.faces_left(key, true)
	if frames != null:
		var animation: StringName = &"idle_down" if frames.has_animation(&"idle_down") else &"default"
		var extent: Vector2 = frames.get_frame_texture(animation, 0).get_size()
		var render_scale: float = minf(Config.TILE_SIZE * 2.0 / extent.y, Config.TILE_SIZE * 2.5 / extent.x)
		sprite.scale = Vector2.ONE * render_scale
		var source_feet: float = frames.get_meta("source_feet", extent.y)
		sprite.position.y = Config.TILE_SIZE * (1.0 - OverworldArt.CELL_CONTACT.y) - (source_feet - extent.y * 0.5) * render_scale
	sprite.sprite_frames = frames
	if frames != null:
		_update_animation(false)
	queue_redraw()


func _draw() -> void:
	if sprite == null or sprite.sprite_frames != null:
		return
	var size: float = float(Config.TILE_SIZE)
	var tint: Color = Color("#f4e3bb") if self is PlayerActor else Color("#ce765d")
	draw_rect(Rect2((Vector2.ONE * 0.23 - OverworldArt.CELL_CONTACT) * size, Vector2.ONE * size * 0.54), tint)


func place_at_tile(tile: Vector2i) -> void:
	if _move_tween != null and _move_tween.is_running():
		_move_tween.kill()
	is_moving = false
	tile_pos = tile
	position = (Vector2(tile) + OverworldArt.CELL_CONTACT) * Config.TILE_SIZE
	_update_animation(false)


func face_direction(dir: Vector2i, animate_turn: bool = true) -> void:
	if dir == Vector2i.ZERO:
		return
	if facing_dir == dir:
		return
	facing_dir = dir
	turned.emit(dir)
	_update_animation(false)
	if animate_turn:
		is_moving = true
		var timer: SceneTreeTimer = get_tree().create_timer(Config.TURN_DURATION_SEC)
		await timer.timeout
		is_moving = false


func set_dialogue_pose(frozen: bool) -> void:
	if sprite == null or sprite.sprite_frames == null:
		return
	_update_animation(false)
	if frozen:
		sprite.set_frame_and_progress(0, 0.0)
		sprite.pause()


func step_to_tile(target_tile: Vector2i, duration_sec: float) -> void:
	var from_tile: Vector2i = tile_pos
	is_moving = true
	step_started.emit(from_tile, target_tile)
	_update_animation(true)
	tile_pos = target_tile
	var target_px: Vector2 = (Vector2(target_tile) + OverworldArt.CELL_CONTACT) * Config.TILE_SIZE
	if _move_tween != null and _move_tween.is_running():
		_move_tween.kill()
	_move_tween = create_tween()
	_move_tween.tween_property(self, "position", target_px, duration_sec)
	await _move_tween.finished
	is_moving = false
	_finish_step_animation()
	step_finished.emit(tile_pos)


func _finish_step_animation() -> void:
	_update_animation(false)


func _update_animation(moving: bool) -> void:
	if sprite == null or sprite.sprite_frames == null:
		queue_redraw()
		return
	var direction: String = "side" if facing_dir.x != 0 else ("up" if facing_dir.y < 0 else "down")
	var anim_name: String = ("walk_" if moving else "idle_") + direction
	sprite.flip_h = facing_dir.x != 0 and (facing_dir.x > 0) == _faces_left
	if sprite.sprite_frames.has_animation(&"default"):
		sprite.flip_h = false
	if sprite.sprite_frames.has_animation(anim_name):
		sprite.play(anim_name, 1.5 if moving and is_running else 1.0)
	elif sprite.sprite_frames.has_animation("idle_" + direction):
		sprite.play("idle_" + direction)
	elif sprite.sprite_frames.has_animation(&"default"):
		sprite.play(&"default")
