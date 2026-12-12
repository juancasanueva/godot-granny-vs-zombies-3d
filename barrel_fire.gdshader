shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;

instance uniform float burn_time = 0.0;

float hash(vec2 p) {
	vec3 v = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
	v += dot(v, v.yzx + 33.33);
	return fract((v.x + v.y) * v.z);
}

float noise_at(vec2 p) {
	vec2 cell = floor(p);
	vec2 w = smoothstep(vec2(0.), vec2(1.), fract(p));
	return mix(mix(hash(cell),hash(cell+vec2(1,0)),w.x),
	           mix(hash(cell+vec2(0,1)),hash(cell+vec2(1)),w.x),w.y);
}

void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1],
	                                      INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}

void fragment() {
	// Coordinates in metres relative to the glowing coals.
	vec2 p = vec2((UV.x-.5)*2.2, (.75-UV.y)*2.85);
	float t = burn_time;
	float rise = max(p.y,0.);
	vec2 flow = vec2(p.x*4.8, p.y*2.35-t*2.65);
	float curl = noise_at(flow+vec2(t*.3,0.))-.5;
	float x = p.x - rise*(.13+.12*sin(t*3.2)) + curl*(.16+.38*rise);
	float wisps = noise_at(flow*1.78+vec2(curl,t*.39));
	float shape = 1.-length(vec2(x*(2.32+.67*rise),(p.y-.07)*1.24)) + curl*.64 + (wisps-.5)*.65;
	float flame = smoothstep(.015,.16,shape)*smoothstep(-.16,.025,p.y);
	float heat = smoothstep(.12,.95,shape);
	vec3 fire = mix(vec3(2.4,.07,.002),vec3(4.2,1.05,.006),heat);
	fire = mix(fire,vec3(5.5,3.8,.46),heat*heat);
	float smoke = smoothstep(.27,.75,curl+.42+wisps*.23)
	            * smoothstep(.4,.96,rise)*(1.-smoothstep(.96,2.1,rise))
	            * (1.-smoothstep(.08,.31+.29*rise,abs(x)));
	float glow = max(0.,1.-length(vec2(p.x,p.y-.33))/.95);
	float sparks = 0.;
	for (int i=0; i<7; i++) {
		float id = float(i);
		float age = fract(t*(.67+.12*sin(31.*id))+id*.618);
		vec2 ember = vec2(.37*sin(id*21.+age*3.)+.27*age, .21+age*1.69);
		float d = length((p-ember)*vec2(1.,.55));
		sparks += (1.-smoothstep(.005,.024,d))*(1.-age);
	}
	float alpha = clamp(flame+glow*glow*.52+smoke*.24+sparks,0.,1.);
	vec3 light = fire*flame + vec3(1.,.19,.01)*glow*glow*.52
	           + vec3(.12,.10,.12)*smoke*.24 + vec3(3.,.84,.04)*sparks;
	ALBEDO = light/max(.001,alpha);
	ALPHA = alpha;
}
