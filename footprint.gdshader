shader_type spatial;
render_mode unshaded, depth_draw_never, shadows_disabled;

instance uniform float age = 0.0;
instance uniform float lifetime = 2.45;
instance uniform float water = 1.0;
instance uniform float blood = 0.0;
varying vec2 sole;

void vertex() {
	sole = VERTEX.xz;
}

float pad(vec2 p, vec2 extent, float radius) {
	vec2 q = abs(p) - extent + radius;
	return length(max(q,0.0)) + min(max(q.x,q.y),0.0) - radius;
}

void fragment() {
	// A rounded toe and separate heel, with grooves in the wet tread.
	float toe = pad(sole-vec2(0.0,0.091),vec2(0.127,0.154),0.104);
	float heel = pad(sole+vec2(0.0,0.161),vec2(0.104,0.07),0.045);
	float edge = min(toe,heel);
	float chevron = cos((sole.y-abs(sole.x)*0.43)*74.0);
	float tread = 1.0 - 0.55*smoothstep(0.1,0.96,chevron);
	float stamp = (1.0-smoothstep(-0.013,0.016,edge))*tread;
	float rim = 1.0-smoothstep(0.0,0.019,abs(edge+0.006));
	float fade = 1.0-smoothstep(0.16,1.0,age/lifetime);
	float ink = max(stamp*0.81,rim*0.62)*fade;

	// Two wave fronts expand from the sole, then dissolve into the road.
	float t = clamp(age/0.43,0.0,1.0);
	float radius = 0.125+(0.21+water*0.26)*t;
	float d = length(sole*vec2(1.05,1.0));
	float wave = 1.0-smoothstep(0.003,0.031,abs(d-radius));
	float wake = 1.0-smoothstep(0.0,0.019,abs(d-radius*0.72));
	float ripple = (wave+0.46*wake)*(1.0-t)*water;
	vec3 reflection = vec3(0.14,0.27,0.39)*(0.55+water*0.45);
	vec3 wet_sole = mix(vec3(0.008,0.02,0.038),reflection,0.38+rim*0.62);
	// Fresh blood fills the tread and pools along the edge of the sole.
	vec3 crimson = mix(vec3(0.48,0.002,0.012),vec3(0.99,0.022,0.041),rim);
	wet_sole = mix(wet_sole,crimson,sqrt(blood));
	ink = mix(ink,(1.0-smoothstep(-0.02,0.025,edge))*(0.39+0.61*tread)*fade,blood);
	ALBEDO = mix(wet_sole,vec3(0.36,0.69,0.93),ripple);
	ALPHA = max(ink,ripple*0.8);
}
