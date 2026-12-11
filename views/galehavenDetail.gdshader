shader_type canvas_item;
uniform sampler2D garden_art : filter_linear, repeat_disable;
uniform bool garden_enabled = true;
uniform sampler2D page : filter_linear, repeat_disable;
uniform vec4 page_bounds = vec4(0.0);
uniform sampler2D overview : filter_nearest, repeat_disable;
uniform sampler2D detail : filter_linear, repeat_disable;
uniform sampler2D cottage_art : filter_linear_mipmap, repeat_disable;
varying vec2 source_uv;
varying flat float architecture;
varying flat float roof_pass;

void vertex() {
	vec4 packed = floor(INSTANCE_CUSTOM * 255.0 + 0.5);
	roof_pass = step(128.0, packed.z);
	architecture = step(32.0, packed.w);
	vec2 pixel = packed.xy + 256.0 * mod(packed.zw, vec2(8.0));
	float length_px = 1.0 + mod(floor(packed.z / 8.0), 16.0) + 16.0 * mod(floor(packed.w / 8.0), 4.0);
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
	vec3 left = texture(detail, uv - vec2(texel.x, 0.0)).rgb;
	vec3 right = texture(detail, uv + vec2(texel.x, 0.0)).rgb;
	vec3 above = texture(detail, uv - vec2(0.0, texel.y)).rgb;
	vec3 below = texture(detail, uv + vec2(0.0, texel.y)).rgb;
	vec3 surrounding = (left + right + above + below) * 0.25;
	vec3 color = base + clamp((base - surrounding) * 1.45, vec3(-0.11), vec3(0.11));
	// Tighten transitions normal to the painted edge. The endpoints come
	// from this street, tree or facade, so each district retains its inks.
	bool horizontal = dot(right - left, right - left) > dot(below - above, below - above);
	vec3 first = horizontal ? left : above;
	vec3 axis = (horizontal ? right : below) - first;
	float contrast = dot(axis, axis);
	float position = clamp(dot(base - first, axis) / max(contrast, 0.0001), 0.0, 1.0);
	float ink = smoothstep(0.31, 0.69, position) - position;
	color += axis * ink * smoothstep(0.018, 0.19, contrast);
	// Five times the former 12-sample coordinate density across the entire city.
	vec2 p = (floor(uv * native_size * 60.0) + 0.5) / 60.0;
	float grain = seed(floor(p * 3.0)) - 0.5;

	// Staggered stone courses with recessed mortar and a light upper lip.
	float row = floor(p.y / 3.75);
	vec2 slab = vec2(p.x / 7.5 + mod(row, 2.0) * 0.5, p.y / 3.75);
	float joint = max(groove(slab.x, 0.014), groove(slab.y, 0.025));
	float lip = groove(slab.y - 0.078, 0.015);
	float paving = smoothstep(0.54, 0.83, base.g) * (1.0 - smoothstep(0.15, 0.31, base.r - base.b));
	float stone = -0.105 * joint + 0.046 * lip + 0.026 * (seed(floor(slab)) - 0.5) + 0.022 * grain;

	// Glazed tile ribs, course seams, timber fibres and clustered leaves.
	// Only dark, cool painted ceramic receives shingle relief.
	float roof = roof_pass * smoothstep(0.015, 0.11, base.b - base.r)
		* (1.0 - smoothstep(0.38, 0.62, base.g));
	// Each shingle has a convex glazed face and a curved lower edge.
	float course = p.y / 3.2;
	float rib = p.x / 2.35 + mod(floor(course), 2.0) * 0.13;
	float across = fract(rib);
	float arch = sin(3.14159 * across);
	float join = course - 0.16 * arch;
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

// Swatch coordinates are in the approved illustration (974 x 707).
// Mirroring the grain avoids a seam where adjoining pieces meet.
float swatch_light(vec2 point, vec4 rect, vec2 period) {
	vec2 mirrored = 1.0 - abs(mod(point / period, 2.0) - 1.0);
	vec2 sample_uv = (rect.xy + mirrored * rect.zw) / vec2(974.0, 707.0);
	return dot(texture(cottage_art, sample_uv).rgb, vec3(0.299, 0.587, 0.114));
}

vec3 city_finish(vec2 pixel, vec3 base, vec3 finished) {
	vec3 color = finished;
	// Keep the dominion palette and broad lighting in the underlying painting.
	if (architecture > 0.5) {
		float wood = smoothstep(0.06, 0.23, base.r - base.g);
		float grain = swatch_light(pixel, vec4(178.0, 497.0, 18.0, 85.0), vec2(1.6, 6.5));
		float plaster = swatch_light(pixel, vec4(273.0, 550.0, 57.0, 63.0), vec2(3.7, 4.1));
		float pale = smoothstep(0.43, 0.83, base.g) * (1.0 - wood);
		color += vec3(wood * (grain - 0.38) * 0.42 + pale * (plaster - 0.84) * 0.55);
	}
	if (architecture < 0.5) {
		// Stone, vegetation and water keep their own forms. Transfer fine
		// surface variation without imposing roof tiles on the landscape.
		float green = smoothstep(0.035, 0.16, base.g - base.r * 0.88) * smoothstep(0.09, 0.24, base.g - base.b);
		float water = smoothstep(0.09, 0.28, base.b - base.r) * smoothstep(0.04, 0.19, base.g - base.r);
		float rock = swatch_light(pixel, vec4(126.0, 670.0, 52.0, 17.0), vec2(3.7, 1.9));
		float mineral = (rock - 0.58) * 0.27;
		vec2 leaf_cell = pixel * vec2(0.85, 1.15);
		leaf_cell.x += 0.53 * mod(floor(leaf_cell.y), 2.0);
		vec2 blade = fract(leaf_cell) - 0.5;
		float vein = groove(blade.x + blade.y * 0.45, 0.035);
		float leaf_shape = 1.0 - smoothstep(0.25, 0.49, length(blade * vec2(1.35, 0.88)));
		float leaf_relief = 0.09 * leaf_shape * (vein - blade.x) - 0.018;
		float crest = groove(pixel.y / 1.65 + 0.30 * sin(pixel.x / 2.1 + sin(pixel.y * 0.65)), 0.028);
		float reflection = 0.125 * crest * smoothstep(0.20, 0.77, seed(floor(pixel / vec2(3.8, 1.7))));
		color += vec3(mix(mix(mineral, leaf_relief, green), reflection - 0.014, water));
	}
	// Register the approved crop to House 2's doorway and roof. Feather
	// its perimeter into the adjoining wings of the same building.
	vec2 uv = (pixel - vec2(586.0, 741.5)) / vec2(54.333333, 39.166667);
	if (all(greaterThan(uv, vec2(0.0))) && all(lessThan(uv, vec2(1.0)))) {
		vec2 edge = min(uv, 1.0 - uv) * vec2(54.333333, 39.166667);
		float blend = smoothstep(0.0, 1.7, min(edge.x, edge.y));
		color = mix(color, texture(cottage_art, uv).rgb, blend);
	}
	vec2 garden_uv = (pixel - vec2(392.0, 407.0)) / vec2(123.0, 82.0);
	if (garden_enabled && all(greaterThanEqual(garden_uv, vec2(0.0))) && all(lessThan(garden_uv, vec2(1.0)))) {
		vec4 garden = texture(garden_art, garden_uv);
		color = mix(color, garden.rgb, garden.a);
	}
	return color;
}

void fragment() {
	vec2 footprint = fwidth(source_uv) * vec2(1448.0, 1086.0);
	if (max(footprint.x, footprint.y) < 0.98) {
		vec2 pixel = source_uv * vec2(1448.0, 1086.0);
		vec3 base = page_bounds.z > 0.0
			? texture(page, (pixel - page_bounds.xy) / max(page_bounds.zw, vec2(1.0))).rgb
			: texture(detail, source_uv).rgb;
		float finish = 1.0 - smoothstep(0.34, 0.98, max(footprint.x, footprint.y));
		COLOR.rgb = mix(base, city_finish(source_uv * vec2(1448.0, 1086.0), base, finish_surface(source_uv, base)), finish);
	} else {
		ivec2 native_pixel = ivec2(clamp(floor(source_uv * vec2(1448.0, 1086.0)), vec2(0.0), vec2(1447.0, 1085.0)));
		COLOR.rgb = texelFetch(overview, native_pixel, 0).rgb;
	}
}
