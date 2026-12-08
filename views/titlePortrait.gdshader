shader_type canvas_item;
render_mode unshaded;

void fragment() {
	// Blend the lower edge of the cropped busts into the scenery.
	COLOR.a *= 1.0 - smoothstep(0.63, 0.95, UV.y);
}
