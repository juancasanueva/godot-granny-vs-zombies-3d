extends Node3D

const Armory = preload("res://armory.gd")
const Fade = preload("res://foreground_fade.gd")
const Threats = preload("res://survival/threats.gd")
const GEARS = preload("res://survival/siege.gd").GEAR
const WeaponSounds = preload("res://weapon_sounds.gd")
const GOLD := "+ffda52"

var art
var score
var stopped := false
var last_shot := -10.
var last_kills := 0
var equipped := -1
var crate: Node3D
var lid: Node3D
var stock: Node3D
var cue: Node3D
var arrow: Node3D
var fx = preload("res://street_fx.gd").new()
var town
var lightning: DirectionalLight3D
var opening := false
var sirens := []
var beams := []
var walkers := []
var runners := []
var trails := []
var hits := []

func build(r, fresh := true):
	art = r.game.art
	var raid = r.s.siege
	last_shot = raid.fired
	last_kills = raid.kills
	opening = fresh
	_supplies(r.game.hero,r.point(raid.crate))
	_lights(r.town.ROOF,r.town.RISE)
	fx.setup(art)
	town = r.town
	r.siege.defeated.connect(_fall)
	add_child(fx)
	if r.game.mix.music:
		score = preload("res://survival/siege_music.gd").new()
		add_child(score)
		score.begin(r.game,fresh)

# Fallen rigs can slide along the stairs as well as across the deck.
func ground(p: Vector3) -> float:
	return town.height(Vector2(p.x,p.z))

func pause_audio(paused: bool, muted: bool):
	if score and not stopped:
		score.pause_audio(paused,muted)

func stop():
	stopped = true
	if score:
		score.stop()
	lightning.hide()
	fx.clear()

func equip(r):
	var raid = r.s.siege
	if raid.armed and equipped!=raid.slot:
		equipped = raid.slot
		art.equip(r.game.hero,GEARS[equipped])

func sync(r, dt):
	if stopped:
		return
	var s = r.s
	var raid = s.siege
	var age: float = 90.-s.countdown
	var opened := smoothstep(.02,.58,age)
	lid.rotation.x = -1.97*opened-.12*sin(PI*smoothstep(.48,.84,age))
	stock.visible = not raid.armed
	stock.position.y = .32+.39*opened
	cue.visible = not raid.armed
	arrow.position.y = 1.77+.14*sin(s.time*6.)
	equip(r)
	_illuminate(r,age)
	_horde(r,raid.mobs)
	fx.step(dt)
	if raid.fired!=last_shot and r.game.settings.values.flashes:
		fx.shoot(art.muzzle(r.game.hero),r.game.hero.basis.z)
	_bursts(r,raid)
	if score:
		score.swell(s.countdown)
	var gear = GEARS[raid.slot]
	if raid.fired!=last_shot:
		r.game.haptics.shot(gear)
	if not r.game.muted and (not score or not score.quiet):
		if raid.fired!=last_shot:
			r.game.sound(WeaponSounds.cue(gear))
		if raid.kills>last_kills:
			r.game.sound("splat")
	last_shot = raid.fired
	last_kills = raid.kills

func _supplies(hero, at: Vector3):
	crate = art.group(self,at)
	crate.rotation.y = .7
	art.shade(crate,Vector3.UP*.04,1.66,1.12)
	art.box(crate,Vector3.UP*.22,Vector3(1.64,.42,.98),"245260")
	art.box(crate,Vector3.UP*.44,Vector3(1.72,.09,1.04),"101d32")
	art.box(crate,Vector3.UP*.49,Vector3(1.51,.03,.87),"44806c")
	lid = art.group(crate,Vector3(0,.51,-.5))
	art.box(lid,Vector3(0,.07,.5),Vector3(1.72,.14,1.03),"2f7581")
	for side in [-1,1]:
		art.box(crate,Vector3(.63*side,.23,0),Vector3(.16,.44,1.03),"ffc53f")
		art.box(lid,Vector3(.63*side,.07,.5),Vector3(.16,.17,1.04),"ffc53f")
		art.box(crate,Vector3(.28*side,.24,.51),Vector3(.32,.08,.04),GOLD)
	art.box(crate,Vector3(0,.23,.51),Vector3(.15,.23,.07),"9ccacd")
	stock = art.group(crate)
	var grip = hero.get_node("Body/Chest/Grip")
	for i in GEARS.size():
		var prop = grip.get_node(NodePath(art.PROPS[GEARS[i]-1])).duplicate()
		stock.add_child(prop)
		prop.show()
		prop.position = Vector3((i-1.5)*.37,0,-.17)
		prop.rotation.x = -.35
		prop.scale *= .6
	cue = art.group(crate)
	art.hoop(cue,Vector3.UP*.06,1.16,.037,GOLD)
	art.light(cue,Vector3.UP*1.6,"ffdf73",3.5,4)
	arrow = art.group(cue)
	for side in [-1,1]:
		art.box(arrow,Vector3(.17*side,0,0),Vector3(.48,.125,.11),GOLD).rotation.z = .69*side

func _lights(roof: Rect2, height: float):
	lightning = DirectionalLight3D.new()
	lightning.light_color = Color("c6deff")
	lightning.rotation_degrees = Vector3(-39,158,0)
	add_child(lightning)
	for side in [-1,1]:
		var center := roof.get_center()
		sirens.append(art.light(self,Vector3(center.x+3*side,height+2.6,center.y+1.5*side),"ff2436",5,8))
		for end in [-1,1]:
			var corner := roof.get_center()+Vector2(side,end)*(roof.size*.5-Vector2.ONE*.28)
			var base = art.group(self,Vector3(corner.x,height,corner.y))
			art.tube(base,Vector3.UP*.54,.13,.11,1.08,"182b46")
			art.tube(base,Vector3.UP*1.16,.2,.16,.28,"+ff263f")
			sirens.append(art.light(base,Vector3.UP*1.48,"ff1c28",5,9))
		var beam := SpotLight3D.new()
		beam.light_color = Color("c5eeff")
		beam.spot_attenuation = .56
		add_child(beam)
		var cone = art.tube(beam,Vector3.ZERO,1,.04,1,"+bbe7ff")
		cone.material_override = Fade.translucent(cone.material_override,.955)
		cone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		cone.rotation.x = PI/2
		beams.append(beam)

func _illuminate(r, age: float):
	var flashing: bool = r.game.settings.values.flashes
	lightning.visible = opening and flashing and age<.64
	lightning.light_energy = 1.95*(1-smoothstep(.04,.64,age))
	for i in sirens.size():
		var pulse := .5+.5*cos(r.s.time*5.7+i*PI*.5)
		sirens[i].light_energy = 1.5+9*pulse*pulse if flashing else 3.
	var aircraft = r.stage.aircraft
	for i in beams.size():
		var beam = beams[i]
		beam.visible = aircraft.visible and r.s.countdown>0
		if not beam.visible:
			continue
		var side := 2*i-1
		var t: float = r.s.time*1.7
		var aim: Vector3 = r.stage.pad+Vector3(side*5*sin(t),0,side*3.5*cos(t*.76))
		beam.position = aircraft.to_global(Vector3(1.5,.9,side*.81))
		beam.look_at(aim)
		var distance: float = beam.position.distance_to(aim)
		beam.light_energy = distance*1.6*smoothstep(0,3,r.s.countdown)
		beam.spot_range = distance+4
		beam.spot_angle = rad_to_deg(atan2(1.95,distance))
		var cone = beam.get_child(0)
		cone.position.z = -distance*.5
		cone.scale = Vector3(1.95,distance,1.95)
		cone.material_override.albedo_color.a = .045*smoothstep(0,3,r.s.countdown)

func _fall(mob, direction: Vector2):
	if stopped or not is_inside_tree():
		return
	var pool = runners if mob.fast else walkers
	var actor = null
	# Release the actual rig before _horde compacts the surviving models.
	for i in pool.size():
		if is_same(pool[i].get_meta("mob"),mob):
			actor = pool.pop_at(i)
			break
	if not actor:
		# A zombie can spawn and be hit before its first draw.
		actor = art.actor(self,2 if mob.fast else 1)
		_pose(actor,mob)
	var push = Vector3(direction.x,0,direction.y)
	fx.impact(actor.position,push,true)
	fx.fall(actor,push)

func _pose(actor,mob,granny=null):
	actor.position = Vector3(mob.p.x,town.height(mob.p),mob.p.y)
	Threats.pose(art,actor,mob,1.,granny if mob.climb>=1. else null,town)

func _horde(r, mobs: Array):
	var slow := 0
	var quick := 0
	for mob in mobs:
		var pool := runners if mob.fast else walkers
		var index := quick if mob.fast else slow
		if index==pool.size():
			var actor = art.actor(self,2 if mob.fast else 1)
			var hands = art.group(actor)
			hands.name = "Hands"
			for path in ["Body/Chest/SleeveL/HandL","Body/Chest/SleeveR/HandR"]:
				hands.add_child(actor.get_node(path).duplicate())
			pool.append(actor)
		var actor = pool[index]
		actor.set_meta("mob",mob)
		actor.show()
		_pose(actor,mob,r.s.pos)
		actor.get_node("FootShadow").visible = mob.climb>=1.
		actor.get_node("Hands").visible = mob.climb<.62
		actor.get_node("Body/Chest/SleeveL/HandL").visible = mob.climb>=.62
		actor.get_node("Body/Chest/SleeveR/HandR").visible = mob.climb>=.62
		actor.get_node("Body").visible = mob.climb>.3
		if mob.climb<1.:
			_climb(actor,r.town.ROOF,mob)
		if mob.fast:
			quick += 1
		else:
			slow += 1
	_retire(walkers,slow)
	_retire(runners,quick)

func _retire(pool: Array, used: int):
	for i in range(used,pool.size()):
		pool[i].hide()

# The simulation holds the target just inside the rim. Animate in from
# outside without moving the hit point or giving climbers a floating shadow.
func _climb(actor, roof: Rect2, mob):
	var t: float = mob.climb
	var face := Vector3(mob.face.x,0,mob.face.y)
	var rim: Vector2 = roof.get_center()-mob.face*roof.size*.5
	var inset: float = (mob.p-rim).dot(mob.face)
	var ledge: Vector3 = actor.position-face*inset
	var pull := smoothstep(.27,.79,t)
	var vault := smoothstep(.56,1,t)
	actor.position -= face*(inset+.48)*(1-vault)
	actor.position.y += lerpf(-2.6,.89,pull)*(1-smoothstep(.81,1.,t))
	var chest = actor.get_node("Body/Chest")
	chest.rotation.x += .77*sin(vault*PI)
	chest.get_node("SleeveL").rotation.x += lerpf(-1.,.63,pull)*(1-vault)
	chest.get_node("SleeveR").rotation.x += lerpf(-1.3,.57,pull)*(1-vault)
	actor.get_node("Body/Left").rotation.x -= 1.2*sin(vault*PI)
	var hands = actor.get_node("Hands")
	if hands.visible:
		hands.global_position = ledge
		for i in 2:
			var hand = hands.get_child(i)
			var grip := smoothstep(0.,.15,t-.09*i)
			hand.position = Vector3((i-.5)*.93,lerpf(.58,1.29,grip),-.19+.32*grip)
			hand.rotation.x = lerpf(-1.5,.74,grip)
			hand.scale = Vector3.ONE*(1.38-.35*pull)
			var wrist = chest.get_node("SleeveL/HandL" if i==0 else "SleeveR/HandR")
			hand.global_position = hand.global_position.lerp(wrist.global_position,smoothstep(.47,.62,t))

func _bursts(r, raid):
	for i in raid.shots.size():
		var shot = raid.shots[i]
		if i==trails.size():
			trails.append(art.ball(self,Vector3.ZERO,Vector3.ONE,GOLD))
		var trail = trails[i]
		trail.show()
		var width = .2 if shot.gear==5 else .084
		trail.scale = Vector3(width,width,.56)
		trail.position = Vector3(shot.p.x,r.town.RISE+1.07,shot.p.y)
		trail.position += shot.get("offset",Vector3.ZERO)*smoothstep(.75,.95,shot.life)
		trail.rotation.y = atan2(shot.dir.x,shot.dir.y)
		trail.material_override = art.material("+"+Armory.GEAR[shot.gear].tint)
	_retire(trails,raid.shots.size())
	var used := 0
	for impact in raid.effects:
		if impact.kill: # Ignore legacy kill markers in suspended runs.
			continue
		if used==hits.size():
			var hit = art.group(self)
			for j in 6:
				art.box(hit,Vector3.ZERO,Vector3.ONE,GOLD)
			hits.append(hit)
		var hit = hits[used]
		used += 1
		hit.show()
		hit.position = r.point(impact.p)+Vector3.UP
		var paint = art.material("+"+Armory.GEAR[impact.gear].tint)
		var t := clampf(impact.age/.28,0,1)
		for j in 6:
			var spark = hit.get_child(j)
			var angle := TAU*j/6.
			var reach := (.17+sqrt(t))*.55
			spark.material_override = paint
			spark.position = Vector3(sin(angle)*reach,sin(t*PI)*(.6 if j%2 else 1.),cos(angle)*reach)
			spark.rotation = Vector3(-.6+t,angle,0)
			spark.scale = Vector3(.13,.13,.36)*maxf(.01,1-t)
	_retire(hits,used)
