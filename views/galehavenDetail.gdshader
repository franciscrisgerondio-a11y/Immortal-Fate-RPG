shader_type canvas_item;
uniform sampler2D detail : filter_linear, repeat_disable;
varying vec2 source_uv;
varying flat float roof_pass;

void vertex() {
	vec4 packed = floor(INSTANCE_CUSTOM * 255.0 + 0.5);
	roof_pass = step(128.0, packed.z);
	vec2 pixel = packed.xy + 256.0 * mod(packed.zw, vec2(8.0));
	float length_px = 1.0 + mod(floor(packed.z / 8.0), 16.0) + 16.0 * floor(packed.w / 8.0);
	// QuadMesh uses a bottom-up V axis. Reference pixels use a top-left origin.
	source_uv = (pixel + vec2(UV.x * length_px, 1.0 - UV.y)) / vec2(1448.0, 1086.0);
}

// Signed grooves repeat in reference space and remain fixed to the building.
float groove(float coordinate, float thickness) {
	float distance_to_line = abs(fract(coordinate + 0.5) - 0.5);
	return 1.0 - smoothstep(thickness, thickness + 0.065, distance_to_line);
}

float seed(vec2 cell) {
	vec3 p = fract(cell.xyx * vec3(0.1031, 0.11369, 0.13787));
	p += dot(p, p.yxz + 19.19);
	return fract((p.x + p.y) * p.z);
}

vec3 finish_surface(vec2 uv, vec3 base) {
	vec2 native_size = vec2(1448.0, 1086.0);
	vec2 texel = 0.85 / native_size;
	vec3 surrounding = (texture(detail, uv + vec2(texel.x, 0.0)).rgb
		+ texture(detail, uv - vec2(texel.x, 0.0)).rgb
		+ texture(detail, uv + vec2(0.0, texel.y)).rgb
		+ texture(detail, uv - vec2(0.0, texel.y)).rgb) * 0.25;
	vec3 color = base + clamp((base - surrounding) * 1.45, vec3(-0.11), vec3(0.11));
	vec2 p = (floor(uv * native_size * 12.0) + 0.5) / 12.0;
	float grain = seed(floor(p * 3.0)) - 0.5;

	// Staggered stone courses with recessed mortar and a light upper lip.
	float row = floor(p.y / 3.75);
	vec2 slab = vec2(p.x / 7.5 + mod(row, 2.0) * 0.5, p.y / 3.75);
	float joint = max(groove(slab.x, 0.014), groove(slab.y, 0.025));
	float lip = groove(slab.y - 0.078, 0.015);
	float paving = smoothstep(0.54, 0.83, base.g) * (1.0 - smoothstep(0.15, 0.31, base.r - base.b));
	float stone = -0.105 * joint + 0.046 * lip + 0.026 * (seed(floor(slab)) - 0.5) + 0.022 * grain;

	// Glazed tile ribs, course seams, timber fibres and clustered leaves.
	float roof = smoothstep(-0.018, 0.07, base.g - base.r)
		* (1.0 - smoothstep(0.10, 0.22, base.g - base.b));
	// Each shingle has a convex glazed face and a curved lower edge.
	float course = p.y / 3.2;
	float rib = p.x / 2.35 + mod(floor(course), 2.0) * 0.13;
	float across = fract(rib);
	float arch = sin(3.14159 * across);
	float join = course - 0.16 * arch;
	float neutral_glaze = 1.0 - smoothstep(0.055, 0.24, base.r - base.b);
	roof = max(roof, roof_pass * neutral_glaze);
	float glaze = 0.082 * (arch - 0.55) + 0.12 * groove(rib - 0.19, 0.055)
		- 0.15 * groove(rib, 0.048) - 0.16 * groove(join, 0.035)
		+ 0.085 * groove(join - 0.082, 0.025);
	float timber = smoothstep(0.07, 0.25, base.r - base.g);
	float fibre = 0.041 * sin(p.y * 5.2 + 0.75 * sin(p.x * 0.68)) + 0.024 * grain;
	float foliage = smoothstep(0.12, 0.31, base.g - base.b) * (1.0 - timber);
	vec2 leaf = p * vec2(1.0, 1.6);
	leaf.x += 0.5 * mod(floor(leaf.y), 2.0);
	float leaves = 0.115 * (0.53 - length(fract(leaf) - vec2(0.36, 0.30))) + 0.025 * grain;
	float relief = mix(mix(mix(grain * 0.019, glaze, roof), fibre, timber), leaves, foliage);
	float water = smoothstep(0.09, 0.26, base.b - base.r) * smoothstep(0.02, 0.14, base.g - base.r);
	float ripple = groove(p.y / 2.4 + 0.18 * sin(p.x * 1.1), 0.035);
	relief = mix(relief, 0.040 * ripple - 0.009, water);
	return clamp(color + vec3(mix(relief, stone, paving)), vec3(0.0), vec3(1.0));
}

void fragment() {
	vec2 footprint = fwidth(source_uv) * vec2(1448.0, 1086.0);
	if (max(footprint.x, footprint.y) < 0.98) {
		vec3 base = texture(detail, source_uv).rgb;
		float finish = 1.0 - smoothstep(0.17, 0.32, max(footprint.x, footprint.y));
		COLOR.rgb = mix(base, finish_surface(source_uv, base), finish);
	} else {
		ivec2 native_pixel = ivec2(clamp(floor(source_uv * vec2(1448.0, 1086.0)), vec2(0.0), vec2(1447.0, 1085.0)));
		COLOR.rgb = texelFetch(detail, native_pixel * 3 + ivec2(1), 0).rgb;
	}
}
