shader_type spatial;

instance uniform float damage = 0.0;
instance uniform float heat = 0.0;
varying vec3 panel;

void vertex() {
	// All traffic meshes face local +X. Fold the hood and sink the roof,
	// keeping the wheels planted and the original road footprint intact.
	panel = VERTEX;
	float hood = smoothstep(0.9,1.75,panel.x);
	float roof = smoothstep(0.83,1.9,panel.y);
	float buckle = sin(panel.x*6.7+panel.z*2.7);
	float crush = damage*damage;
	VERTEX.y -= crush * (roof*(0.5+0.12*buckle)
		+ hood*smoothstep(0.34,0.92,panel.y)*(0.12+0.19*buckle));
	VERTEX.x -= crush * hood * smoothstep(0.26,0.93,panel.y)*0.24;
}

void fragment() {
	vec3 p = panel*vec3(3.2,5.1,4.7);
	float folds = sin(p.x+sin(p.z))*cos(p.y+p.z);
	float flakes = sin(6.7*p.x+p.y)*sin(5.1*p.z-3.8*p.y);
	float ash = clamp(0.45+0.29*folds+0.17*flakes,0.0,1.0);
	float burn = smoothstep(0.1,1.0,damage+panel.x*0.14+folds*0.15);
	vec3 soot = mix(vec3(0.012,0.009,0.017),vec3(0.15,0.105,0.088),ash*ash);
	ALBEDO = mix(COLOR.rgb,soot,max(burn,pow(damage,4.0)));
	ROUGHNESS = mix(0.52,0.96,burn);
	float engine = smoothstep(1.12,1.55,panel.x)*smoothstep(0.72,1.02,panel.y);
	float fissures = 1.0-smoothstep(0.015,0.095,abs(folds+flakes*0.14));
	EMISSION = vec3(2.3,0.26,0.02)*engine*fissures*heat;
}
