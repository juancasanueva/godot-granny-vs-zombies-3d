shader_type spatial;

uniform float rain_time;
uniform float downpour;
varying vec2 world;
varying vec2 local;

float hash_at(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float noise_at(vec2 p) {
	vec2 cell = floor(p);
	vec2 w = smoothstep(vec2(0.0), vec2(1.0), fract(p));
	return mix(mix(hash_at(cell), hash_at(cell + vec2(1,0)), w.x),
	           mix(hash_at(cell + vec2(0,1)), hash_at(cell + vec2(1,1)), w.x), w.y);
}

void vertex() {
	local = VERTEX.xz;
	world = local + MODEL_MATRIX[3].xz;
}

void fragment() {
	// Keep the waterline still while the rain and reflections move inside it.
	float bank = noise_at(world * 1.65) * 0.55 + noise_at(world * 4.8) * 0.31
	           + noise_at(world * 13.0) * 0.14;
	float depth = 0.97 - length((UV - 0.5) * 2.4) + clamp((bank - 0.5) * 0.84, -0.22, 0.16);
	float cover = smoothstep(-0.06, 0.09, depth);
	if (cover <= 0.0) {
		discard;
	}

	// Work in metres, not stretched UVs. Stagger the drops per pool and
	// move the point of impact only when the previous wave has faded.
	vec2 slope = vec2(0.0);
	float glint = 0.0;
	for (int i = 0; i < 5; i++) {
		float seed = hash_at(MODEL_MATRIX[3].xz + float(i) * 7.3);
		float cycle = rain_time * (0.78 + 0.31 * seed) + seed * 5.0;
		float age = fract(cycle);
		vec2 key = vec2(seed, floor(cycle));
		vec2 drop = (vec2(hash_at(key), hash_at(key + 5.7)) - 0.5) * vec2(2.22, 1.03);
		vec2 delta = local - drop;
		float d = length(delta);
		float front = d - age * 0.62;
		float fade = (1.0 - smoothstep(0.06, 0.81, age)) * (i < 2 ? 1.0 : downpour);
		float crest = 1.0 - smoothstep(0.0, 0.032, abs(front));
		float wake = 1.0 - smoothstep(0.0, 0.042, abs(front + 0.095));
		slope += delta / max(d, 0.001) * (crest - wake * 0.6) * fade;
		glint += (crest + wake * 0.38) * fade;
	}

	vec2 drift = vec2(bank - 0.5, noise_at(world * 6.0) - 0.5);
	NORMAL = normalize(NORMAL + mat3(VIEW_MATRIX) * vec3(slope.x, 0.0, slope.y) * 0.16
	                         + mat3(VIEW_MATRIX) * vec3(drift.x, 0.0, drift.y) * 0.055);
	float sky = smoothstep(0.23, 0.78, noise_at(world * vec2(0.54, 1.4) + slope * 0.23));
	float grazing = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	ALBEDO = vec3(0.022, 0.032, 0.053);
	ROUGHNESS = 0.12 + (1.0 - cover) * 0.38;
	SPECULAR = 0.72;
	EMISSION = vec3(0.096, 0.15, 0.235) * (0.09 + sky * 0.32 + grazing + glint * 1.35);
	ALPHA = cover * (0.54 + 0.20 * sky + 0.13 * min(glint, 1.0));
}
