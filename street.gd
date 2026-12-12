extends Node3D

const STREET_YAW = deg_to_rad(40.0)
const RIGHT = Vector3(cos(STREET_YAW),0,-sin(STREET_YAW))
const NEAR = Vector3(sin(STREET_YAW),0,cos(STREET_YAW))
const TITLE_CENTER = Vector3(0,0,-2.36)
const ZOOM_STEP = 0.05
const MAX_ZOOM_OUT = 1.25
const District = preload("res://district.gd")
const WAVE_SETS = [[7,11,15,20,26],[9,14,19,24,30],[12,17,23,29,36]]
var level := 0
var district
var WAVES = WAVE_SETS[0]
const PACE = [0.0, 1.02, 2.0, 0.82]
const LIFE = [0, 2, 1, 6]
var BOUNDS: Vector3
const RISE_TIME = 0.78
const BURIAL_DEPTH = 2.96

var art = preload("res://cast.gd").new()
var effects = preload("res://street_fx.gd").new()
var kick := 0.0
var camera := Camera3D.new()
var view_scale := 1.0
var target_view_scale := 1.0
var hud = preload("res://hud.gd").new()
var hero: Node3D
var follow: Node3D
var mode := "title"
var wave := 1
var score := 0
var loot = preload("res://loot.gd").new()
var collection_time := 0.0
var health := 100
var max_health := 100
var walk_speed := 4.86
var jam_delay := 6.0
var regen_elapsed := 0.0
var enemies := []
var shots := []
var sparks := []
var cast_show := []
var clock := 0.0
var delay := 0.0
var remaining := 0
var shield := 0.0
const PROTECTION_TIME = 0.98
var hit_direction := Vector3.ZERO
var down_time := 0.0
var cooldown := 0.0
var jam := 0.0
var shake := 0.0
var aim := NEAR
var walk := 0.0
var rng := RandomNumberGenerator.new()
var sounds := {}
var muted := false
var armory = preload("res://armory.gd").new()
var depot = preload("res://depot.gd").new()
var selection := 1
var boarding := 3.0
const LOT_RIGHT = Vector3(19,0,-5)/sqrt(386.0)
const LOT_NEAR = Vector3(5,0,19)/sqrt(386.0)

func _ready():
	preload("res://block.gd").new().build(self)
	camera.projection = Camera3D.PROJECTION_PERSPECTIVE
	camera.fov = 34.5
	camera.current = true
	add_child(camera)
	hero = art.actor(self,0)
	hero.name = "Granny"
	effects.setup(art)
	add_child(effects)
	$Neighborhood.find_children("*","DirectionalLight3D",false,false)[0].reparent(self)
	effects.street_mist(self)
	follow = art.group(self)
	art.light(follow,Vector3(1.6,3.8,2.4),"ffdca0",1.86,6.6)
	art.light(follow,Vector3(-1.3,2.8,-1.3),"a8cbff",1.94,5.4)
	var layer := CanvasLayer.new()
	add_child(layer)
	layer.add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.game = self
	depot.position = Vector3(100,0,0)
	add_child(depot)
	depot.build()
	if DisplayServer.get_name() != "headless":
		armory.open("user://armory.cfg")
	_audio()
	title()

func title():
	clear_round()
	$Neighborhood.show()
	if district:
		district.street.hide()
	art.equip(hero,armory.current())
	mode = "title"
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var center = TITLE_CENTER
	hero.position = center + RIGHT*1.17 + NEAR*1.03
	hero.rotation.y = 0.24
	hero.scale = Vector3.ONE*1.13
	follow.position = hero.position
	for i in 3:
		var zombie = art.actor(self,[1,3,2][i])
		zombie.position = center + RIGHT*[3.37,2.32,-0.01][i] - NEAR*[0.1,1.71,1.84][i]
		zombie.position.y = ground(zombie.position)
		zombie.rotation.y = [0.013,0.266,0.98][i]
		cast_show.append(zombie)
	camera.h_offset = 0
	camera.v_offset = 0
	fit_camera()

# Hold the lens constant. Pull back on narrow windows to keep the scene in frame.
func frame_camera(focus: Vector3, toward: Vector3, pitch: float, height: float, min_aspect: float):
	var view = get_viewport().get_visible_rect().size
	var span = height * maxf(1.0, min_aspect*view.y/view.x)
	var distance = span / (2.0*tan(deg_to_rad(camera.fov)*0.5))
	var elevation = deg_to_rad(pitch)
	camera.position = focus + (toward*cos(elevation) + Vector3.UP*sin(elevation))*distance
	camera.look_at(focus)

func fit_camera():
	camera.far = 52.0
	if mode == "title":
		frame_camera(TITLE_CENTER+Vector3.UP*1.26,NEAR,27.0,5.92,16.0/9.0)
	else:
		frame_camera(depot.position+Vector3.UP*0.85,LOT_NEAR,35.0,11.6,1.66)

func visit_depot():
	if mode == "won":
		level = mini(level+1,District.LEVELS.size()-1)
	clear_round()
	if district:
		district.street.hide()
	mode = "depot"
	depot.visible = true
	boarding = 3.0
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	hero.position = depot.position + Vector3(-2.5,0,1.4)
	hero.rotation.y = 0.1
	aim = hero.basis.z
	follow.position = hero.position
	camera.h_offset = 0
	camera.v_offset = 0
	fit_camera()
	equip()

func equip():
	art.equip(hero,armory.current())
	hud.prepare_icons()

func depot_step(dt, movement, arrows := Vector2.ZERO):
	clock += dt
	depot.animate(clock)
	fit_camera()
	var motion := Vector3.ZERO
	if mode == "depot":
		face_target(dt,false,false)
		motion = walking_direction(movement, LOT_RIGHT*arrows.x + LOT_NEAR*arrows.y)
	var local = hero.position - depot.position
	local = (local + motion*dt*4.86).clamp(Vector3(-6.3,0,-0.5),Vector3(6.3,0,4.5))
	hero.position = depot.position + local
	follow.position = hero.position
	walk += dt*(12 if motion.length() > 0 else 2.73)
	art.pose(hero,walk,1.0 if motion.length() > 0 else 0.1,0,0)
	if mode != "depot" or local.distance_to(depot.BOARDING) > 1.55:
		boarding = 3.0
		return
	var before = ceili(boarding)
	boarding -= dt
	if boarding <= 0:
		start()
	elif ceili(boarding) < before:
		sound("ready")

func open_shop():
	mode = "shop"
	boarding = 3.0
	selection = armory.current()
	hud.prepare_icons()

func depot_input(code, click, point):
	if mode == "depot":
		if boarding < 3.0:
			return
		if code == KEY_Q or (click and hud.level_arrow(-1).has_point(point)):
			level = posmod(level-1,District.LEVELS.size())
		elif code == KEY_R or (click and hud.level_arrow(1).has_point(point)):
			level = (level+1)%District.LEVELS.size()
		elif code == KEY_F or (click and hud.perks_hit(point)):
			mode = "perks"
			selection = 1
		elif code == KEY_E or (click and hud.shop_hit(point)):
			open_shop()
		elif code in [KEY_ENTER,KEY_KP_ENTER] or (click and hud.board_hit(point)):
			hero.position = depot.position + depot.BOARDING
			depot_step(0.001,Vector2.ZERO)
		return
	var perks = mode == "perks"
	var action = hud.shop_action(point) if click else ""
	if code == KEY_ESCAPE or code == (KEY_F if perks else KEY_E) or action == "exit":
		mode = "depot"
	elif not perks and (code == KEY_R or action == "refill"):
		sound("Ammo" if armory.buy_ammo(selection) else "hurt")
	elif code in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE] or action == "choose":
		if perks:
			var id = armory.PERKS.keys()[selection-1]
			sound("ready" if armory.buy_perk(id) else "hurt")
		elif armory.choose(selection):
			equip()
			sound("ready")
		else:
			sound("hurt")
	elif action.begins_with("item"):
		selection = int(action.trim_prefix("item"))
	elif action.begins_with("slot"):
		use_slot(int(action.trim_prefix("slot")))
	else:
		var columns = 3 if perks else armory.GEAR_COLUMNS
		var offsets = {KEY_LEFT:-1,KEY_A:-1,KEY_RIGHT:1,KEY_D:1,KEY_UP:-columns,KEY_W:-columns,KEY_DOWN:columns,KEY_S:columns}
		var count = armory.PERKS.size() if perks else armory.GEAR.size()
		selection = wrapi(selection+offsets.get(code,0),1,count+1)

func use_slot(index):
	if armory.switch_to(index):
		equip()
		if mode == "shop":
			selection = armory.current()
		armory.save()

func clear_round():
	depot.visible = false
	loot.clear()
	collection_time = 0.0
	effects.clear()
	kick = 0.0
	for n in cast_show:
		n.queue_free()
	cast_show.clear()
	for pool in [enemies,shots,sparks]:
		for item in pool:
			item.node.queue_free()
		pool.clear()
	hero.visible = true
	hero.scale = Vector3.ONE
	down_time = 0.0
	hit_direction = Vector3.ZERO
	art.reset_granny(hero)

func start():
	clear_round()
	$Neighborhood.hide()
	if not district or district.index != level:
		if district:
			district.street.free()
		district = District.new()
		district.build_level(self,level)
	district.street.show()
	district.traffic.reset(district)
	BOUNDS = Vector3(district.extent.x+district.EDGE,0,district.extent.y*2+district.EDGE)
	WAVES = WAVE_SETS[level]
	rng.seed = 111+level
	mode = "play"
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	max_health = armory.perk_value("heart")
	health = max_health
	walk_speed = 4.86 * (1.0+armory.perk_value("shoes")/100.0)
	jam_delay = armory.perk_value("jam")
	regen_elapsed = 0.0
	score = 0
	wave = 1
	equip()
	delay = 1.0
	remaining = WAVES[0]
	jam = 0
	clock = 0
	shield = 0
	shake = 0
	cooldown = 0
	hero.position = Vector3.ZERO
	loot.place_crates(self)
	aim = NEAR
	hero.rotation.y = STREET_YAW
	for pos in [Vector3(-5,0,-1),Vector3(-3.46,0,-3.96),Vector3(5,0,-2.53)]:
		spawn(pos,1)
	follow.position = hero.position
	track(1.0)
	sound("ready")

func _unhandled_input(event):
	var key = event is InputEventKey and event.pressed and not event.echo
	var click = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	if key and event.keycode == KEY_M:
		muted = not muted
	var code = event.keycode if key else KEY_NONE
	if mode == "title" and (key or click) and hud.about_input(code,click,event.position if click else Vector2.ZERO):
		return
	if mode == "play" and collection_time > 0 and code in [KEY_ENTER,KEY_KP_ENTER]:
		finish("won")
		return
	if mode == "play" and health <= 0 and code not in [KEY_ESCAPE,KEY_P]:
		return
	if mode == "play" and event is InputEventMouseButton and event.pressed:
		if event.button_index in [MOUSE_BUTTON_WHEEL_DOWN,MOUSE_BUTTON_WHEEL_UP]:
			var direction = 1.0 if event.button_index == MOUSE_BUTTON_WHEEL_DOWN else -1.0
			var amount = absf(event.factor) if event.factor != 0 else 1.0
			target_view_scale = clampf(target_view_scale + direction*amount*ZOOM_STEP,1.0,MAX_ZOOM_OUT)
			return
	if mode in ["shop","depot","play"] and code >= KEY_1 and code <= KEY_4:
		use_slot(code-KEY_1)
		return
	if mode in ["shop","perks"] or (mode == "depot" and code != KEY_ESCAPE):
		if key or click:
			depot_input(code,click,event.position if click else Vector2.ZERO)
		return
	if key and event.keycode in [KEY_ESCAPE,KEY_P]:
		if mode in ["play","pause"]:
			mode = "pause" if mode == "play" else "play"
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if mode == "pause" else Input.MOUSE_MODE_HIDDEN
		elif mode != "title":
			title()
		return
	if key and event.keycode == KEY_Q and mode == "pause":
		armory.save()
		title()
	elif mode != "play" and ((key and event.keycode in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]) or (click and hud.over_button())):
		if mode == "pause":
			mode = "play"
			Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
		else:
			visit_depot()
	elif mode == "play" and code == KEY_E:
		if not loot.open_nearby(self):
			burst()
	elif mode == "play" and event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
		burst()

func _notification(what):
	if what == NOTIFICATION_WM_CLOSE_REQUEST and mode in ["play","pause"]:
		armory.save()
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT and mode == "play":
		mode = "pause"
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _physics_process(dt):
	if mode == "title":
		clock += dt
		effects.drift(clock)
		art.pose(hero,clock*2.35,0.12,0,0)
		for i in cast_show.size():
			art.pose(cast_show[i],clock*2.46+i*2,0.51,0,0)
		fit_camera()
		return
	var moving = Vector2(
		int(Input.is_physical_key_pressed(KEY_D)) - int(Input.is_physical_key_pressed(KEY_A)),
		int(Input.is_physical_key_pressed(KEY_S)) - int(Input.is_physical_key_pressed(KEY_W)))
	var arrows = Vector2(
		int(Input.is_key_pressed(KEY_RIGHT)) - int(Input.is_key_pressed(KEY_LEFT)),
		int(Input.is_key_pressed(KEY_DOWN)) - int(Input.is_key_pressed(KEY_UP)))
	var auto = Input.is_key_pressed(KEY_SPACE)
	step(dt,moving,auto or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT),auto,arrows)

func face_target(dt: float, auto: bool, shoot_now: bool):
	var direction = Vector3.ZERO
	if auto:
		var best = INF
		for e in enemies:
			if e.rising > 0:
				continue
			var toward = e.node.position-hero.position
			if toward.length_squared() < best:
				best = toward.length_squared()
				direction = toward
	else:
		var mouse = get_viewport().get_mouse_position()
		var ray = camera.project_ray_origin(mouse)
		var height = 0.0 if mode == "depot" else 1.10
		var point = Plane(Vector3.UP,height).intersects_ray(ray,camera.project_ray_normal(mouse))
		if point != null:
			direction = point - hero.position
	direction.y = 0
	var distance = direction.length()
	if distance > 0.055:
		aim = direction.normalized()
	hero.rotation.y = lerp_angle(hero.rotation.y,atan2(aim.x,aim.z),1.0 if shoot_now else minf(1,dt*22))
	return distance if distance > 0.055 else 6.0

func walking_direction(movement: Vector2, screen_motion: Vector3) -> Vector3:
	# The painted model faces local +Z, so her right is local -X.
	var relative = -hero.basis.z * movement.y - hero.basis.x * movement.x
	return (relative + screen_motion).limit_length()

func step(dt: float, movement: Vector2, firing: bool, auto: bool, arrows := Vector2.ZERO):
	if mode in ["shop","depot","perks"]:
		depot_step(dt,movement,arrows)
		return
	if mode != "play":
		return
	clock += dt
	effects.drift(clock)
	shield = maxf(0,shield-dt)
	if health <= 0:
		step_fall(dt)
		return
	regen_elapsed += dt
	if regen_elapsed >= 5.0:
		regen_elapsed -= 5.0
		health = mini(max_health,health+armory.perk_value("regen"))
	cooldown -= dt
	jam = maxf(0,jam-dt)
	shake = maxf(0,shake-dt)
	var shoot_now = firing and cooldown <= 0 and armory.spend_charge()
	var aim_distance = face_target(dt,auto,shoot_now)
	var motion = walking_direction(movement, RIGHT*arrows.x + NEAR*arrows.y)
	district.traffic.step(self,dt,motion*dt*walk_speed)
	hero.position = district.constrain(hero.position + motion*dt*walk_speed)
	hero.position.y = ground(hero.position)
	loot.step(self,dt)
	walk += dt*(12 if motion.length() > 0 else 2.73)
	kick = maxf(0,kick-dt*6.6)
	track(dt)
	var gear = armory.current()
	var item = armory.GEAR[gear]
	var melee = item.has("reach")
	if shoot_now and not melee:
		kick = 1.0
	art.pose(hero,walk,1.0 if motion.length() > 0 else 0.10,kick,0)
	if melee and firing and (shoot_now or armory.ammo_left(gear) > 0):
		art.saw_pose(hero,clock)
	# Pulse the ground marker during protection instead of hiding the animated rig.
	hero.get_node("FootRing").scale = Vector3.ONE*(1.0+0.12*shield*absf(sin(shield*16)))
	var since_hit = PROTECTION_TIME-shield
	if since_hit < art.FLINCH_TIME:
		art.flinch(hero,hit_direction,since_hit)
	if shoot_now:
		if melee:
			sweep(gear,item.reach)
		else:
			effects.shoot(art.muzzle(hero),aim)
			fire(aim,false,aim_distance)
			if gear == 3:
				for side in [-1,1]:
					fire(aim.rotated(Vector3.UP,side*0.22))
			sound("whoosh" if gear == armory.FIZZ else "pop")
		cooldown = item.interval * (1.3 if auto else 1.0)
	update_shots(dt)
	update_enemies(dt)
	update_sparks(dt)
	effects.step(dt)
	if health <= 0:
		for shot in shots:
			shot.node.queue_free()
		shots.clear()
		return
	delay -= dt
	if remaining > 0 and delay <= 0:
		approach()
	if remaining == 0 and enemies.is_empty():
		if wave == WAVES.size():
			# The final bundle must be reachable before the victory overlay.
			if collection_time == 0.0:
				collection_time = 8.0
			else:
				collection_time -= dt
			if collection_time <= 0 or not loot.cash_left():
				finish("won")
		else:
			wave += 1
			armory.save()
			remaining = WAVES[wave-1]
			delay = 2.0
			health = mini(max_health, health+20)
			jam = 0
			sound("ready")

func approach():
	# Rotate alternate approaches around Granny, even on the far side of the loop.
	var count = 1
	if wave >= 3 and remaining % 5 == 0:
		count = wave - 1
	var angle = rng.randf_range(0,TAU)
	for i in mini(count,remaining):
		var spot = hero.position
		for attempt in 8:
			var dir = Vector3.RIGHT.rotated(Vector3.UP,angle+attempt*PI/4)
			spot = district.constrain(hero.position+dir*rng.randf_range(8.1,10.2))
			if spot.distance_to(hero.position) >= 7.3:
				break
		var kind = 1
		if wave >= 3 and remaining%5 == 0:
			kind = 3
		elif wave >= 2 and remaining%3 == 0:
			kind = 2
		spawn(spot,kind)
		angle += 2.4
	delay = (1.54-wave*0.179)*(1.0-0.1*level)

func ground(p):
	if district and mode != "title":
		return district.elevation(Vector2(p.x,p.z))
	return 0.124*smoothstep(3.55,3.91,absf(p.z))

func track(dt):
	follow.position = follow.position.lerp(hero.position,minf(1,dt*10))
	var focus = follow.position*Vector3(1,0,1)+Vector3.UP*0.92
	for tree in district.tall:
		var delta = tree.position-hero.position
		tree.visible = delta.dot(NEAR) < 0 or delta.dot(NEAR)>8 or absf(delta.dot(RIGHT))>2.2
	view_scale = move_toward(view_scale,target_view_scale,dt*0.75)
	var knockout = smoothstep(0,0.88,down_time)
	focus += (hit_direction*1.35 - Vector3.UP*0.48)*knockout
	frame_camera(focus,NEAR,30.0,11.3*lerpf(view_scale,0.6,knockout),1.25)
	# At this pitch the top of the frame sees ground over twice as far as the focus.
	camera.far = maxf(52.0,2.4*camera.position.distance_to(focus))
	camera.h_offset = sin(clock*83)*shake*0.52
	camera.v_offset = cos(clock*63)*shake*0.32

func spawn(pos, kind):
	var zombie = art.actor(self,kind)
	zombie.position = pos
	zombie.position.y = ground(pos)
	var toward = hero.position-pos
	zombie.rotation.y = atan2(toward.x,toward.z)
	zombie.get_node("Body").position.y = -BURIAL_DEPTH
	enemies.append({node=zombie, repath=0.0, waypoint=Vector2.ZERO, kind=kind, hp=LIFE[kind], phase=rng.randf()*6, hit=0.0, chill=0.0, rising=RISE_TIME})
	remaining -= 1

func emerge(e, dt):
	var zombie = e.node
	if e.rising == RISE_TIME:
		effects.breach(zombie.position, zombie.scale.x)
		sound("rumble")
	e.rising = maxf(0, e.rising - dt)
	var progress = 1.0 - e.rising / RISE_TIME
	var pull = sin(PI * progress)
	art.pose(zombie, e.phase + progress * PI, 0, 0, pull)
	# Only lower the rig. The root and its shadow stay at the local street height.
	var body = zombie.get_node("Body")
	body.position.y = -BURIAL_DEPTH * (1.0 - smoothstep(0.06, 0.96, progress))
	body.rotation.z = 0.13 * sin(TAU * progress) * pull

func update_enemies(dt):
	for e in enemies:
		if e.rising > 0:
			emerge(e, dt)
			continue
		var z = e.node
		var d = hero.position-z.position
		d.y = 0
		var v = district.chase(e,hero.position,dt)
		z.rotation.y = atan2(v.x,v.z)
		e.hit = maxf(0,e.hit-dt)
		z.get_node("Body").scale = Vector3(1+e.hit,1-e.hit,1+e.hit)
		e.chill = maxf(0,e.chill-dt)
		var pace = (0.4 if e.chill > 0 else 1.0)*(1.0+level*0.085)
		# Close long off-screen gaps so a straggler can't stall the wave across town.
		pace *= 1.0+smoothstep(11.0,17.0,d.length())*3.1
		e.phase += dt*PACE[e.kind]*5.85*pace
		var reach = 1.0-smoothstep(0.84,1.92,d.length())
		art.pose(z,e.phase,0.92,0,reach*(0.62+0.38*sin(e.phase*1.5)))
		var move = v * pace * (PACE[e.kind]+wave*0.127) * (1 if e.hit == 0 else -1.7)
		for other in enemies:
			if e.node == other.node or other.rising > 0:
				continue
			var sep = z.position - other.node.position
			if sep.length_squared() < 1.21:
				move += sep.normalized()*(1.1-sep.length())*5
		if d.length() < (1.01 if e.kind == 3 else 0.84) and shield <= 0:
			health = maxi(0,health-(27 if e.kind == 3 else 16))
			hit_direction = v if not v.is_zero_approx() else -hero.basis.z
			shield = PROTECTION_TIME
			shake = 0.305
			move -= v*35
			spray(hero.position+Vector3.UP,"+ff3136",9)
			sound("hurt")
		z.position = district.constrain(z.position + move*dt)
		z.position.y = ground(z.position)

func sweep(gear, reach):
	sound("buzz")
	var hit = district.traffic.first_hit(hero.position+Vector3.UP,hero.position+Vector3.UP+aim*reach)
	if hit:
		district.traffic.hit(self,hit.gate,1)
	# A defeat removes its target from enemies during damage().
	for e in enemies.duplicate():
		if e.rising > 0:
			continue
		var delta = e.node.position-hero.position
		delta.y = 0
		if delta.length_squared() > reach*reach:
			continue
		var direction = delta.normalized() if not delta.is_zero_approx() else aim
		if aim.dot(direction) >= 0.6:
			spray(hero.position+Vector3.UP*1.16+delta*0.72,"+ffbc35",5)
			damage(e,direction,1,gear)
			shake = maxf(shake,0.07)

func fire(dir, radial := false, aim_distance := 6.0):
	# Keep the point-blank hit path independent from the longer animated prop.
	var origin = hero.position+Vector3.UP*1.07+dir*0.52
	var ball = art.group(self,origin)
	var id = 1 if radial else armory.current()
	if id == armory.MELON:
		var target = district.constrain(hero.position+dir*minf(aim_distance,10.0))
		target.y = ground(target)
		var marker = art.hoop(ball,target-origin+Vector3.UP*0.04,0.63,0.025,"+a5ff4d")
		shots.append({node=ball, gear=id, start=art.muzzle(hero), target=target, direction=dir,
			model=effects.melon(ball), marker=marker, age=0.0})
		return
	if id == armory.FIZZ:
		var model = effects.fizz(ball,dir)
		shots.append({node=ball, gear=id, direction=dir, model=model, offset=art.muzzle(hero)-origin,
			remaining=12.0, smoke=0.0})
		return
	var tint = "+" + armory.GEAR[id].tint
	var width = 0.2 if id == 5 else 0.084
	var trail = art.ball(ball,Vector3.ZERO,Vector3(width,width,0.56),tint)
	trail.rotation.y = atan2(dir.x,dir.z)
	var offset = Vector3.ZERO if radial else art.muzzle(hero)-origin
	shots.append({node=ball, velocity=dir*17.0, life=0.95, trail=trail, offset=offset, gear=id, struck=[]})

func burst():
	if jam > 0:
		return
	jam = jam_delay
	shake = 0.156
	effects.wave(hero.position)
	sound("boom")
	# Keep the original burst pattern fixed in world space, independent of the camera.
	for i in 24:
		var angle = i*TAU/24 - PI/6
		fire(Vector3(cos(angle),0,sin(angle)),true)
	for e in enemies:
		if e.rising <= 0 and hero.position.distance_to(e.node.position)<3.8:
			e.hit = 0.37
	sound("ready")
	spray(hero.position+Vector3.UP,"+ffac33",21)

func damage(e, direction, amount, gear):
	e.hp -= amount
	e.hit = 0.128
	if gear == 2:
		e.chill = 2.0
	effects.impact(e.node.position,direction,e.hp <= 0)
	sound("splat")
	if e.hp > 0:
		spray(e.node.position+Vector3.UP,"+"+armory.GEAR[gear].tint,7 if gear == 2 else 4)
		return
	if e.kind == 3:
		effects.detonate(e.node.position,1.96)
		shake = maxf(shake,0.19)
		sound("boom")
	var reward = [0,10,15,35][e.kind]
	loot.drop(self,e.node.position,reward)
	score += reward*10
	spray(e.node.position+Vector3.UP,"+ff993e",12)
	effects.fall(e.node,direction)
	enemies.erase(e)
	sound("clear")

func explode(id, center, direction):
	var item = armory.GEAR[id]
	district.traffic.blast(self,center,item.radius)
	if id == 5:
		effects.detonate(center,1.45)
	else:
		effects.soda_burst(center,item.radius,item.tint)
	sound("boom")
	shake = maxf(shake,0.11 if id == 5 else 0.23)
	for e in enemies.duplicate():
		var delta = e.node.position-center
		if e.rising > 0 or delta.length() >= item.radius:
			continue
		delta.y = 0
		var outward = direction if id == 5 or delta.is_zero_approx() else delta.normalized()
		damage(e,outward,item.power,id)

func advance_melon(shot, dt):
	var previous = shot.age
	shot.age += dt
	if previous < 0.48 and shot.age >= 0.48:
		sound("bounce")
	var bouncing = shot.age >= 0.48
	var t = minf(1.0,(shot.age-0.48)/0.24) if bouncing else shot.age/0.48
	var travel = lerpf(0.82,1.0,t) if bouncing else t*0.82
	var pos = shot.start.lerp(shot.target,travel)
	var arc = (0.53 if bouncing else 1.72)*4*t*(1-t)
	pos.y = ground(pos)+0.25+arc
	if not bouncing:
		pos.y += (shot.start.y-ground(shot.start)-0.25)*(1-t)
	shot.node.position = pos
	shot.model.rotation.x = shot.age*14.0
	shot.marker.position = shot.target-pos+Vector3.UP*0.04
	shot.marker.scale = Vector3.ONE*(1.0+0.18*sin(shot.age*24.0))
	if shot.age < 0.72:
		return false
	explode(shot.gear,shot.target,shot.direction)
	return true

func advance_fizz(shot, dt):
	var distance = minf(shot.remaining,dt*14.0)
	var hit = null
	# Check the entire frame's travel so a slow frame can't skip a zombie.
	for e in enemies:
		if e.rising > 0:
			continue
		var delta = e.node.position-shot.node.position
		delta.y = 0
		var along = delta.dot(shot.direction)
		var radius = 0.56*e.node.scale.x
		var gap = radius*radius-(delta-shot.direction*along).length_squared()
		if gap < 0:
			continue
		var half_span = sqrt(gap)
		if along+half_span >= 0 and along-half_span <= distance:
			distance = maxf(0,along-half_span)
			hit = e
	var barrier = district.traffic.projectile_hit(shot.node.position,shot.node.position+shot.direction*distance)
	if barrier:
		explode(shot.gear,barrier.point,shot.direction)
		return true
	shot.node.position += shot.direction*distance
	shot.remaining -= distance
	shot.model.position = shot.offset*smoothstep(10.0,12.0,shot.remaining)
	if hit != null or shot.remaining <= 0:
		var center = hit.node.position if hit != null else shot.node.position
		center.y = ground(center)
		explode(shot.gear,center,shot.direction)
		return true
	shot.smoke -= dt
	if shot.smoke <= 0:
		effects.fizz_trail(shot.model.global_position-shot.direction*0.52,shot.direction)
		shot.smoke = 0.035
	return false

func update_shots(dt):
	for shot in shots.duplicate():
		if shot.gear in [armory.MELON,armory.FIZZ]:
			var done = advance_melon(shot,dt) if shot.gear == armory.MELON else advance_fizz(shot,dt)
			if done:
				shot.node.queue_free()
				shots.erase(shot)
			continue
		var barrier = district.traffic.projectile_hit(shot.node.position,shot.node.position+shot.velocity*dt)
		if barrier:
			if shot.gear == 5:
				explode(shot.gear,barrier.point,shot.velocity.normalized())
			elif barrier.has("drum"):
				district.traffic.oil.detonate(self,barrier.drum)
			else:
				district.traffic.hit(self,barrier.gate,1)
			shot.node.queue_free()
			shots.erase(shot)
			continue
		shot.node.position += shot.velocity*dt
		shot.life -= dt
		shot.trail.position = shot.offset * smoothstep(0.75,0.95,shot.life)
		# A piercing bolt may remove a target and keep going in the same step.
		var targets = enemies.duplicate() if shot.gear == 6 else enemies
		for e in targets:
			if e.rising > 0 or e.node.get_instance_id() in shot.struck:
				continue
			var diff = shot.node.position-e.node.position
			diff.y = 0
			if diff.length() > 0.56*e.node.scale.x:
				continue
			var direction = shot.velocity.normalized()
			if shot.gear == 5:
				explode(shot.gear,e.node.position,direction)
			else:
				if shot.gear == 6:
					shot.struck.append(e.node.get_instance_id())
				damage(e,direction,1,shot.gear)
				if shot.gear == 6:
					continue
			shot.life = 0
			break
		if shot.life <= 0:
			shot.node.queue_free()
			shots.erase(shot)

func spray(pos,tint,count):
	for i in count:
		var piece = art.ball(self,pos,Vector3(0.49,1.71,0.49)*rng.randf_range(0.054,0.157),tint)
		var vel = Vector3(rng.randf_range(-3,3),rng.randf_range(1,5),rng.randf_range(-3,3))
		sparks.append({node=piece, velocity=vel, life=rng.randf_range(0.22,0.56)})

func update_sparks(dt):
	for bit in sparks.duplicate():
		bit.node.position += bit.velocity*dt
		bit.velocity.y -= 15*dt
		bit.node.rotation += Vector3(6,5,4)*dt
		bit.node.scale *= exp(-dt*3)
		bit.life -= dt
		if bit.life < 0:
			bit.node.queue_free()
			sparks.erase(bit)

# Stay in the normal pause/resume flow, but stop combat until the pose settles.
func step_fall(dt):
	var previous = down_time
	down_time += dt
	shake = maxf(0,shake-dt)
	art.fall_back(hero,hit_direction,down_time)
	if previous < art.LAND_TIME and down_time >= art.LAND_TIME:
		shake = 0.16
		sound("rumble")
		effects.landing(hero.position+hit_direction*1.35)
	update_sparks(dt)
	effects.step(dt)
	track(dt)
	if down_time >= art.DOWN_TIME:
		finish("lost")

func finish(result):
	armory.save()
	mode = result
	hero.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	sound("fanfare" if result == "won" else "lost")

func _audio():
	if DisplayServer.get_name() == "headless":
		return
	var notes = {"pop":[730,-520,0.116],"hurt":[164,-99,0.31],"ready":[335,498,0.32],"clear":[300,290,0.143],"lost":[349,-275,0.85],"fanfare":[493,625,0.83]}
	notes["Cash"] = [870,700,0.14]
	notes["Medkit"] = [420,550,0.26]
	notes["Jam"] = [540,860,0.19]
	notes["Ammo"] = [360,960,0.23]
	notes["unbox"] = [475,870,0.47]
	notes["rumble"] = [98,-62,0.27]
	notes["boom"] = [125,-98,0.68]
	notes["splat"] = [225,-165,0.15]
	notes["buzz"] = [102,44,0.21]
	notes["bounce"] = [265,340,0.12]
	notes["whoosh"] = [510,-434,0.29]
	var noise = RandomNumberGenerator.new()
	noise.seed = 803
	for cue in notes:
		var spec = notes[cue]
		var clip := AudioStreamWAV.new()
		clip.format = AudioStreamWAV.FORMAT_16_BITS
		clip.mix_rate = 22050
		var data := PackedByteArray()
		var length = int(clip.mix_rate*spec[2])
		data.resize(length*2)
		var phase = 0.0
		var filtered = 0.0
		for i in length:
			var t = float(i)/length
			var f = spec[0]+spec[1]*t
			if cue == "boom":
				f = 34.0 + 108.0 * exp(-t*14)
			elif spec[2]>0.31:
				f = spec[0]*pow(2,roundf(t*3)*0.25*sign(spec[1]))
			phase += TAU*f/clip.mix_rate
			var sample = sin(phase)+0.32*sin(phase*2)
			if cue == "buzz":
				sample = 0.7*sin(phase)+0.42*sin(phase*3)+0.2*sin(phase*7+sin(phase*0.4))
			if cue == "whoosh":
				filtered = lerpf(filtered,noise.randf_range(-1,1),0.23)
				sample = 0.35*sample+filtered*2.7
			if cue == "boom" or cue == "splat":
				var boom = cue == "boom"
				filtered = lerpf(filtered,noise.randf_range(-1,1),0.09 if boom else 0.47)
				sample = (sample*(1.9 if boom else 0.38)+filtered*3.1)*exp(-t*3)
			data.encode_s16(i*2,clampi(int(sample*(1-t)*minf(t*60,1)*6600),-32768,32767))
		clip.data = data
		var player := AudioStreamPlayer.new()
		player.stream = clip
		player.max_polyphony = 1 if cue == "rumble" else 3
		add_child(player)
		sounds[cue] = player

func sound(cue):
	if not muted and sounds.has(cue):
		sounds[cue].play()
