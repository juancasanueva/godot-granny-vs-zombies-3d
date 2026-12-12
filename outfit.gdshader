shader_type spatial;
render_mode cull_disabled;

uniform vec4 cloth : source_color;

// Chest and Grip share vertex-painted cloth, skin and apron (art/cast/build.py).
// Preserve the painted folds by scaling each fabric relative to its base red.
void vertex() {
	vec3 paint = COLOR.rgb;
	if (paint.b > 1.8 * paint.g) {
		COLOR.rgb = cloth.rgb * (paint.r / 0.36);
	} else if (paint.b > paint.g && paint.r < 0.15) {
		COLOR.rgb = cloth.rgb * (paint.r / 0.18);
	}
}

void fragment() {
	ALBEDO = COLOR.rgb;
	ROUGHNESS = 0.69;
}
