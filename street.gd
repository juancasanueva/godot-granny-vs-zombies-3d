extends Node3D

const STREET_YAW = deg_to_rad(40.0)
const RIGHT = Vector3(cos(STREET_YAW),0,-sin(STREET_YAW))
const NEAR = Vector3(sin(STREET_YAW),0,cos(STREET_YAW))
const TITLE_CENTER = Vector3(0,0,-2.36)
const TITLE_CAST = [1,3,2]
const ZOOM_STEP = 0.05
const MAX_ZOOM_OUT = 1.25
const District = preload("res://district.gd")
# Each district ends with a smaller escort and a solo boss.
const WAVE_SETS = [
	[7,11,15,20,11],
	[9,14,19,24,27,15],
	[12,17,23,29,32,35,17],
	[14,20,26,32,35,38,41,22],
	[16,22,29,35,38,41,44,47,25],
	[18,25,31,37,41,45,48,51,54,28],
	[20,27,34,40,44,48,51,54,57,60,31],
	[22,29,36,42,46,50,53,56,59,62,65,34],
]
var level := 0
var neighborhood = preload("res://block.gd").new()
var district
var WAVES = WAVE_SETS[0]
var survival
var endless = preload("res://endless.gd").new()
var themes = preload("res://wave_themes.gd").new()
var career = preload("res://career.gd").new()
var progress_store = preload("res://progress.gd").new()
var mission = preload("res://missions.gd").new()
var weather = preload("res://weather.gd").new()
var haptics = preload("res://haptics.gd").new()
const WeaponSounds = preload("res://weapon_sounds.gd")
var mix = preload("res://game_audio.gd").new()
var settings = preload("res://settings.gd").new()
const GARDENER = 4
const BIG_JOE = 5
const UNDERTAKER = 6
const SPITTER = 7
const DISCO = 8
const EXPLODER = 9
const ARMORED = 10
const DOG = preload("res://cast.gd").DOG
const GOLDEN = 12
const FOREMAN = 13
const CLOWN = 14
const SCREAMER = 15
const BURROWER = 16
const MEDIC = 17
const MIME = 18
const RINGMASTER = 19
const CONDUCTOR = 20
const Cast = preload("res://cast.gd")
const FIREFIGHTER = Cast.FIREFIGHTER
const SPIDER = Cast.SPIDER
const MAGICIAN = Cast.MAGICIAN
const THIEF = Cast.THIEF
const NECROMANCER = Cast.NECROMANCER
const SURFER = Cast.SURFER
const LIFEGUARD = Cast.LIFEGUARD
const CAPTAIN = Cast.CAPTAIN
const SECURITY_GUARD = Cast.SECURITY_GUARD
const SHOPAHOLIC = Cast.SHOPAHOLIC
const MASCOT = Cast.MASCOT
const MALL_CREW = [SECURITY_GUARD,SHOPAHOLIC,MASCOT]
var mall_crew = preload("res://mall_crew.gd").new()
var beach_crew = preload("res://beach_crew.gd").new()
# Keyed by remaining slots, including the longer campaigns' extra spawns.
const NIGHT_SLOTS = {
	2: {5: SPIDER},
	3: {12: FIREFIGHTER, 1: THIEF, 27: SPIDER},
	4: {18: NECROMANCER, 12: MAGICIAN, 21: FIREFIGHTER, 24: THIEF, 27: SPIDER},
}
var night = preload("res://night_shift.gd").new()
const CHARGERS = [BIG_JOE,RINGMASTER,CONDUCTOR]
const MimeWall = preload("res://mime_wall.gd")
var troupe = preload("res://troupe.gd").new()
const CRACK_WIDTH = 1.16
const BLAST_RADIUS = 2.85
const GOLD_TIME = 14.0
const BOSSES = [GARDENER,BIG_JOE,UNDERTAKER,FOREMAN,RINGMASTER,CONDUCTOR,CAPTAIN,MASCOT]
const PACE = [0.0, 1.02, 2.0, 0.82, 0.94, 1.05, 0.91, 1.0, 1.13, 1.1, 0.82, 3.04, 2.42, 0.98, 1.54, 1.03, 1.12, 0.97, 1.09, 1.16, 1.2, 1.01, 3.55, 1.34, 2.52, 0.88, 2.25, 1.3, 1.12, 1.24, 1.89, 1.08]
const LIFE = [0, 3, 2, 7, 33, 41, 51, 3, 3, 3, 3, 2, 3, 61, 3, 3, 4, 4, 3, 73, 85, 5, 2, 3, 3, 4, 4, 6, 98, 4, 4, 112]
const CONTACT_RANGE = [0, 0.84, 0.84, 1.01, 1.46, 1.29, 1.23, 0.84, 0.84, 0.88, 0.94, 0.83, 0, 1.41, 0.82, 0.84, 0.87, 0.84, 0.84, 1.38, 1.42, 0.94, 0.85, 0.84, 0.9, 0.9, 0.9, 0.94, 1.46, 0.94, 0.9, 1.4]
const CONTACT_DAMAGE = [0, 16, 16, 27, 32, 34, 36, 12, 16, 22, 18, 12, 0, 38, 12, 12, 18, 12, 14, 40, 42, 18, 11, 14, 0, 14, 14, 19, 42, 18, 15, 44]
const BOUNTY = [0, 10, 15, 35, 150, 200, 250, 20, 20, 25, 30, 15, 100, 300, 20, 25, 30, 30, 25, 350, 400, 30, 15, 30, 20, 35, 25, 35, 450, 35, 30, 500]
const SPIT_RADIUS = 1.08
const SPIT_WINDUP = 0.44
const SPIT_FLIGHT = 0.72
const DISCO_RADIUS = 4.8
const TOLL_TIME = 1.12
const HAUNT_RADIUS = 1.62
const REV_TIME = 1.0
const WINDUP = 1.12
var BOUNDS: Vector3
const RISE_TIME = 0.78
const BURIAL_DEPTH = 2.96

var art = preload("res://cast.gd").new()
var effects = preload("res://street_fx.gd").new()
var footsteps = preload("res://footsteps.gd").new()
var kick := 0.0
var camera := Camera3D.new()
var view_scale := MAX_ZOOM_OUT
var target_view_scale := MAX_ZOOM_OUT
var hud = preload("res://hud.gd").new()
var touch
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
var closing := false
var armory = preload("res://armory.gd").new()
var depot = preload("res://depot.gd").new()
var stations = preload("res://stations.gd").new()
var companions = preload("res://companion_menu.gd").new()
var sidekick = preload("res://companion_run.gd").new()
var selection := 1
var boarding := 3.0
const LOT_RIGHT = Vector3(19,0,-2)/sqrt(365.0)
const LOT_NEAR = Vector3(2,0,19)/sqrt(365.0)

func _ready():
	if get_parent() == get_tree().root:
		get_tree().auto_accept_quit = false
	neighborhood.build(self)
	camera.projection = Camera3D.PROJECTION_PERSPECTIVE
	camera.fov = 34.5
	camera.current = true
	add_child(camera)
	hero = art.actor(self,0)
	hero.name = "Granny"
	effects.setup(art)
	add_child(effects)
	var moon = $Neighborhood.find_children("*","DirectionalLight3D",false,false)[0]
	moon.reparent(self)
	weather.setup(moon,camera)
	follow = art.group(self)
	art.light(follow,Vector3(1.6,3.8,2.4),"ffdca0",1.86,6.6)
	art.light(follow,Vector3(-1.3,2.8,-1.3),"a8cbff",1.94,5.4)
	var layer := CanvasLayer.new()
	add_child(layer)
	layer.add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.game = self
	if OS.has_feature("ios") or "--touch-preview" in OS.get_cmdline_user_args():
		touch = preload("res://mobile/touch_hud.gd").new()
		touch.sync(self)
	depot.position = Vector3(100,0,0)
	add_child(depot)
	depot.build()
	stations.build(depot)
	if DisplayServer.get_name() != "headless":
		progress_store.open(self,"user://")
		weather.setup_audio(self)
		mix.setup(self)
	_audio()
	haptics.setup(self)
	settings.ground_indicators_changed.connect(_show_ground_indicators)
	settings.silhouette_changed.connect(art.show_silhouette)
	settings.setup(self)
	title()

func title():
	endless.active = false
	clear_round()
	$Neighborhood.show()
	if district:
		district.street.hide()
	art.equip(hero,armory.current())
	mode = "title"
	# Start the rain build-up immediately instead of waiting for a gameplay lull.
	weather.elapsed = 0.0
	mix.groan_delay = 1.6
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var center = TITLE_CENTER
	hero.position = center + RIGHT*1.17 + NEAR*1.03
	hero.rotation.y = 0.24
	hero.scale = Vector3.ONE*1.13
	follow.position = hero.position
	for i in TITLE_CAST.size():
		var zombie = art.actor(self,TITLE_CAST[i])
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
		frame_camera(depot.position+Vector3.UP*0.85,LOT_NEAR,35.0,12.6,1.74)

func visit_depot():
	if mode == "won":
		level = mini(level+1,District.LEVELS.size()-1)
	clear_round()
	if district:
		district.street.hide()
	mode = "depot"
	depot.visible = true
	stations.refresh(self)
	boarding = 3.0
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	hero.position = depot.position + Vector3(-2.5,0,1.4)
	companions.join_depot(self)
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

func apply_finish(id):
	var prop = hero.get_node("Body/Chest/Grip").get_node(NodePath(art.PROPS[id-1]))
	var bounds = prop.mesh.get_aabb()
	var finish = ShaderMaterial.new()
	finish.shader = preload("res://finish.gdshader")
	finish.set_shader_parameter("enamel",Color(armory.FINISHES[armory.tier(id)-1].tint))
	finish.set_shader_parameter("tier",armory.tier(id))
	finish.set_shader_parameter("span",Vector2(bounds.position.z,bounds.size.z))
	prop.material_overlay = finish
	hud.refresh_finish(id,finish)

func depot_step(dt, movement, arrows := Vector2.ZERO):
	clock += dt
	depot.animate(clock)
	if companions.is_open:
		companions.step(self,dt)
		return
	if stations.current >= 0:
		stations.focus(self)
		return
	fit_camera()
	var motion := Vector3.ZERO
	if mode == "depot":
		var screen_motion = LOT_RIGHT*arrows.x + LOT_NEAR*arrows.y
		face_target(dt,false,false,screen_motion)
		motion = walking_direction(movement,screen_motion)
	var local = hero.position - depot.position
	local = (local + motion*dt*4.86).clamp(Vector3(-6.3,0,-0.5),Vector3(6.3,0,4.5))
	hero.position = depot.position + local
	companions.step(self,dt)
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
		if code == KEY_ESCAPE or (click and hud.depot_back().has_point(point)):
			title()
			return
		if boarding < 3.0:
			return
		if code == KEY_C or (click and hud.companions_button().has_point(point)):
			companions.open(self)
			return
		if stations.interact(self,code,click,point):
			return
		if code == KEY_Q or (click and hud.level_arrow(-1).has_point(point)):
			level = posmod(level-1,District.LEVELS.size())
		elif code == KEY_R or (click and hud.level_arrow(1).has_point(point)):
			level = (level+1)%District.LEVELS.size()
		elif not endless.active and (code == KEY_TAB or (click and hud.mission_button().has_point(point))):
			stations.displays.select_mission((mission.choice+1)%mission.TITLES.size(),mission,career,false)
			sound("ready")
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
	elif not perks and (code == KEY_U or action == "upgrade"):
		if armory.buy_upgrade(selection):
			apply_finish(selection)
			sound("ready")
		else:
			sound("hurt")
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
	if touch:
		touch.reset()
	night.clear()
	companions.clear()
	sidekick.clear()
	stations.close(self)
	stations.vending.clear()
	mission.clear()
	weather.reset(neighborhood if mode == "title" else district)
	neighborhood.foliage.reset()
	if district:
		district.foliage.reset()
	mix.reset()
	depot.visible = false
	loot.clear()
	collection_time = 0.0
	footsteps.clear()
	if district:
		district.marks.clear()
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
	_show_ground_indicators(settings.values.ground_indicators)

func _show_ground_indicators(enabled: bool):
	hero.get_node("FootRing").visible = enabled and down_time == 0.0
	for item in loot.items:
		item.ring.visible = enabled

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
	district.interiors.reset(district)
	if district.mall:
		district.mall.step(0.0,settings.values.flashes)
	BOUNDS = Vector3(district.extent.x+district.EDGE,0,district.extent.y*2+district.EDGE)
	WAVES = WAVE_SETS[level]
	if endless.active:
		endless.begin(level)
		rng.randomize()
	else:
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
	remaining = wave_size()
	jam = 0
	clock = 0
	shield = 0
	shake = 0
	cooldown = 0
	hero.position = Vector3.ZERO
	loot.place_crates(self)
	career.begin()
	stations.vending.begin(armory)
	mission.begin(self)
	aim = NEAR
	hero.rotation.y = STREET_YAW
	var roster = armory.companions
	sidekick.begin(self,roster.active,roster.tiers[roster.active],roster.tint(roster.active),companions.art)
	for pos in [Vector3(-5,0,-1),Vector3(-3.46,0,-3.96),Vector3(5,0,-2.53)]:
		spawn(pos,1)
	follow.position = hero.position
	track(1.0)
	sound("ready")
	mix.say("start")

func _enter_survival():
	clear_round()
	$Neighborhood.hide()
	endless.active = false
	mode = "survival"
	survival = preload("res://survival/journey.gd").new()
	add_child(survival)
	survival.setup(self)

func _unhandled_input(event):
	if survival:
		get_viewport().set_input_as_handled()
		survival.event(event)
		return
	if not touch:
		_dispatch(event)
		return
	# Ignore emulated mouse events. Translate menu touches locally, never
	# back into Input where a click could also trigger a desktop binding.
	get_viewport().set_input_as_handled()
	if not (event is InputEventScreenTouch or event is InputEventScreenDrag):
		return
	touch.sync(self)
	var action = touch.handle(event)
	if mode == "play":
		if action == "pause":
			_set_pause(true)
		elif action.begins_with("slot"):
			use_slot(int(action.trim_prefix("slot"))-1)
		elif action == "interact":
			_interact(false)
		elif action == "burst":
			burst()
		elif collection_time > 0 and event is InputEventScreenTouch:
			if event.pressed and not event.canceled and hud.finish_rect().has_point(event.position):
				finish("won")
	elif action == "interact":
		var target = touch.depot_action(self)
		if not target.is_empty():
			depot_input(target.key,false,event.position)
	elif action.is_empty():
		var pointer = touch.menu_pointer(event)
		if pointer:
			_dispatch(pointer)
			# Touch cannot supply keyboard remaps or bind an emulated click.
			hud.menu.capture = false
	# A modal may have opened without changing the underlying depot mode.
	touch.sync(self)

func _dispatch(event):
	var key = event is InputEventKey and event.pressed and not event.echo
	var click = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	var code = event.keycode if key else KEY_NONE
	if hud.menu.handle(self,event,code,click):
		return
	# Menu shortcuts take precedence over gameplay remaps.
	if mode in ["pause","lost","won"]:
		var back_clicked = click and hud.back_to_title_button().has_point(event.position)
		if back_clicked or (mode == "pause" and code == KEY_Q):
			if mode == "pause":
				checkpoint()
			title()
			return
	var binds = settings.bindings
	var toggle_sound = binds.matches("mute",event) if mode == "play" else code == KEY_M
	if toggle_sound:
		muted = not muted
		mix.mute(muted,mode == "pause")
		if muted:
			weather.silence()
			for player in sounds.values():
				player.stop()
		return
	var in_run = not touch and mode in ["play","pause"]
	var pause = code == KEY_ESCAPE or (binds.matches("pause",event) if in_run else code == KEY_P)
	if mode == "depot" and companions.is_open:
		if key or click:
			companions.handle(self,code,click,event.position if click else Vector2.ZERO)
		return
	if mode == "depot" and stations.current >= 0:
		if key or click:
			stations.handle(self,code,click,event.position if click else Vector2.ZERO)
		return
	if mode == "title" and not hud.about_open and not hud.book.is_open:
		if hud.career_open:
			if code in [KEY_ESCAPE,KEY_C,KEY_ENTER,KEY_KP_ENTER] or (click and hud.career_back().has_point(event.position)):
				hud.career_view.select(hud,0)
				hud.career_open = false
			else:
				hud.career_view.handle(hud,event,code,click)
			return
		if code == KEY_C or (click and hud.career_button().has_point(event.position)):
			hud.career_open = true
			return
	if mode == "title" and not hud.about_open and hud.book.handle(hud,event,code,click):
		return
	if mode == "title" and (key or click) and hud.about_input(code,click,event.position if click else Vector2.ZERO):
		return
	if mode == "title" and (code == KEY_S or (click and hud.survival_button().has_point(event.position))):
		_enter_survival()
		return
	if mode == "title" and (code == KEY_E or (click and hud.endless_button().has_point(event.position))):
		endless.active = true
		visit_depot()
		return
	if mode == "play" and collection_time > 0 and code in [KEY_ENTER,KEY_KP_ENTER]:
		finish("won")
		return
	if mode == "play" and health <= 0 and not pause:
		return
	if mode == "play" and event is InputEventMouseButton and event.pressed:
		if event.button_index in [MOUSE_BUTTON_WHEEL_DOWN,MOUSE_BUTTON_WHEEL_UP]:
			var direction = 1.0 if event.button_index == MOUSE_BUTTON_WHEEL_DOWN else -1.0
			var amount = absf(event.factor) if event.factor != 0 else 1.0
			target_view_scale = clampf(target_view_scale + direction*amount*ZOOM_STEP,1.0,MAX_ZOOM_OUT)
			return
	if mode == "play" and (key or event is InputEventMouseButton):
		for i in 4:
			if binds.matches("slot%d" % (i+1),event):
				use_slot(i)
				return
	if mode in ["shop","depot"] and code >= KEY_1 and code <= KEY_4:
		use_slot(code-KEY_1)
		return
	if mode in ["shop","perks","depot"]:
		if key or click:
			depot_input(code,click,event.position if click else Vector2.ZERO)
		return
	if pause:
		if mode in ["play","pause"]:
			_set_pause(mode == "play")
		elif mode != "title":
			title()
		return
	var confirm = code in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE] or (click and hud.action_rect().has_point(event.position))
	if mode != "play" and confirm:
		if mode == "pause":
			_set_pause(false)
		else:
			visit_depot()
	elif mode == "play" and binds.matches("interact",event):
		_interact(true)
	elif mode == "play" and binds.matches("burst",event):
		burst()

func _interact(fallback_burst):
	if not loot.open_nearby(self) and not district.interiors.interact(self) and fallback_burst:
		burst()

func _set_pause(paused):
	if touch:
		touch.reset()
	mode = "pause" if paused else "play"
	weather.pause(paused)
	mix.pause(paused)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if paused else Input.MOUSE_MODE_HIDDEN

func _notification(what):
	if closing:
		return
	var background = touch and what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_APPLICATION_PAUSED]
	if survival and what in [NOTIFICATION_WM_WINDOW_FOCUS_OUT,NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_APPLICATION_PAUSED]:
		survival.interrupt(what==NOTIFICATION_APPLICATION_PAUSED)
		return
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT or background:
		if touch:
			touch.interrupt(hud)
		else:
			hud.menu.data.stop()
		if mode == "play":
			_set_pause(true)
	# A suspended app can be ended without a close request.
	if what == NOTIFICATION_APPLICATION_PAUSED and mode in ["play","pause"]:
		checkpoint()
	if what == NOTIFICATION_WM_CLOSE_REQUEST and get_parent() == get_tree().root:
		_shutdown()

func _shutdown():
	closing = true
	if hud.menu.is_open:
		settings.save()
	set_physics_process(false)
	set_process_unhandled_input(false)
	if mode in ["play","pause"]:
		checkpoint()
	for player in find_children("*","AudioStreamPlayer",false,false):
		player.stop()
	# stop() queues work for the mixer. Keep the tree alive for the final
	# buffers, even when the game was paused or the close came mid-frame.
	var tree = get_tree()
	var buffer = AudioServer.get_time_since_last_mix() + AudioServer.get_time_to_next_mix()
	await tree.process_frame
	await tree.create_timer(clampf(3.0*buffer,0.10,0.35),true,false,true).timeout
	tree.quit()

func _physics_process(dt):
	if survival:
		survival.tick(dt)
		return
	if mode == "title":
		weather.step(dt,neighborhood,muted,true)
		neighborhood.foliage.step(dt,hero.position,weather.intensity)
		mix.update(self,dt)
		if not weather.thunder or not weather.thunder.playing:
			mix.title_groan(TITLE_CAST)
		clock += dt
		art.pose(hero,clock*2.35,0.12,0,0)
		for i in cast_show.size():
			art.pose(cast_show[i],clock*2.46+i*2,0.51,0,0)
		fit_camera()
		return
	if touch:
		touch.sync(self)
		var manual = touch.aim != Vector2.ZERO
		step(dt,Vector2.ZERO,manual or touch.assisted,touch.assisted and not manual,touch.arrows)
		return
	var binds = settings.bindings
	var moving = binds.movement() if mode == "play" else Vector2(
		int(Input.is_physical_key_pressed(KEY_D)) - int(Input.is_physical_key_pressed(KEY_A)),
		int(Input.is_physical_key_pressed(KEY_S)) - int(Input.is_physical_key_pressed(KEY_W)))
	var arrows = Vector2(
		int(Input.is_key_pressed(KEY_RIGHT)) - int(Input.is_key_pressed(KEY_LEFT)),
		int(Input.is_key_pressed(KEY_DOWN)) - int(Input.is_key_pressed(KEY_UP)))
	var auto = binds.held("auto")
	step(dt,moving,auto or binds.held("attack"),auto,arrows)

func face_target(dt: float, auto: bool, shoot_now: bool, screen_motion := Vector3.ZERO):
	var direction = Vector3.ZERO
	if auto:
		var best = INF
		for e in enemies:
			if e.rising > 0:
				continue
			var toward = e.node.position-hero.position
			if toward.length_squared() < best and not district.interiors.blocked(hero.position,e.node.position):
				best = toward.length_squared()
				direction = toward
	elif touch and touch.aim != Vector2.ZERO:
		# The stick specifies a direction, not a cursor distance. Keep the default throw range.
		direction = (RIGHT*touch.aim.x + NEAR*touch.aim.y).normalized()*6.0
	elif touch:
		direction = screen_motion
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
	mix.update(self,dt)
	if mode in ["shop","depot","perks"]:
		depot_step(dt,movement,arrows)
		return
	if mode != "play":
		return
	clock += dt
	shield = maxf(0,shield-dt)
	if health <= 0:
		step_fall(dt)
		return
	weather.step(dt,district,muted)
	if district.mall:
		district.mall.step(clock,settings.values.flashes)
	else:
		district.foliage.step(dt,hero.position,weather.intensity)
	career.tick(dt)
	stations.vending.tick(dt)
	regen_elapsed += dt
	if regen_elapsed >= 5.0:
		regen_elapsed -= 5.0
		health = mini(max_health,health+armory.perk_value("regen"))
	cooldown -= dt
	jam = maxf(0,jam-dt)
	shake = maxf(0,shake-dt)
	var shoot_now = firing and cooldown <= 0 and armory.spend_charge()
	var screen_motion = RIGHT*arrows.x + NEAR*arrows.y
	var aim_distance = face_target(dt,auto,shoot_now,screen_motion)
	var motion = walking_direction(movement,screen_motion)
	var travel = motion*dt*walk_speed*stations.vending.speed_factor()
	for e in enemies:
		if e.kind == MIME and e.wall.active:
			travel = e.wall.constrain(hero.position,hero.position+travel)-hero.position
	if district.mall:
		travel += district.mall.carry(hero.position,dt) - hero.position
	district.traffic.step(self,dt,travel)
	district.interiors.step(self,dt,travel)
	hero.position = district.constrain(hero.position + travel)
	hero.position.y = ground(hero.position)
	loot.step(self,dt)
	sidekick.step(self,dt)
	walk += dt*(12 if motion.length() > 0 else 2.73)
	kick = maxf(0,kick-dt*6.6)
	track(dt)
	var gear = armory.current()
	var item = armory.GEAR[gear]
	var melee = item.has("reach")
	if shoot_now:
		career.records.attack(gear)
	if shoot_now and not melee:
		kick = 1.0
	art.pose(hero,walk,1.0 if motion.length() > 0 else 0.10,kick,0)
	var sawing = melee and firing and (shoot_now or armory.ammo_left(gear) > 0)
	mix.rev_saw(dt,sawing,shoot_now)
	if sawing:
		art.saw_pose(hero,clock)
	# Pulse the ground marker during protection instead of hiding the animated rig.
	hero.get_node("FootRing").scale = Vector3.ONE*(1.0+0.12*shield*absf(sin(shield*16)))
	var since_hit = PROTECTION_TIME-shield
	if since_hit < art.FLINCH_TIME:
		art.flinch(hero,hit_direction,since_hit)
	if shoot_now:
		haptics.shot(gear)
		if melee:
			sweep(gear,item.reach)
		else:
			effects.shoot(art.muzzle(hero),aim)
			fire(aim,false,aim_distance)
			if gear == 3:
				for side in [-1,1]:
					fire(aim.rotated(Vector3.UP,side*0.22))
			sound(WeaponSounds.cue(gear))
		cooldown = armory.interval(gear) * (1.3 if auto else 1.0)
	update_shots(dt)
	update_enemies(dt)
	footsteps.step(self,dt)
	district.marks.flush()
	update_sparks(dt)
	effects.step(dt)
	if health <= 0:
		for shot in shots:
			shot.node.queue_free()
		shots.clear()
		return
	mission.step(self,minf(dt,collection_time) if collection_time > 0 else dt)
	delay -= dt
	if remaining > 0 and delay <= 0:
		approach()
	if remaining == 0 and enemies.is_empty():
		# The final wave is clear before overtime, but victory rewards still wait.
		if not endless.active and collection_time == 0.0:
			career.records.clear_wave(level,wave)
		if not endless.active and wave == WAVES.size():
			# Contracts and loot share a skippable grace period, never another wave.
			var pending = mission.ongoing()
			if collection_time == 0.0:
				collection_time = mission.overtime() if pending else 8.0
			else:
				collection_time -= dt
				if not pending:
					collection_time = minf(collection_time,8.0)
			if collection_time <= 0 or (not pending and not loot.cash_left()):
				finish("won")
		else:
			career.wave_done(self)
			night.clear()
			wave += 1
			weather.blackout = theme().get("dark",false)
			mix.say("wave")
			checkpoint()
			remaining = wave_size()
			delay = 4.0 if endless.active and endless.boss_wave(wave-1) else 2.0
			health = mini(max_health, health+20)
			jam = 0
			sound("ready")

func wave_size():
	return endless.wave_size(wave,level) if endless.active else WAVES[wave-1]

func theme():
	return {} if endless.active else themes.at(level,wave)

func horde_size():
	var population = enemies.size()
	# Each full-sized clown needs one spare place when it splits into two.
	for e in enemies:
		if e.kind == CLOWN and not e.small:
			population += 1
	return population

# The beach and the mall mix their own zombies into the ordinary crowd.
func local_kind():
	if level == District.BEACH:
		if remaining in [10,17,22,32]:
			return SURFER
		if wave >= 2 and remaining in [11,23,37]:
			return LIFEGUARD
	elif level == District.MALL:
		if remaining in [17,22,32,47]:
			return SECURITY_GUARD
		if wave >= 2 and remaining in [11,23,37,52]:
			return SHOPAHOLIC
	return 1

func approach():
	# Save the last scheduled slot for a solo entrance, not a second victory check.
	var has_boss = endless.boss_wave(wave) if endless.active else wave == WAVES.size()
	if has_boss and remaining == 1:
		if enemies.is_empty():
			var index = endless.boss_index(wave,level,BOSSES.size()) if endless.active else level
			spawn(summon_spot(-NEAR.rotated(Vector3.UP,1.02),5.6),BOSSES[index])
			shake = 0.24
		return
	# Longer campaigns grow the horde, not the spawn rate. Stage 5 is the boss escort.
	var stage = 5 if has_boss else mini(wave,4)
	var special = theme()
	# Rotate alternate approaches around Granny, even on the far side of the loop.
	var count = 1
	var population = horde_size() if endless.active else enemies.size()
	if endless.active:
		count = endless.batch_size(wave,population)
	elif stage >= 3 and remaining % 5 == 0:
		count = stage - 1
	var angle = rng.randf_range(0,TAU)
	for i in mini(count,remaining - int(has_boss)):
		if endless.active and population >= endless.LIVE_LIMIT:
			break
		var spot = hero.position
		for attempt in 8:
			var dir = Vector3.RIGHT.rotated(Vector3.UP,angle+attempt*PI/4)
			spot = district.constrain(hero.position+dir*rng.randf_range(8.1,10.2))
			if spot.distance_to(hero.position) >= 7.3:
				break
		var kind = 1
		if endless.active:
			kind = endless.pick(self)
			if kind == CLOWN and population+2 > endless.LIVE_LIMIT:
				kind = 1
			population += 2 if kind == CLOWN else 1
		elif stage >= 3 and remaining%5 == 0:
			kind = 3
		elif special:
			kind = MEDIC if remaining == 17 else themes.pick(special,remaining)
			if kind == 1:
				kind = local_kind()
		elif stage in [2,3,4] and (remaining == 6 or (stage == 4 and remaining == 9)):
			kind = DOG
		elif NIGHT_SLOTS.has(stage) and NIGHT_SLOTS[stage].has(remaining):
			kind = NIGHT_SLOTS[stage][remaining]
		elif stage >= 2 and remaining%3 == 0:
			kind = 2
		# Replace walkers only, leaving the boss waves and their HP budgets intact.
		elif stage in [2,3,4] and (remaining == 8 or (stage == 4 and remaining == 19)):
			kind = SPITTER
		elif stage in [3,4] and (remaining == 13 or (stage == 4 and remaining == 4)):
			kind = DISCO
		elif stage in [2,3,4] and remaining == 7:
			kind = EXPLODER
		elif stage in [3,4] and remaining == 14:
			kind = ARMORED
		elif stage == 3 and remaining == 11:
			kind = GOLDEN
		elif (stage == 2 and remaining == 4) or (stage == 4 and remaining == 2):
			kind = CLOWN
		elif (stage == 3 and remaining == 4) or (stage == 4 and remaining == 11):
			kind = SCREAMER
		elif (stage == 3 and remaining == 2) or (stage == 4 and remaining == 1):
			kind = BURROWER
		elif stage == 4 and remaining == 17:
			kind = MEDIC
		elif stage == 4 and remaining == 16:
			kind = MIME
		else:
			kind = local_kind()
		if kind == GOLDEN:
			spot = summon_spot(RIGHT.rotated(Vector3.UP,angle),5.2)
		spawn(spot,kind)
		angle += 2.4
	# Keep the opening playable with the starter loadout as districts grow.
	var interval = (1.54-stage*0.179)*maxf(0.39,1.0-0.1*level)
	delay = endless.interval(wave,level) if endless.active else interval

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
	var span = 11.3*lerpf(view_scale,0.6,knockout)
	if district.mall:
		focus.y += follow.position.y
	if district.beach or district.mall:
		var reveal = 1.0-smoothstep(0.65,3.3,clock)
		focus += Vector3(-2,1,-5)*reveal
		span += 10.0*reveal
	elif district.station:
		var reveal = 1.0-smoothstep(0.65,3.3,clock)
		focus.z -= 6.5*reveal
		focus.y += 0.6*follow.position.y
		span += 7.0*reveal
	if district.carnival:
		# Frame the wheel above the midway before settling behind Granny.
		var reveal = 1.0-smoothstep(0.65,3.3,clock)
		focus += Vector3.UP*4.6*reveal
		span += 8.5*reveal
	frame_camera(focus,NEAR,30.0,span,1.25)
	district.interiors.sight_lines(hero.position,camera.position)
	if district.city:
		district.city.sight_lines(hero.position,camera.position)
	elif district.carnival:
		district.carnival.sight_lines(hero.position,camera.position)
	elif district.beach:
		district.beach.sight_lines(hero.position,camera.position)
	elif district.mall:
		district.mall.sight_lines(hero.position,camera.position)
	elif district.station:
		district.station.sight_lines(hero.position,camera.position)
		district.railway.sight_lines(hero.position,camera.position)
	# At this pitch the top of the frame sees ground over twice as far as the focus.
	camera.far = maxf(52.0,2.4*camera.position.distance_to(focus))
	var amount = shake if settings.values.shake else 0.0
	camera.h_offset = sin(clock*83)*amount*0.52
	camera.v_offset = cos(clock*63)*amount*0.32

func spawn(pos, kind):
	remaining -= 1
	add_enemy(pos,kind)

func add_enemy(pos, kind):
	var zombie = art.actor(self,kind)
	zombie.position = pos
	zombie.position.y = ground(pos)
	var toward = hero.position-pos
	zombie.rotation.y = atan2(toward.x,toward.z)
	zombie.get_node("Body").position.y = -BURIAL_DEPTH
	enemies.append({node=zombie, repath=0.0, waypoint=Vector2.ZERO, kind=kind, hp=LIFE[kind], phase=rng.randf()*6, hit=0.0, chill=0.0, rising=RISE_TIME, rally=0.0})
	if kind in BOSSES:
		enemies.back().windup = 0.0
	if kind == GARDENER:
		enemies.back().calls = 0
	elif kind in CHARGERS:
		var lane = art.group(zombie)
		lane.scale = Vector3.ONE/zombie.scale.x
		lane.hide()
		enemies.back().merge({lane=lane, heading=Vector3.ZERO, dash=0.0, recovery=0.0, cooldown=0.0, dust=0.0})
		if kind in [RINGMASTER,CONDUCTOR]:
			enemies.back().calls = 0
	elif kind in [UNDERTAKER,FOREMAN]:
		enemies.back().merge({marks=[], cooldown=0.0})
	elif kind == SPITTER:
		enemies.back().merge({spit=effects.slime_target(zombie,SPIT_RADIUS), cooldown=0.0,
			elapsed=0.0, launch=Vector3.ZERO})
	elif kind == DISCO or kind == 1:
		enemies.back().note_time = 0.0
	elif kind == GOLDEN:
		enemies.back().merge({escape=GOLD_TIME, glint=0.0})
	elif kind == MIME:
		enemies.back().wall = MimeWall.new()
	elif kind in [SURFER,LIFEGUARD,CAPTAIN]:
		beach_crew.setup(self,enemies.back())
	elif kind in MALL_CREW:
		mall_crew.setup(self,enemies.back())
	elif kind >= FIREFIGHTER:
		night.setup(self,enemies.back())
	elif kind >= CLOWN:
		troupe.setup(self,enemies.back())

func summon_spot(direction: Vector3, distance: float) -> Vector3:
	for attempt in 8:
		var ray = direction.rotated(Vector3.UP,attempt*PI/4)
		var spot = district.constrain(hero.position+ray*distance)
		if spot.distance_to(hero.position) >= distance*0.8:
			return spot
	return district.constrain(hero.position-direction*distance)

func clear_marks(boss):
	for mark in boss.marks:
		mark.hide()
		mark.queue_free()
	boss.marks.clear()

func haunt(boss, dt: float) -> bool:
	boss.cooldown = maxf(0,boss.cooldown-dt)
	if boss.cooldown > 0:
		return false
	var delta = (hero.position-boss.node.position)*Vector3(1,0,1)
	if boss.marks.is_empty():
		if delta.length() > 8.0:
			return false
		var offsets = [0,-1,1] if boss.hp <= LIFE[UNDERTAKER]/2 else [0]
		var across = delta.normalized().cross(Vector3.UP) if not delta.is_zero_approx() else RIGHT
		for offset in offsets:
			var spot = hero.position+across*offset*HAUNT_RADIUS*2.0
			# Stay visible when a warning straddles the curb.
			spot.y = maxf(0.17,ground(spot)+0.048)
			boss.marks.append(effects.haunting(boss.node,spot,HAUNT_RADIUS))
		sound("bell")
	boss.windup += dt
	var progress = minf(1.0,boss.windup/TOLL_TIME)
	art.pose(boss.node,boss.phase,0,0,0)
	art.toll(boss.node,progress)
	var caught = false
	for mark in boss.marks:
		mark.get_node("Countdown").scale = Vector3.ONE*lerpf(0.08,1.0,progress)
		if progress == 1:
			effects.apparitions(mark.global_position,NEAR)
			var offset = hero.position-mark.global_position
			caught = caught or Vector2(offset.x,offset.z).length() <= HAUNT_RADIUS
	if progress == 1:
		clear_marks(boss)
		boss.windup = 0.0
		boss.cooldown = 1.75 if boss.hp <= LIFE[UNDERTAKER]/2 else 2.35
		sound("whoosh")
		shake = maxf(shake,0.1)
		if caught and shield <= 0:
			strike_granny(UNDERTAKER,delta.normalized())
	return true

func tend_garden(boss, dt):
	if boss.calls == 0 or (boss.calls == 1 and boss.hp <= LIFE[GARDENER]/2):
		boss.windup += dt
		art.unearth(boss.node,minf(1.0,boss.windup/WINDUP))
		if boss.windup >= WINDUP:
			boss.windup = 0.0
			boss.calls += 1
			sound("boom")
			effects.uproot(boss.node.position)
			shake = 0.22
			return boss.calls+1
	return 0

func open_lane(start: Vector3, end: Vector3) -> bool:
	var flat_end = Vector3(end.x,0,end.z)
	return district.constrain(end).is_equal_approx(flat_end) and district._clear(
		Vector2(start.x,start.z),Vector2(end.x,end.z))

func foreman_slam(boss, delta: Vector3, dt: float) -> bool:
	boss.cooldown = maxf(0,boss.cooldown-dt)
	if boss.cooldown > 0:
		return false
	var origin = boss.node.position
	if boss.marks.is_empty():
		if delta.length() < 1.6 or delta.length() > 7.5 or not open_lane(origin,hero.position):
			return false
		boss.node.rotation.y = atan2(delta.x,delta.z)
		var spread = 2 if boss.hp <= LIFE[FOREMAN]/2 else 1
		for i in range(-spread,spread+1):
			var direction = delta.normalized().rotated(Vector3.UP,i*0.56)
			var span = 8.5
			while span > 0 and not open_lane(origin,origin+direction*span):
				span -= 0.25
			if span > 0:
				boss.marks.append(effects.fault_line(boss.node,direction,span,CRACK_WIDTH))
		sound("rumble")
	boss.windup += dt
	var progress = minf(1.0,boss.windup/WINDUP)
	art.pose(boss.node,boss.phase,0,0,0)
	art.unearth(boss.node,progress)
	var caught = false
	for mark in boss.marks:
		var span = mark.get_meta("span")
		var line = mark.get_node("Countdown")
		line.scale.z = span*progress
		line.position.z = line.scale.z/2
		if progress == 1:
			# Test the locked warning footprint, never the boss's current aim.
			var p = mark.to_local(hero.position)
			if absf(p.x) <= CRACK_WIDTH/2 and p.z >= 0 and p.z <= span:
				caught = true
			effects.split_asphalt(mark,span)
	if progress == 1:
		clear_marks(boss)
		boss.windup = 0.0
		boss.cooldown = 1.8 if boss.hp <= LIFE[FOREMAN]/2 else 2.5
		effects.landing(origin)
		shake = maxf(shake,0.2)
		sound("boom")
		if caught and shield <= 0:
			strike_granny(FOREMAN,delta.normalized())
	return true

func mark_lane(joe):
	var lane = joe.lane
	var origin = joe.node.position
	for mark in lane.get_children():
		mark.queue_free()
	for i in range(1,ceili(joe.dash)):
		var pos = origin + joe.heading*i
		if not open_lane(origin,pos):
			break
		var y = ground(pos)-origin.y+0.07
		for side in [-1,1]:
			var tint = "+ff7327"
			if joe.kind == RINGMASTER:
				tint = "+ff3577" if i%2 else "+ffdc58"
			elif joe.kind == CONDUCTOR:
				tint = "+42ffee" if i%2 else "+ffd449"
			var arrow = art.box(lane,Vector3(side*0.25,y,i),Vector3(0.13,0.038,0.81),tint)
			arrow.rotation.y = -side*PI/4
	lane.show()

func rush(joe, delta: Vector3, dt: float) -> bool:
	var z = joe.node
	if joe.recovery > 0:
		joe.recovery = maxf(0,joe.recovery-dt)
		z.rotation.y = atan2(joe.heading.x,joe.heading.z)
		art.pose(z,joe.phase,0,0,0)
		art.shoulder_charge(z,0,smoothstep(0,0.35,joe.recovery))
		return true
	joe.cooldown = maxf(0,joe.cooldown-dt)
	if joe.dash <= 0:
		var reach = 8.0 if joe.kind == BIG_JOE else 11.0
		if joe.cooldown > 0 or delta.length() < 2.4 or delta.length() > reach or not open_lane(z.position,hero.position):
			return false
		# Commit to the original line. Never steer toward a sidestepping player.
		joe.heading = delta.normalized()
		joe.dash = delta.length()+(2.1 if joe.kind == BIG_JOE else 4.0)
		joe.windup = REV_TIME
		mark_lane(joe)
		sound("rumble")
	z.rotation.y = atan2(joe.heading.x,joe.heading.z)
	if joe.windup > 0:
		joe.windup = maxf(0,joe.windup-dt)
		art.pose(z,joe.phase,0.1,0,0)
		art.shoulder_charge(z,smoothstep(0,0.68,REV_TIME-joe.windup),0)
		if joe.windup == 0:
			joe.lane.hide()
			sound("whoosh")
		return true
	var distance = minf(joe.dash,dt*(6.0 if joe.chill > 0 else 13.0))
	var target = z.position+joe.heading*distance
	if open_lane(z.position,target):
		z.position = target
		z.position.y = ground(target)
		joe.dash -= distance
		joe.phase += distance*2.7
		art.pose(z,joe.phase,1.0,0,0)
		art.shoulder_charge(z,1,0)
		joe.dust -= dt
		if joe.dust <= 0:
			effects.skid(z.position,joe.heading)
			joe.dust = 0.065
		if (delta-joe.heading*distance).length() < CONTACT_RANGE[joe.kind] and shield <= 0:
			strike_granny(joe.kind,joe.heading)
	else:
		joe.dash = 0.0
	if joe.dash <= 0:
		joe.recovery = 1.35
		joe.cooldown = 1.6
		joe.repath = 0.0
		effects.landing(z.position)
		shake = maxf(shake,0.16)
		sound("rumble")
	return true

func strike_granny(kind, direction):
	health = maxi(0,health-CONTACT_DAMAGE[kind])
	haptics.pulse("hurt" if health > 0 else "down")
	if health > 0:
		mix.say("hit")
	hit_direction = direction if not direction.is_zero_approx() else -hero.basis.z
	shield = PROTECTION_TIME
	shake = 0.305
	spray(hero.position+Vector3.UP,"+ff3136",9)
	sound("hurt")

func emerge(e, dt):
	var zombie = e.node
	if e.rising == RISE_TIME:
		effects.breach(zombie.position, zombie.scale.x)
		sound("rumble")
		mix.growl(e.kind,hero.position.distance_to(zombie.position),e.kind in BOSSES)
		if e.kind in BOSSES:
			mix.say("boss")
		elif e.kind == DOG:
			mix.say("dog")
	e.rising = maxf(0, e.rising - dt)
	var progress = 1.0 - e.rising / RISE_TIME
	var pull = sin(PI * progress)
	art.pose(zombie, e.phase + progress * PI, 0, 0, pull)
	# Only lower the rig. The root and its shadow stay at the local street height.
	var body = zombie.get_node("Body")
	body.position.y = -BURIAL_DEPTH * (1.0 - smoothstep(0.06, 0.96, progress))
	body.rotation.z = 0.13 * sin(TAU * progress) * pull

func spit(e, delta: Vector3, dt: float) -> bool:
	e.cooldown = maxf(0,e.cooldown-dt)
	var mark = e.spit
	var glob = mark.get_node("Glob")
	if not mark.visible:
		if e.cooldown > 0 or e.hit > 0 or delta.length() < 2.3 or delta.length() > 6.7:
			return false
		if not open_lane(e.node.position,hero.position):
			return false
		mark.global_transform = Transform3D(Basis.IDENTITY,hero.position+Vector3.UP*0.15)
		mark.show()
		glob.hide()
		e.elapsed = 0.0
	var line = mark.global_position-e.node.position
	line.y = 0
	e.node.rotation.y = atan2(line.x,line.z)
	e.elapsed += dt
	art.pose(e.node,e.phase,0,0,0)
	if e.elapsed < SPIT_WINDUP:
		art.spit_pose(e.node,e.elapsed/SPIT_WINDUP)
		return true
	if not glob.visible:
		e.launch = e.node.get_node("Body/Chest/Head").to_global(Vector3(0,0.04,0.48))
		glob.show()
		sound("slurp")
	var t = minf(1,(e.elapsed-SPIT_WINDUP)/SPIT_FLIGHT)
	glob.global_position = e.launch.lerp(mark.global_position,t)+Vector3.UP*4*t*(1-t)
	if t == 1:
		var miss = hero.position-mark.global_position
		if Vector2(miss.x,miss.z).length() <= SPIT_RADIUS and shield <= 0:
			strike_granny(SPITTER,line.normalized())
		effects.slime_splash(mark.global_position)
		mark.hide()
		sound("splat")
		e.cooldown = 2.8
	return true

func flee(e, delta: Vector3) -> Vector3:
	# Don't outrun the camera indefinitely. Turn along the curb if cornered.
	if delta.length_squared() > 8.5*8.5:
		return Vector3.ZERO
	var away = -delta.normalized() if not delta.is_zero_approx() else RIGHT
	for angle in [0.0,0.65,-0.65,1.3,-1.3,1.7,-1.7]:
		var ray = away.rotated(Vector3.UP,angle)
		if open_lane(e.node.position,e.node.position+ray*0.68):
			return ray
	return away

func dog_chase(e, delta: Vector3, heading: Vector3) -> Vector3:
	# Vary the zigzag with each dog's seeded phase, but commit to the final leap.
	var bend = 0.61*sin(e.phase*0.53)+0.29*sin(e.phase*0.89)
	var dart = heading.rotated(Vector3.UP,bend*smoothstep(1.3,3.8,delta.length()))
	return dart if open_lane(e.node.position,e.node.position+dart*0.64) else heading

func dispatch(boss,delta,dt):
	boss.windup += dt
	boss.node.rotation.y = atan2(delta.x,delta.z)
	art.pose(boss.node,boss.phase,0,0,0)
	art.unearth(boss.node,minf(1.0,boss.windup/WINDUP))
	if boss.windup < WINDUP:
		return 0
	boss.calls += 1
	boss.windup = 0.0
	sound("bell")
	spray(boss.node.position+Vector3.UP*2.7,"+64fff0",18)
	# Endless can send the Conductor to a district without tracks.
	if district.railway:
		district.railway.call_train(self)
	return 2+boss.calls

func separate_from_granny(e):
	# Protection prevents damage, not contact. Leave a small margin inside attack reach.
	if e.rising > 0 or (e.kind in CHARGERS and e.dash > 0 and e.windup <= 0):
		return
	var spacing = CONTACT_RANGE[e.kind]-0.02
	if e.kind == GOLDEN:
		spacing = 0.8 # Fleeing zombies have no attack range.
	elif e.kind == CLOWN and e.small:
		spacing = 0.69
	var away = e.node.position-hero.position
	away.y = 0
	var best_gap = away.length_squared()
	if best_gap >= spacing*spacing:
		return
	away = hero.basis.z if away.is_zero_approx() else away.normalized()
	# Slide around Granny if the direct correction would put the zombie in a wall.
	var best = e.node.position
	for turn in [0,1,-1,2,-2]:
		var pos = district.constrain(hero.position+away.rotated(Vector3.UP,turn*PI/4)*spacing)
		var gap = ((pos-hero.position)*Vector3(1,0,1)).length_squared()
		if gap <= best_gap:
			continue
		pos.y = ground(pos)
		if not district.interiors.blocked(e.node.position,pos):
			best = pos
			best_gap = gap
			if gap >= spacing*spacing-0.0001:
				break
	e.node.position = best

func stun_enemy(e,seconds,knockdown=false):
	if e.rising > 0 or e.kind in BOSSES:
		return
	var body = e.node.get_node("Body")
	if e.get("stun",0.0) <= 0:
		e.upright = body.transform
	e.stun = maxf(e.get("stun",0.0),seconds)
	e.knockdown = knockdown or e.get("knockdown",false)
	body.rotation.z = 1.35 if e.knockdown else 0.22
	if e.knockdown:
		body.position.y = e.upright.origin.y+0.36

func update_enemies(dt):
	night.age(dt)
	var reinforcements = 0
	var clowns = 0
	var passengers = 0
	var dancers = []
	var escaped = []
	for enemy in enemies:
		if enemy.kind == DISCO and enemy.rising <= 0:
			dancers.append(enemy.node.position)
	for e in enemies:
		e.rally = maxf(0,e.rally-dt)
		if e.kind == BURROWER and e.rising > RISE_TIME:
			troupe.tunnel(self,e,dt)
			continue
		if e.rising > 0:
			emerge(e, dt)
			continue
		var z = e.node
		var d = hero.position-z.position
		d.y = 0
		e.hit = maxf(0,e.hit-dt)
		z.get_node("Body").scale = Vector3(1+e.hit,1-e.hit,1+e.hit)
		e.chill = maxf(0,e.chill-dt)
		if e.get("stun",0.0) > 0:
			e.stun = maxf(0.0,e.stun-dt)
			if e.stun <= 0:
				z.get_node("Body").transform = e.upright
				e.knockdown = false
				e.repath = 0.0
			continue
		if e.kind in [SURFER,LIFEGUARD,CAPTAIN] and beach_crew.step(self,e,d,dt):
			continue
		if e.kind in MALL_CREW and mall_crew.step(self,e,d,dt):
			continue
		if e.kind == RINGMASTER and troupe.call_due(self,e):
			clowns = troupe.call_clowns(self,e,d,dt)
			continue
		if e.kind == CONDUCTOR and e.dash <= 0 and e.recovery <= 0:
			if e.calls == 0 or (e.calls == 1 and e.hp <= LIFE[CONDUCTOR]/2):
				passengers = dispatch(e,d,dt)
				continue
		if e.kind in CHARGERS and rush(e,d,dt):
			continue
		if e.kind == FOREMAN and foreman_slam(e,d,dt):
			continue
		if e.kind == SPITTER and spit(e,d,dt):
			continue
		if e.kind == MIME and e.wall.step(self,e,dt):
			continue
		if e.kind == SCREAMER and troupe.scream(self,e,d,dt):
			continue
		if e.kind == BURROWER and troupe.dive(self,e,d,dt):
			continue
		if e.kind == MEDIC:
			troupe.tend(self,e,dt)
		if e.kind == MAGICIAN and night.blink(self,e,d,dt):
			continue
		if e.kind == NECROMANCER and night.reanimate(self,e,dt):
			continue
		var v: Vector3
		var fleeing = e.kind == GOLDEN or (e.kind == THIEF and e.stolen >= 0)
		if fleeing:
			e.escape -= dt
			e.glint -= dt
			if e.escape <= 0:
				spray(z.position+Vector3.UP,"+ffde36",18)
				if e.kind == THIEF and e.stolen > 0:
					night.notice(self,"THIEF ESCAPED")
				escaped.append(e)
				continue
			if e.glint <= 0:
				spray(z.position+Vector3.UP*1.6,"+ffe046",2)
				e.glint = 0.18 if e.escape > 3 else 0.07
			v = flee(e,d)
		else:
			v = district.chase(e,hero.position,dt)
			if e.kind == DOG:
				v = dog_chase(e,d,v)
			elif e.kind == CLOWN:
				v = troupe.weave(self,e,v,d.length(),dt)
		z.rotation.y = atan2(v.x,v.z)
		var pace = (0.4 if e.chill > 0 else 1.0)*(1.0+level*0.085)
		if e.rally > 0:
			pace *= 1.5
		if e.kind == 1 or e.kind == DISCO:
			var boosted = false
			if e.kind == 1:
				for pos in dancers:
					if z.position.distance_squared_to(pos) <= DISCO_RADIUS*DISCO_RADIUS:
						pace *= 1.4
						boosted = true
						break
			e.note_time -= dt
			if (boosted or e.kind == DISCO) and e.note_time <= 0:
				effects.music_note(z.position+RIGHT*0.59+Vector3.UP*2.35,NEAR)
				e.note_time = 0.62
		# Close long off-screen gaps so a straggler can't stall the wave across town.
		pace *= 1.0+smoothstep(11.0,17.0,d.length())*3.1
		e.phase += dt*PACE[e.kind]*5.85*pace
		if e.kind == UNDERTAKER and haunt(e,dt):
			continue
		var stride = 0.1 if fleeing and v.is_zero_approx() else 0.92
		art.pose(z,e.phase,stride,0,Cast.attack_reach(e.phase,d.length()))
		if e.kind == DISCO:
			art.dance(z,e.phase)
		if e.kind == GARDENER:
			reinforcements = tend_garden(e,dt)
			if e.windup > 0 or reinforcements:
				continue
		var staggered = e.hit > 0 and e.kind not in BOSSES
		var move = v * pace * (PACE[e.kind]+mini(wave,8)*0.127) * (-1.7 if staggered else 1)
		for other in enemies:
			if e.node == other.node or other.rising > 0:
				continue
			var sep = z.position - other.node.position
			if sep.length_squared() < 1.21:
				move += sep.normalized()*(1.1-sep.length())*5
		if not fleeing and d.length() < CONTACT_RANGE[e.kind] and shield <= 0 and not district.interiors.blocked(z.position,hero.position):
			if e.kind == THIEF:
				night.steal(self,e)
				move = flee(e,d)*PACE[THIEF]
			else:
				strike_granny(e.kind,v)
				move -= v*35
		z.position = district.constrain(z.position + move*dt)
		z.position.y = ground(z.position)
	for e in escaped:
		enemies.erase(e)
		e.node.queue_free()
	for e in enemies:
		separate_from_granny(e)
	# These are additional enemies, not scheduled slots. Append only after iteration.
	for i in passengers:
		var direction = RIGHT.rotated(Vector3.UP,TAU*i/passengers)
		add_enemy(summon_spot(direction,5.25),1)
		art.dress_passenger(enemies.back().node)
	for i in reinforcements:
		var direction = RIGHT.rotated(Vector3.UP,TAU*i/reinforcements)
		add_enemy(summon_spot(direction,4.7),1)
	for i in clowns:
		var direction = RIGHT.rotated(Vector3.UP,TAU*i/clowns)
		troupe.miniature(self,summon_spot(direction,4.4),-1 if i%2 else 1)
	night.flush(self)

func sweep(gear, reach):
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
		if aim.dot(direction) >= 0.6 and not district.interiors.blocked(hero.position,e.node.position):
			spray(hero.position+Vector3.UP*1.16+delta*0.72,"+ffbc35",5)
			damage(e,direction,1,gear)
			shake = maxf(shake,0.07)

func fire(dir, radial := false, aim_distance := 6.0):
	# Keep the point-blank hit path independent from the longer animated prop.
	var center = hero.position+Vector3.UP*1.07
	var origin = center+dir*0.52
	if district.interiors.blocked(hero.position,hero.position+dir*0.52):
		origin = center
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
	# The first sweep includes the gap between Granny and the visible projectile.
	shots.append({node=ball, trace_start=center, velocity=dir*17.0,
		life=0.95, trail=trail, offset=offset, gear=id, struck=[]})

func burst():
	if jam > 0:
		return
	mix.say("jam")
	jam = jam_delay * stations.vending.jam_factor()
	shake = 0.156
	effects.wave(hero.position)
	sound("boom")
	haptics.pulse("burst")
	# Keep the original burst pattern fixed in world space, independent of the camera.
	for i in 24:
		var angle = i*TAU/24 - PI/6
		fire(Vector3(cos(angle),0,sin(angle)),true)
	for e in enemies:
		if e.rising <= 0 and hero.position.distance_to(e.node.position)<3.8:
			e.hit = 0.37
	sound("ready")
	spray(hero.position+Vector3.UP,"+ffac33",21)

func detonate_exploder(center: Vector3):
	effects.detonate(center,BLAST_RADIUS)
	sound("boom")
	haptics.pulse("blast")
	shake = maxf(shake,0.24)
	var to_hero = (hero.position-center)*Vector3(1,0,1)
	if shield <= 0 and to_hero.length() < BLAST_RADIUS:
		strike_granny(EXPLODER,to_hero.normalized())
	for other in enemies.duplicate():
		var delta = (other.node.position-center)*Vector3(1,0,1)
		if other.rising <= 0 and delta.length() < BLAST_RADIUS:
			damage(other,delta.normalized(),3,1,true)

func damage(e, direction, amount, gear, blast := false):
	# An earlier hit in the same area attack may already have set off a chain.
	if e.hp <= 0 or (e.kind == BURROWER and e.rising > 0):
		return
	if blast and e.kind == FIREFIGHTER:
		amount *= 0.25
		spray(e.node.position+Vector3.UP,"+ffbc35",7)
		sound("clang")
	if e.kind == ARMORED and e.node.basis.z.normalized().dot(direction.normalized()) <= -0.5:
		amount *= 0.5
		spray(e.node.position+Vector3.UP*1.35-direction*0.48,"+ffe576",7)
		sound("clang")
	e.hp -= amount
	e.hit = 0.055 if e.kind in BOSSES else 0.128
	if gear == 2:
		e.chill = 2.0
	effects.impact(e.node.position,direction,e.hp <= 0)
	sound("splat")
	if e.hp > 0:
		spray(e.node.position+Vector3.UP,"+"+armory.GEAR[gear].tint,7 if gear == 2 else 4)
		return
	if e.kind in CHARGERS:
		e.lane.hide()
	elif e.kind in [UNDERTAKER,FOREMAN]:
		clear_marks(e)
	elif e.kind == SPITTER:
		e.spit.hide()
	elif e.kind in [CAPTAIN,MASCOT]:
		e.mark.hide()
	elif e.kind == MIME:
		e.wall.clear()
	if e.kind == 3 or e.kind in BOSSES:
		effects.detonate(e.node.position,3.0 if e.kind in BOSSES else 1.96)
		shake = maxf(shake,0.19)
		sound("boom")
		haptics.pulse("boss" if e.kind in BOSSES else "blast")
	night.defeated(self,e)
	if not e.get("revived",false):
		var reward = 5 if e.kind == CLOWN and e.small else BOUNTY[e.kind]
		loot.drop(self,e.node.position,reward,e.kind == GOLDEN)
		score += reward*10
		career.defeat(self,e.kind in BOSSES,e.kind)
		if health > 0:
			mix.say("kill")
	spray(e.node.position+Vector3.UP,"+ff993e",12)
	effects.fall(e.node,direction)
	enemies.erase(e)
	sound("clear")
	if e.kind == EXPLODER:
		detonate_exploder(e.node.position)
	elif e.kind == CLOWN:
		troupe.split(self,e)

func explode(id, center, direction):
	var item = armory.GEAR[id]
	district.traffic.blast(self,center,item.radius)
	if id == 5:
		effects.detonate(center,1.45)
	else:
		effects.soda_burst(center,item.radius,item.tint)
	sound("boom")
	haptics.pulse("blast")
	shake = maxf(shake,0.11 if id == 5 else 0.23)
	for e in enemies.duplicate():
		var delta = e.node.position-center
		if e.rising > 0 or delta.length() >= item.radius:
			continue
		delta.y = 0
		var outward = direction if id == 5 or delta.is_zero_approx() else delta.normalized()
		damage(e,outward,item.power,id,true)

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

func shot_entry(start: Vector3, direction: Vector3, e) -> float:
	var delta = e.node.position-start
	delta.y = 0
	var along = delta.dot(direction)
	if along < 0:
		return INF
	var radius = 0.56*e.node.scale.x
	var gap = radius*radius-(delta-direction*along).length_squared()
	return INF if gap < 0 else maxf(0,along-sqrt(gap))

func update_shots(dt):
	for shot in shots.duplicate():
		if shot.gear in [armory.MELON,armory.FIZZ]:
			var done = advance_melon(shot,dt) if shot.gear == armory.MELON else advance_fizz(shot,dt)
			if done:
				shot.node.queue_free()
				shots.erase(shot)
			continue
		var start = shot.trace_start
		var end = shot.node.position+shot.velocity*dt
		var direction = shot.velocity.normalized()
		var barrier = district.traffic.projectile_hit(start,end)
		var distance = start.distance_to(barrier.point if barrier else end)
		var target = null
		# A piercing bolt may remove a target and keep going in the same step.
		var targets = enemies.duplicate() if shot.gear == 6 else enemies
		for e in targets:
			if e.rising > 0 or e.node.get_instance_id() in shot.struck:
				continue
			var entry = shot_entry(start,direction,e)
			if entry > distance or (entry == distance and (barrier or target)):
				continue
			if district.interiors.blocked(start-Vector3.UP,e.node.position):
				continue
			if shot.gear == 6:
				shot.struck.append(e.node.get_instance_id())
				damage(e,direction,1,shot.gear)
			else:
				target = e
				distance = entry
		if target:
			if shot.gear == 5:
				explode(shot.gear,target.node.position,direction)
			else:
				damage(target,direction,1,shot.gear)
		elif barrier:
			if shot.gear == 5:
				explode(shot.gear,barrier.point,direction)
			elif barrier.has("drum"):
				district.traffic.oil.detonate(self,barrier.drum)
			else:
				district.traffic.hit(self,barrier.gate,1)
		else:
			shot.node.position = end
			shot.trace_start = end
			shot.life -= dt
			shot.trail.position = shot.offset * smoothstep(0.75,0.95,shot.life)
			if shot.life > 0:
				continue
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

func checkpoint():
	armory.save()
	if mode in ["play","pause"] and not endless.active:
		career.records.campaign_checkpoint(level,score)
	career.save()
	if endless.active:
		endless.checkpoint(level,score,wave)

func finish(result):
	if result == "won" and mode == "play":
		career.wave_done(self,true)
	weather.reset(district)
	mix.reset()
	checkpoint()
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
	notes["bounce"] = [265,340,0.12]
	notes["whoosh"] = [510,-434,0.29]
	notes["bell"] = [392,0,1.1]
	notes["slurp"] = [565,-430,0.19]
	notes["clang"] = [1250,-680,0.18]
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
			if cue == "bell":
				sample = (sin(phase)+0.48*sin(phase*2.71)+0.24*sin(phase*4.08))*exp(-t*3.2)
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
		# These two land on almost every hit. A little variation keeps them fresh.
		player.stream = WeaponSounds.varied(clip) if cue in ["splat","boom"] else clip
		player.max_polyphony = 1 if cue == "rumble" else 3
		add_child(player)
		sounds[cue] = player
	WeaponSounds.setup(self)

func sound(cue):
	if not muted and sounds.has(cue):
		sounds[cue].play()
