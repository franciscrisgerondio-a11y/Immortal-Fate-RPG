class_name TitleSplash
extends Control

const PORTRAIT_FADE: Shader = preload("res://views/titlePortrait.gdshader")

var _cast: Control
var _setup: Control
var _hero: TextureRect
var _mentor: TextureRect


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	StoryUi.backdrop(self, "BB03-05", true)

	_cast = _layer()
	_portrait(_cast, "ravak", Vector4(0.671, 0.032, 0.983, 0.57), Color("#e59cae9c"), true)
	_portrait(_cast, "qiu_lan", Vector4(0.780, 0.321, 0.993, 0.82), Color("#c5d2de"), true)
	_portrait(_cast, "lin_yue", Vector4(0.63, 0.24, 0.89, 0.88), Color("#e1e8f2"), true)
	_portrait(_cast, AssetRegistry.hero_sprite(0), Vector4(0.426, 0.30, 0.745, 1.055), Color.WHITE)

	_setup = _layer()
	_mentor = _portrait(_setup, "lin_yue", Vector4(0.693, 0.236, 0.974, 0.93), Color("#e1e8f2"), true)
	_hero = _portrait(_setup, AssetRegistry.hero_sprite(0), Vector4(0.434, 0.194, 0.815, 1.062), Color.WHITE)
	_setup.hide()

	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.59, 1.0])
	gradient.colors = PackedColorArray([Color.TRANSPARENT, Color("#101b2010"), Color("#0b1416f7")])
	var vignette := GradientTexture2D.new()
	vignette.gradient = gradient
	vignette.fill_to = Vector2.DOWN
	var floor_shade := StoryUi.artwork(self, vignette)
	floor_shade.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	floor_shade.stretch_mode = TextureRect.STRETCH_SCALE
	floor_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func show_cast() -> void:
	_cast.show()
	_setup.hide()


func show_setup(appearance: int, school: String, show_mentor: bool) -> void:
	_cast.hide()
	_setup.show()
	_hero.texture = AssetRegistry.sprite_preview(AssetRegistry.hero_sprite(appearance))
	_hero.flip_h = AssetRegistry.portrait_faces_left(_hero.texture)
	var mentor_name: String = TianxuWorld.DOMINIONS[school][5]
	_mentor.texture = AssetRegistry.sprite_preview(mentor_name.to_lower().replace(" ", "_")) if show_mentor else null
	_mentor.visible = _mentor.texture != null
	_mentor.flip_h = not AssetRegistry.portrait_faces_left(_mentor.texture)


func _layer() -> Control:
	var layer := Control.new()
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(layer)
	layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return layer


func _portrait(layer: Control, actor: String, anchors: Vector4, tint: Color, face_left: bool = false) -> TextureRect:
	var portrait: TextureRect = StoryUi.artwork(layer, AssetRegistry.sprite_preview(actor))
	StoryUi.bounds(portrait, anchors)
	portrait.modulate = tint
	portrait.flip_h = AssetRegistry.portrait_faces_left(portrait.texture) != face_left
	var fade := ShaderMaterial.new()
	fade.shader = PORTRAIT_FADE
	portrait.material = fade
	return portrait
