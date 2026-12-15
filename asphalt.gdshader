shader_type spatial;

varying vec2 road;
uniform vec2 half_size = vec2(0.0);
uniform vec2 streets;
uniform float radius;
uniform bool cross_town;
uniform bool urban;
uniform bool parking;
uniform bool station;
uniform bool mall;
uniform vec2 garage;
uniform vec4 subways;
uniform vec3 cutaway;
uniform vec4 park_a;
uniform vec4 park_b;
uniform sampler2D damage_mask : hint_default_black, filter_linear, repeat_disable;
uniform vec4 mask_uv;
uniform float downpour : hint_range(0.0,1.0) = 0.0;
uniform float rain_time;

vec3 lanes(vec2 pos) {
	vec2 q = abs(pos + vec2(0.,half_size.y)) - half_size + radius;
	float ring = length(max(q,0.)) + min(max(q.x,q.y),0.) - radius;
	float avenue = min(abs(pos.x-streets.x),abs(pos.x-streets.y));
	float middle = cross_town ? abs(pos.y+half_size.y) : 1000.;
	// The cross streets terminate on the ring, without asphalt outside town.
	return vec3(ring,max(avenue,ring),max(middle,ring));
}

float grit(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float noise_at(vec2 p) {
	vec2 cell = floor(p);
	vec2 w = smoothstep(vec2(0.0), vec2(1.0), fract(p));
	return mix(mix(grit(cell), grit(cell + vec2(1,0)), w.x),
	           mix(grit(cell + vec2(0,1)), grit(cell + vec2(1,1)), w.x), w.y);
}

float raindrop(vec2 p) {
	vec2 cell = floor(p);
	vec2 loc = fract(p) - 0.25 - vec2(grit(cell), grit(-cell)) * 0.5;
	float age = fract(rain_time * 0.92 + grit(cell + 73.0));
	float d = length(loc);
	float impact = (1.0 - smoothstep(0.0, 0.055, d)) * (1.0 - smoothstep(0.0, 0.09, age));
	float ring = 1.0 - smoothstep(0.0, 0.034, abs(d - age * 0.57));
	return impact + ring * (1.0 - smoothstep(0.04, 0.38, age));
}

vec2 passage(vec2 p) {
	vec2 a = p-subways.xy;
	vec2 b = p-subways.zw;
	return abs(a.y)<abs(b.y) ? abs(a) : abs(b);
}

// Match MallParking.depth: a west ramp, P1 and opposing east escalators.
float garage_depth(vec2 p) {
	float span = p.x >= -9. && p.x <= 6. ? 7.5 : 3.2;
	float ramp = min((p.x+16.)/7.,(15.-p.x)/9.);
	return 3.2*clamp(ramp,0.,1.)*step(abs(p.y),span);
}

void vertex() {
	// Stretch only the outer grass apron, not the playable streets or curbs.
	if (half_size.x > 0. && !parking) {
		vec2 apron = max(abs(VERTEX.xz) - half_size - 10., vec2(0.));
		VERTEX.xz += sign(VERTEX.xz) * apron * 6.;
	}
	road = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
	if (half_size.x > 0.) {
		vec3 d = abs(lanes(road));
		VERTEX.y = 0.124*smoothstep(3.55,3.91,min(d.x,min(d.y,d.z)));
		if (mall) {
			VERTEX.y -= garage_depth(road-garage);
		}
		if (station) {
			// Match Railway.depth so feet and shadows follow the ramp.
			vec2 dsub = passage(road);
			VERTEX.y -= 3.*(1.-smoothstep(1.65,2.,dsub.x))*(1.-smoothstep(2.,6.,dsub.y));
		}
	}
}

void fragment() {
	float gravel = grit(floor(road * 48.0));
	float grain = noise_at(road * 13.0);
	float water = noise_at(road * vec2(0.68, 1.22)) * 0.67
	            + noise_at(road * vec2(2.5, 5.2)) * 0.28 + grain * 0.05;
	// When rain intensifies, water fills shallow depressions around each pool.
	float wet = smoothstep(0.573, 0.622, water + downpour * 0.102);
	vec3 lane = lanes(road);
	bool level = half_size.x > 0.;
	vec2 local = abs(road + vec2(0.,half_size.y));
	vec2 q = local-half_size+radius;
	float horizontal = min(abs(lane.x),lane.z);
	float dist = level ? min(horizontal,lane.y) : abs(road.y);
	float edge = parking ? 0. : smoothstep(3.0, 3.64, dist);
	bool curve = level && min(q.x,q.y)>0.;
	float run = level && (lane.y < horizontal || q.x > q.y && lane.z>5.) ? road.y : road.x;
	vec2 dash = vec2(abs(mod(run + 1.17, 2.34) - 1.17),dist);
	float wear = (grain + gravel) * 0.009;
	float paint = (1.0 - smoothstep(0.573, 0.59, dash.x + wear))
	            * (1.0 - smoothstep(0.101, 0.116, dash.y + wear));
	vec3 stone = mix(vec3(0.045, 0.043, 0.062), vec3(0.027, 0.029, 0.05), wet);
	float junction = min(max(lane.y,horizontal),max(lane.z,abs(lane.x)));
	if (parking) {
		paint = 0.;
		stone *= 1.17;
	}
	if (level) {
		if (curve) {
			paint = 1.-smoothstep(.082,.106,dist+wear);
		}
		paint *= smoothstep(5.68,5.75,junction);
	}
	vec3 surface = mix(stone, vec3(0.88, 0.427, 0.043), paint);
	if (level && lane.x < 3.4 && junction < 5.5 && junction>4.06 && dist<3.36) {
		float stripe = max(step(abs(fract(dist/0.85)-0.5),0.23),step(0.57,abs(junction-4.78)));
		surface = mix(surface,vec3(0.69,0.685,0.64),stripe);
	}
	ALBEDO = surface * (0.8 + gravel * 0.21 + grain * 0.19) * (1.0 - edge * 0.7);
	ROUGHNESS = mix(0.68 - downpour * 0.12, 0.19 - downpour * 0.055, wet) + (grain - 0.5) * 0.06;
	SPECULAR = mix(0.21, 0.57, wet);

	// Broken reflections of the sky in low spots, disturbed by rain.
	float sky = smoothstep(0.17, 0.86, noise_at(road * vec2(0.41, 0.778)));
	float ripple = raindrop(road * 1.35);
	EMISSION = vec3(0.074, 0.093, 0.164) * wet *
	           (0.24 * sky + ripple * (0.85 + downpour * 0.45)) * (1.0 - edge);
	if (level && dist>3.56) {
		float arc = curve ? atan(max(q.y,0.0001),max(q.x,0.0001))*radius : run;
		float seam = min(abs(fract(arc/1.52)-0.5)*1.52,abs(dist-3.94));
		vec3 cement = vec3(.24,.24,.28)*mix(.38,1.,smoothstep(.012,.036,seam));
		cement *= (0.78+0.12*gravel+0.14*grain+0.09*noise_at(road*2.));
		cement *= mix(.48,1.,smoothstep(3.6,3.81,dist));
		vec3 turf = mix(vec3(.018,.055,.021),vec3(.055,.15,.035),noise_at(road*0.95));
		turf *= .65+grain*.25+gravel*.34;
		if (lane.x < -5.55) {
			vec2 a = road-park_a.xy;
			vec2 b = road-park_b.xy;
			vec2 park = vec2(1000.);
			if (all(lessThan(abs(a),park_a.zw))) {
				park = a;
			} else if (all(lessThan(abs(b),park_b.zw))) {
				park = b;
			}
			float path = min(abs(length(park)-2.29),abs(park.x));
			path = min(path,abs(park.y-0.64*sin(park.x*0.52)));
			float border = smoothstep(.7,.82,path+grain*.12);
			vec3 gravel_path = vec3(.22,.15,.097)*(.66+grain*.38+gravel*.28);
			turf = mix(gravel_path,turf,border);
		}
		ALBEDO = mix(cement,turf,smoothstep(5.60,5.68,dist));
		if (urban) {
			// Dark slate pavers and a warm curb stripe instead of grass.
			vec2 joint = abs(fract(road * vec2(.65,1.3))-.5);
			float gap = smoothstep(.47,.5,max(joint.x,joint.y));
			vec3 pavers = vec3(.115,.118,.165)*(.75+.32*grain+.2*gravel-.36*gap);
			ALBEDO = mix(cement,pavers,smoothstep(5.60,5.68,dist));
			ALBEDO = mix(ALBEDO,vec3(.76,.39,.07),1.-smoothstep(.055,.085,abs(dist-3.85)));
		}
		EMISSION = vec3(0.);
		if (urban || dist < 5.60) {
			ROUGHNESS = mix(.66, .25, wet);
			SPECULAR = mix(.17, .45, wet);
		} else {
			ROUGHNESS = .87;
			SPECULAR = .17;
			wet = 0.;
		}
	}
	if (station) {
		vec2 sub = passage(road);
		// Dither out the near lip of the cutaway when Granny is below grade.
		vec2 relative = road-cutaway.xy;
		if (cutaway.z>0. && dot(relative,vec2(.643,.766))>0.
			&& abs(dot(relative,vec2(.766,-.643)))<1.6 && length(relative)<cutaway.z
			&& sub.x>1.55 && mod(FRAGCOORD.x+FRAGCOORD.y*2.,4.)>0.5) {
			discard;
		}
		if (sub.x<2. && sub.y<6.) {
			float tread = step(.87,fract(sub.y*2.7))*step(2.,sub.y);
			ALBEDO = mix(vec3(.085,.124,.18),vec3(.33,.44,.47),tread);
			EMISSION = vec3(.08,.72,.72)*step(1.36,sub.x)*step(sub.x,1.48);
			wet = 0.;
			ROUGHNESS = .67;
			SPECULAR = .17;
		} else if (sub.y < 4.65 && abs(road.x)<half_size.x-5.8) {
			float seam = step(.97,fract(road.x*.6))+step(.96,fract(sub.y*1.1));
			ALBEDO = vec3(.18,.19,.225)*(.71+grain*.28+gravel*.12-.32*seam);
			float stripe = 1.-smoothstep(.10,.12,abs(sub.y-2.23));
			float ridges = step(.3,fract(road.x*5.))*step(.42,fract(sub.y*8.));
			ALBEDO = mix(ALBEDO,vec3(.98,.56,.052)*(.85+.15*ridges),stripe);
			ROUGHNESS = mix(.63,.29,wet);
		}
	}
	if (mall) {
		// Speckled terrazzo, brass joints and a double teal/pink border.
		vec2 tile = abs(fract(road*.8)-.5);
		float joint = smoothstep(.474,.497,max(tile.x,tile.y));
		float checker = mod(dot(floor(road*.8),vec2(1.)),2.);
		vec3 stone_tile = mix(vec3(.146,.136,.203),vec3(.243,.244,.315),checker*.57);
		stone_tile *= .83+grain*.14+gravel*.2;
		float inlay = 1.-smoothstep(.26,.31,abs(dist-3.13));
		ALBEDO = mix(stone_tile,vec3(.024,.218,.221),inlay)*(1.-.56*joint);
		ALBEDO = mix(ALBEDO,vec3(.68,.283,.176),1.-smoothstep(.04,.07,abs(dist-3.55)));
		EMISSION = vec3(.24,.02,.082)*(1.-smoothstep(.02,.05,abs(dist-2.64)));
		ROUGHNESS = .31+.08*grain;
		SPECULAR = .54;
		wet = 0.;
		float drop = garage_depth(road-garage);
		if (drop > 0.) {
			ALBEDO = vec3(.117,.133,.178)*(.74+grain*.4+gravel*.14);
			EMISSION = vec3(0.);
			ROUGHNESS = .71;
		}
		vec2 rel = road-cutaway.xy;
		if (cutaway.z>0. && dot(rel,vec2(.643,.766))>0.
			&& abs(dot(rel,vec2(.766,-.643)))<1.6 && length(rel)<cutaway.z
			&& drop < .5 && mod(FRAGCOORD.x+FRAGCOORD.y*2.,4.)>0.5) {
			discard;
		}
	}
	// Distort the reflected scene a little at the water's edge and on impact.
	vec2 slope = vec2(grain - 0.5, water - 0.58) * 0.032 + vec2(0.05, -0.07) * ripple;
	NORMAL = normalize(NORMAL + mat3(VIEW_MATRIX) * vec3(slope.x,0.,slope.y) * wet);
	// Burn through paint, stone and wet reflections alike. World-space noise
	// breaks up the outline without a separate transparent decal over curbs.
	vec2 mark_uv = (road - mask_uv.xy) * mask_uv.zw;
	float depth = texture(damage_mask,mark_uv).r;
	float ash = noise_at(road * 3.5) * 0.6 + grain * 0.3 + gravel * 0.1;
	float charred = smoothstep(0.08,0.66,depth + (ash-0.5)*min(0.72,depth*2.0));
	vec3 soot = mix(vec3(0.057,0.026,0.019),vec3(0.004,0.003,0.006),depth);
	ALBEDO = mix(ALBEDO,soot*(0.6+ash),charred);
	ROUGHNESS = mix(ROUGHNESS,0.93,charred);
	SPECULAR *= 1.0 - charred*0.88;
	EMISSION *= 1.0 - charred;
}
