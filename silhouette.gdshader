shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled, depth_draw_never, depth_test_inverted;
// Zombies mark the pixels they cover with 2 (see Cast.actor). Granny's first pass
// resets her visible pixels to 1. Drawing here also writes 1, so overlapping parts blend once.
stencil_mode read, write, compare_less, 1;

uniform vec4 tint : source_color = vec4(1.0, 0.733, 0.282, 1.0);

void fragment() {
	// A bright rim over a softer fill keeps her pose and facing readable.
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 1.6);
	ALBEDO = mix(tint.rgb * 0.62, tint.rgb * 1.15, rim);
	ALPHA = tint.a * mix(0.62, 1.0, rim);
}
