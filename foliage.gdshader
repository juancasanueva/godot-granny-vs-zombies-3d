shader_type spatial;
render_mode world_vertex_coords, cull_disabled;

uniform float phase;
uniform float strength;
uniform float height;
uniform float bend;
uniform float roughness;
uniform vec2 wind;

void vertex() {
	// Local height anchors the roots. World-space gusts cross even rotated hedges.
	float scale_y = length(MODEL_MATRIX[1].xyz);
	float local_y = (VERTEX.y - MODEL_MATRIX[3].y) / scale_y;
	float tip = smoothstep(0.02, height, local_y) * scale_y;
	float gust = phase - dot(VERTEX.xz, wind) * 0.83;
	float ripple = sin(phase * 2.4 - dot(VERTEX.xz, vec2(5.1, -2.7)));
	float lean = 0.48 + 0.43 * sin(gust) + 0.13 * ripple;
	vec2 crosswind = vec2(-wind.y, wind.x);
	VERTEX.xz += (wind * lean + crosswind * ripple * 0.14) * bend * tip * strength;
}

void fragment() {
	ALBEDO = COLOR.rgb;
	ROUGHNESS = roughness;
}
