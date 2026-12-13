shader_type spatial;

uniform vec2 half_size;
uniform float radius;
uniform float avenue;
uniform float rise;
uniform float clock;
uniform bool crossing;
varying vec2 world;

float grain(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.)).xz;
}

void fragment() {
	vec2 p = world + vec2(0.,half_size.y);
	vec2 q = abs(p) - half_size + radius;
	float ring = length(max(q,0.)) + min(max(q.x,q.y),0.) - radius;
	float road = min(abs(ring), min(abs(abs(p.x)-avenue), abs(p.y)));
	// The sea wraps around the entire promenade. The inner blocks are dunes.
	if (!crossing && ring < 0. && road < 5.57) {
		discard;
	}
	if (!crossing && ring >= 0. && ring < 4.93) {
		discard;
	}
	float fleck = grain(floor(world*32.));
	float swell = sin(world.x*1.12+clock) + cos(world.y*1.67-clock*.81);
	float ripple = sin(world.x*3.2+world.y*6.7+clock*2.+swell);
	float depth = ring - 8.6 + rise*1.72 + swell*.32 + ripple*.087;
	if (crossing) {
		// Shallow tongues advance from the two tide gauges before closure.
		vec2 rim = min(UV,1.-UV)*vec2(17.1,5.5) - .55;
		float front = 8.56*rise - rim.x + .17*swell;
		float edge = min(rim.x,rim.y) + .18 + .12*swell + .06*ripple;
		depth = min(front,edge);
		if (depth < -.055 || rise <= 0.) {
			discard;
		}
	}
	float wash = smoothstep(-.07,.05,depth);
	float foam = 1.-smoothstep(.055,.24,abs(depth-.1+.065*fleck));
	float crest = sin(depth*4.4+clock*2.+swell*.72);
	foam += smoothstep(.91,1.,crest)*smoothstep(.4,1.8,depth)*(.4+.37*ripple);
	vec3 ocean = mix(vec3(.015,.42,.45), vec3(.009,.058,.155), smoothstep(.1,6.2,depth));
	ocean += vec3(.055,.13,.17)*smoothstep(.74,1.,ripple)*(.55+.35*swell);
	vec3 sand = vec3(.71,.445,.247)*(.83+.24*fleck+.036*cos(p.x*3.+sin(p.y*1.21)));
	sand *= 1.-.56*smoothstep(-1.6,-.04,depth);
	ALBEDO = mix(sand,ocean,wash);
	EMISSION = wash*ocean*.49 + vec3(.51,.89,.92)*foam + sand*.038;
	ROUGHNESS = mix(.87,.29,wash);
}
