shader_type spatial;
render_mode unshaded, depth_draw_never, shadows_disabled;

uniform vec4 enamel : source_color;
uniform vec2 span;
uniform int tier;
varying float along;

// Fit the same decorative bands to the different painted prop silhouettes.
void vertex() {
	along = (VERTEX.z - span.x + 0.18 * VERTEX.y) / span.y;
}

void fragment() {
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.0);
	float distance_to_band = abs(along - 0.59);
	if (tier >= 2) {
		distance_to_band = min(distance_to_band, abs(along - 0.68));
	}
	if (tier >= 3) {
		distance_to_band = min(distance_to_band, abs(along - 0.77));
	}
	float band = 1.0 - smoothstep(0.018, 0.028, distance_to_band);
	float shine = 1.0 - smoothstep(0.0, 0.09, abs(fract(TIME * 0.38) * 2.0 - 0.4 - along));
	ALBEDO = mix(enamel.rgb, vec3(1.0), 0.28 * shine);
	EMISSION = enamel.rgb * (0.65 * band + 0.75 * rim + shine);
	ALPHA = clamp(0.065 + 0.62 * rim + 0.86 * band + 0.23 * shine, 0.0, 1.0);
}
