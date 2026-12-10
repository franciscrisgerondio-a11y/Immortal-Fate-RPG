shader_type canvas_item;
uniform sampler2D detail : filter_linear, repeat_disable;
varying vec2 source_uv;

void vertex() {
	vec4 packed = floor(INSTANCE_CUSTOM * 255.0 + 0.5);
	vec2 pixel = packed.xy + 256.0 * packed.zw;
	// QuadMesh uses a bottom-up V axis. Reference pixels use a top-left origin.
	source_uv = (pixel + vec2(UV.x, 1.0 - UV.y)) / vec2(1448.0, 1086.0);
}

void fragment() {
	vec2 footprint = fwidth(source_uv) * vec2(1448.0, 1086.0);
	if (max(footprint.x, footprint.y) < 0.98) {
		COLOR.rgb = texture(detail, source_uv).rgb;
	}
}
