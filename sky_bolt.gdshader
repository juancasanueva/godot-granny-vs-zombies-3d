shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, fog_disabled;

uniform float charge;

void fragment() {
	float r = abs(UV.x);
	float core = 1.0 - smoothstep(0.025, 0.12, r);
	float halo = pow(max(0.0, 1.0 - r), 3.0);
	ALBEDO = vec3(0.23, 0.49, 1.0) * halo * 1.55 + vec3(2.6, 3.1, 3.5) * core;
	ALPHA = charge * smoothstep(0.0, 0.24, UV.y);
}
