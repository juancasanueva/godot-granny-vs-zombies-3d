shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;

instance uniform float age = 0.0;
instance uniform float seed = 0.0;

float hash(vec2 p) {
	vec3 v = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
	v += dot(v, v.yzx + 33.33);
	return fract((v.x + v.y) * v.z);
}

float noise_at(vec2 p) {
	vec2 cell = floor(p);
	vec2 w = smoothstep(vec2(0.0), vec2(1.0), fract(p));
	return mix(mix(hash(cell),hash(cell+vec2(1,0)),w.x),
	           mix(hash(cell+vec2(0,1)),hash(cell+vec2(1)),w.x),w.y);
}

void vertex() {
	// Preserve the sphere of smoke from every camera angle.
	vec3 size = vec3(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz),1.0);
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0]*size.x,
		INV_VIEW_MATRIX[1]*size.y, INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}

void fragment() {
	vec2 point = (UV-0.5)*2.0;
	vec2 drift = point*1.72 + vec2(seed,age*3.1);
	float curl = noise_at(drift) * 0.59 + noise_at(drift*2.7 + seed) * 0.29
	           + noise_at(drift*6.4 - age) * 0.12;
	float cloud = 1.0 - length(point) + (curl - 0.56)*0.87;
	float heat = smoothstep(0.18,0.84,cloud*0.68 + curl - age*1.96);
	vec3 soot = mix(vec3(0.014,0.01,0.017), vec3(0.115,0.09,0.096),curl);
	vec3 fire = mix(vec3(1.4,0.092,0.006),vec3(3.8,1.9,0.26),heat*heat);
	ALBEDO = mix(soot,fire,heat);
	ALPHA = smoothstep(0.09,0.52,cloud) * (1.0 - smoothstep(0.28,1.0,age));
}
