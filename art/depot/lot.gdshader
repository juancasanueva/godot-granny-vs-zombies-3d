shader_type spatial;

varying vec2 lot;

void vertex() {
	lot = VERTEX.xz * vec2(64.0, 40.0);
}

float fleck(vec2 cell) {
	vec3 v = fract(vec3(cell.xyx) * vec3(0.1031, 0.1030, 0.0973));
	v += dot(v, v.yzx + 33.33);
	return fract((v.x + v.y) * v.z);
}

float patina(vec2 uv) {
	vec2 cell = floor(uv);
	vec2 d = smoothstep(vec2(0.0), vec2(1.0), fract(uv));
	return mix(mix(fleck(cell), fleck(cell+vec2(1,0)), d.x),
	           mix(fleck(cell+vec2(0,1)), fleck(cell+1.0), d.x), d.y);
}

void fragment() {
	float grit = fleck(floor(lot * 54.0));
	float wear = patina(lot * 16.0);
	float stain = patina(lot * vec2(0.74, 1.15));
	float wet = smoothstep(0.70, 0.72, stain * 0.7 + 0.26 * patina(lot * 3.2) + wear * 0.04);
	float line = min(abs(lot.y-5.06), max(abs(mod(lot.x-4.0, 3.68)-1.84), abs(lot.y-2.55)-2.5));
	float paint = 1.0 - smoothstep(0.063, 0.088, line + (grit+wear)*0.012);
	vec3 asphalt = mix(vec3(0.051,0.048,0.067), vec3(0.025,0.024,0.045), wet);
	ALBEDO = mix(asphalt, vec3(0.64,0.61,0.54), paint) * (0.54 + grit*0.26 + wear*0.21 + stain*0.24);
	ROUGHNESS = mix(0.77, 0.29, wet);
	SPECULAR = mix(0.17, 0.49, wet);
	EMISSION = wet * vec3(0.012, 0.015, 0.029) * patina(lot + vec2(0.0,TIME*0.12));
}
