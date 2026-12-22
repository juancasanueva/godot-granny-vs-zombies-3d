extends Node3D

# Survival uses real time only while the world is live. Checkpoints contain
# data, never scene references, so the same map can be rebuilt after a restart.
const Town = preload("res://survival/town.gd")
const Patrol = preload("res://survival/patrol.gd")
const Stage = preload("res://survival/stage.gd")
const WEATHER_KEYS = ["rain_time","active_strike","intensity","_bolt","elapsed","duration",
	"strike_at","thunder_in","power_cut","outage_end"]
var game
var home
var town
var patrol
var siege = preload("res://survival/siege.gd").new()
var siege_view
var stage
var world: Node3D
var kit = preload("res://survival/supplies.gd").new()
var journal = preload("res://survival/journal.gd").new()
var ui = preload("res://survival/interface.gd").new()
var actions = preload("res://survival/actions.gd").new()
var s := {}
var checkpoint := {}
var panel := "menu"
var source := ""
var message := ""
var message_left := 0.0
var aim_item := ""
var flight := 0.0
var down_time := 0.0
var fall_direction := Vector3.ZERO
var hit_direction := Vector3.ZERO
var suspended := false
var has_save := false
var replace_hard := false
var storm_seed: int
var storm_state: int
var dressing

func setup(owner_game):
	game = owner_game
	game.mix.pause(true)
	storm_seed = game.weather.rng.seed
	storm_state = game.weather.rng.state
	dressing = Stage.new()
	add_child(dressing)
	dressing.setup(game)
	ui.pointer = game.get_viewport().get_mouse_position()
	home = preload("res://survival/home.gd").new()
	add_child(home)
	home.build(self)
	_open_home()

func _open_home():
	_reset_fall()
	if world:
		game.weather.reset(self)
		world.queue_free()
		world = null
		town = null
		patrol = null
		stage = null
		s = {}
		checkpoint = {}
		message_left = 0.0
	has_save = not journal.read_run().is_empty()
	show_panel("menu")
	home.enter(self)

func begin(hard: bool,run_seed = null):
	town = Town.new()
	var chosen = randi() if run_seed==null else run_seed
	town.generate(chosen)
	s = {pos=town.start,run_seed=chosen,hard=hard,time=0.0,face=Vector2.DOWN,
		hidden="",refuge="",detected=0,avoided=0,discovered={},doors=town.initial_doors.duplicate(),
		seen={},rooms={},lights={},outage=false,dark=false,step_in=0.0,thunder=0.0,
		sounds=[],rings=[],enemies=[],growl=-10.0,crouch=false,running=false,distance=0.0,
		stories={},shelters={},alarm_at=42.0+posmod(chosen,31),rotor_in=0.0,stride=0.0,broken={}}
	kit.setup(s,town)
	patrol = Patrol.new()
	patrol.setup(s,town)
	game.weather.rng.seed = chosen
	game.weather.reset(self)
	game.weather.elapsed = 0.0
	_remember_weather()
	_discover()
	checkpoint = {} if hard else s.duplicate(true)
	_build()
	show_panel("briefing")

func _build():
	_reset_fall()
	home.hide()
	if world:
		remove_child(world)
		world.queue_free()
	world = Node3D.new()
	add_child(world)
	town.restore_roadblocks(s)
	s.pos = town.arrival(s.pos)
	for enemy in s.enemies:
		var at = town.arrival(enemy.p)
		if at != enemy.p:
			enemy.p = at
			enemy.route.clear()
	town.build(world,game.art)
	town.wet_paving(s.storm.rain_time,s.storm.intensity)
	patrol.build(world,game.art,s)
	stage = Stage.new()
	world.add_child(stage)
	stage.build(self)
	flight = 0.0
	message_left = 0.0
	message = ""
	source = ""
	if s.countdown>=0:
		start_siege(false)
	game.follow.position = point(s.pos)
	_render(0.0)

func start_siege(fresh := true):
	if siege_view or s.countdown<0:
		return
	# Pre-siege suspensions could have an active timer anywhere in town.
	if not s.has("siege"):
		if not town.ROOF.has_point(s.pos):
			s.pos = town.sites.beacon.p
		s.hidden = ""
		s.refuge = ""
		s.crouch = false
		siege.start(s,town)
	aim_item = ""
	message_left = 0.0
	for actor in patrol.visuals.views:
		actor.root.hide()
	game.hud.prepare_icons()
	siege_view = preload("res://survival/siege_view.gd").new()
	world.add_child(siege_view)
	siege_view.build(self,fresh)
	_audio()

func point(p: Vector2):
	return Vector3(p.x,town.height(p),p.y)

func _remember_weather():
	s.storm = {rng_state=game.weather.rng.state}
	for key in WEATHER_KEYS:
		s.storm[key] = game.weather.get(key)

func _restore_weather():
	game.weather.reset(self)
	game.weather.rng.seed = s.run_seed
	game.weather.rng.state = s.storm.rng_state
	for key in WEATHER_KEYS:
		game.weather.set(key,s.storm[key])
	# reset() restores power in the outgoing world, not in this snapshot.
	s.outage = s.storm.power_cut
	game.weather.set_flashes(game.settings.values.flashes)

func wet_paving(time,intensity):
	if town:
		town.wet_paving(time,intensity)

func set_power(enabled):
	s.outage = not enabled

func show_panel(next):
	ui.reset()
	aim_item = ""
	panel = next
	if not game.touch:
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN if panel=="play" else Input.MOUSE_MODE_VISIBLE
	if next=="menu":
		dressing.reset_audio()
	_audio()

func _audio():
	var paused = not live() and panel!="flight"
	game.weather.pause(paused)
	dressing.pause_audio(paused and panel!="menu",game.muted)
	if siege_view:
		siege_view.pause_audio(paused,game.muted)
		if dressing.score:
			dressing.score.music.stream_paused = true

func live():
	return panel in ["play","search"]

func say(text):
	message = text
	message_left = 3.4

func interrupt(background := false):
	if home.visible:
		ui.reset()
		return
	if live() or panel in ["bag","map"]:
		show_panel("pause")
	if background and panel=="pause" and not suspended:
		suspended = journal.suspend(s,checkpoint)
		if not suspended:
			say("Interrupted save failed. Stay in the game.")

func _resume():
	var saved = journal.read_run()
	if not saved or not saved.current.has("storm"):
		say("No readable suspension")
		return
	var candidate = Town.new()
	candidate.generate(saved.current.run_seed)
	if not candidate.bounds.has_point(saved.current.pos):
		say("Could not restore this location")
		return
	town = candidate
	patrol = Patrol.new()
	s = saved.current
	checkpoint = saved.checkpoint
	_restore_weather()
	_build()
	suspended = true
	_continue()

func _continue():
	if suspended and not journal.consume():
		show_panel("pause")
		say("Could not retire suspension. Try again.")
		return
	suspended = false
	has_save = false
	show_panel("play")

func leave():
	if siege_view:
		siege_view.stop()
	game.weather.reset(self)
	game.weather.rng.seed = storm_seed
	game.weather.rng.state = storm_state
	game.hero.get_node("Body").scale = Vector3.ONE
	game.survival = null
	hide()
	dressing.pause_audio(true,true)
	queue_free()
	game.title()

func act(action: String):
	if panel=="fall" and action!="mute":
		return
	match action:
		"title": leave()
		"normal","hard":
			replace_hard = action=="hard"
			if has_save:
				show_panel("replace")
			else:
				begin(replace_hard)
		"replace":
			if journal.consume():
				has_save = false
				begin(replace_hard)
			else:
				say("Could not replace the previous run")
		"menu":
			if home.visible:
				show_panel("menu")
				home.update_room(self,0,Vector3.ZERO)
			else:
				_open_home()
		"station":
			var id = home.nearby(game.hero)
			if id:
				act(id)
		"profile","wardrobe":
			show_panel(action)
			home.update_room(self,0,Vector3.ZERO)
		"resume": _resume()
		"continue": _continue()
		"pause": show_panel("pause")
		"save":
			if journal.suspend(s,checkpoint):
				leave()
			else:
				say("Save failed. Your journey is still open.")
		"retry":
			if s.hard:
				begin(true)
			else:
				s = checkpoint.duplicate(true)
				_restore_weather()
				_build()
				show_panel("play")
		"bag","map": show_panel(action)
		"zoom_in","zoom_out":
			var amount = game.ZOOM_STEP if action=="zoom_out" else -game.ZOOM_STEP
			game.target_view_scale = clampf(game.target_view_scale+amount,1.,game.MAX_ZOOM_OUT)
		"mute":
			game.muted = not game.muted
			game.mix.mute(game.muted,true)
			if game.muted:
				game.weather.silence()
			_audio()
		"outfit":
			if not journal.cycle_outfit():
				say("Could not save your outfit")
		_:
			if live() or panel=="bag":
				actions.handle(self,action)

func _discover():
	s.seen[town.zone(s.pos)] = true
	var room = town.room(s.pos)
	if room!="":
		s.rooms[room] = true

func target():
	return actions.target(self)

func objective():
	return actions.objective(self)

func event(e):
	ui.handle(self,e)

func tick(dt):
	if home.visible:
		message_left = maxf(0,message_left-dt)
		var motion = _movement(dt) if panel=="menu" else Vector3.ZERO
		home.update_room(self,dt,motion)
		return
	var direction = _movement(dt) if panel=="play" else Vector3.ZERO
	var sprint = ui.sprint if game.touch else Input.is_key_pressed(KEY_SHIFT)
	step(dt,Vector2(direction.x,direction.z),sprint)

func _movement(dt) -> Vector3:
	var right = game.LOT_RIGHT if home.visible else game.RIGHT
	var near = game.LOT_NEAR if home.visible else game.NEAR
	var hero = game.hero
	var firing = siege_view and (ui.fire or ui.fire_pending) and aim_item==""
	if game.touch:
		var motion = right*ui.motion.x+near*ui.motion.y
		if home.visible and not motion.is_zero_approx():
			hero.rotation.y = lerp_angle(hero.rotation.y,atan2(motion.x,motion.z),minf(1,dt*22))
		elif firing and not (ui.auto and siege.ready(s,dt)):
			_turn(_auto_aim() if ui.auto else _stick_direction(),dt,siege.ready(s,dt))
		return motion
	# Aim at chest height relative to the actual floor, including the hospital roof.
	if not home.visible and (s.hidden!="" or s.refuge!=""):
		return Vector3.ZERO
	var offset = ui.aim_point(self,1.1)-Vector2(hero.position.x,hero.position.z)
	if firing and ui.auto:
		offset = _auto_aim()
	_turn(offset,dt,firing and siege.ready(s,dt))
	var arrows = Vector2(int(Input.is_key_pressed(KEY_RIGHT))-int(Input.is_key_pressed(KEY_LEFT)),
		int(Input.is_key_pressed(KEY_DOWN))-int(Input.is_key_pressed(KEY_UP)))
	return game.walking_direction(game.settings.bindings.movement(),right*arrows.x+near*arrows.y)

func _turn(offset: Vector2,dt,shoot_now):
	var hero = game.hero
	if offset.length()>.055:
		var turn = 1.0 if shoot_now else minf(1,dt*22)
		hero.rotation.y = lerp_angle(hero.rotation.y,atan2(offset.x,offset.y),turn)
	if not home.visible:
		s.face = Vector2(hero.basis.z.x,hero.basis.z.z).normalized()

func step(dt: float,motion: Vector2,sprint: bool):
	if panel=="fall":
		_step_fall(dt)
		return
	if panel=="flight":
		game.weather.step(dt,self,game.muted)
		flight += dt
		stage.fly(self,flight)
		if flight>=5.0:
			show_panel("results")
		return
	if not live():
		return
	if s.health<=0:
		finish(false)
		_step_fall(dt)
		return
	s.time += dt
	var weather = game.weather
	var thunder_before = weather.thunder_in
	weather.step(dt,self,game.muted)
	s.thunder = maxf(0.0,s.thunder-dt)
	if thunder_before>0 and weather.thunder_in<=0:
		s.thunder = 1.15
	_remember_weather()
	message_left = maxf(0.0,message_left-dt)
	actions.walk(self,dt,motion if panel=="play" else Vector2.ZERO,sprint)
	_discover()
	kit.step(s,dt)
	actions.environment(self,dt)
	for cue in s.sounds:
		if cue.radius>=3:
			s.rings.append({p=cue.p,time=s.time,radius=cue.radius,kind=cue.kind})
	while s.rings and s.time-s.rings.front().time>.78:
		s.rings.pop_front()
	var hit: Vector2
	if siege_view:
		var fire = ui.take_fire() and panel=="play" and aim_item=="" and siege.ready(s)
		# Touch AUTO waits for a clear target from Granny's post-movement position.
		if fire and game.touch and ui.auto:
			var aim = _auto_aim()
			fire = not aim.is_zero_approx()
			if fire:
				s.face = aim
		var muzzle = Vector3.ZERO
		if fire:
			var hero = game.hero
			hero.position = point(s.pos)
			hero.rotation.y = atan2(s.face.x,s.face.y)
			siege_view.equip(self)
			game.art.pose(hero,s.distance*2.35+s.time*1.1,s.stride,1,0)
			muzzle = game.art.muzzle(hero)
		hit = siege.step(s,town,dt,fire,ui.auto,muzzle)
		s.sounds.clear()
	else:
		patrol.step(s,town,dt)
		hit = patrol.hit_direction
	if s.health<=0:
		fall_direction = Vector3(hit.x,0,hit.y)
		game.haptics.pulse("down")
		finish(false)
		_step_fall(dt)
		return
	if dt>0 and s.hit_at==s.time:
		game.haptics.pulse("hurt")
		hit_direction = Vector3(hit.x,0,hit.y) if not hit.is_zero_approx() else -Vector3(s.face.x,0,s.face.y)
	_render(dt)

func _stick_direction() -> Vector2:
	var aim = game.RIGHT*ui.stick.aim.x+game.NEAR*ui.stick.aim.y
	return Vector2(aim.x,aim.z).normalized()

func _auto_aim() -> Vector2:
	var distance = INF
	var direction = Vector2.ZERO
	for mob in s.siege.mobs:
		var d = s.pos.distance_squared_to(mob.p)
		if mob.climb==1 and d<distance and town.clear(s.pos,mob.p):
			direction = s.pos.direction_to(mob.p)
			distance = d
	return direction

func finish(won):
	if panel in ["fall","lost","flight","results"]:
		return
	if not journal.record(s):
		say("Could not save your Survival record")
	if siege_view:
		siege_view.stop()
		if won:
			siege_view.hide()
	if won:
		show_panel("flight")
		game.sound("fanfare")
	else:
		if fall_direction.is_zero_approx():
			fall_direction = -Vector3(s.face.x,0,s.face.y)
		show_panel("fall")
		game.sound("hurt")

func _reset_fall():
	if siege_view:
		siege_view.stop()
		siege_view = null
	# Grip includes Granny’s arms. Only its loadout children should disappear.
	for prop in game.hero.get_node("Body/Chest/Grip").get_children():
		prop.hide()
	down_time = 0.0
	fall_direction = Vector3.ZERO
	hit_direction = Vector3.ZERO
	game.art.reset_granny(game.hero)
	game.hero.get_node("FootRing").visible = game.settings.values.ground_indicators
	game.camera.h_offset = 0
	game.camera.v_offset = 0

# Drive Play's fall on a separate clock: no patrol, survival meters or rescue timer.
func _step_fall(dt):
	var previous = down_time
	down_time += dt
	_render(dt)
	if previous < game.art.LAND_TIME and down_time >= game.art.LAND_TIME:
		game.sound("rumble")
		game.effects.landing(game.hero.position+fall_direction*1.35)
	game.effects.step(dt)
	if down_time >= game.art.DOWN_TIME:
		show_panel("lost")
		game.sound("lost")

func _render(dt):
	var hero = game.hero
	hero.visible = panel=="fall" or (s.hidden=="" and s.refuge=="")
	hero.position = point(s.pos)
	hero.rotation.y = atan2(s.face.x,s.face.y)
	if panel=="fall":
		game.art.fall_back(hero,fall_direction,down_time)
	else:
		var recoil = maxf(0,1.0-(s.time-s.siege.fired)*6.6) if siege_view else 0.0
		game.art.pose(hero,s.distance*2.35+s.time*1.1,s.stride,recoil,0)
		var since_hit = s.time-s.hit_at
		if since_hit < game.art.FLINCH_TIME and not hit_direction.is_zero_approx():
			game.art.flinch(hero,hit_direction,since_hit)
		if s.crouch:
			hero.get_node("Body").scale.y *= .68
	game.follow.position = game.follow.position.lerp(hero.position,minf(1,dt*10))
	var focus = game.follow.position+Vector3.UP*.92
	game.view_scale = move_toward(game.view_scale,game.target_view_scale,dt*.75)
	var zoom = game.view_scale
	if siege_view:
		zoom += .25*smoothstep(0,1.2,90.-s.countdown)
	if panel=="fall":
		# Match Play's knockout framing, retaining Ravenwood's local floor height.
		var knockout = smoothstep(0,.88,down_time)
		focus += (fall_direction*1.35-Vector3.UP*.48)*knockout
		zoom = lerpf(zoom,.6,knockout)
		var landed = down_time-game.art.LAND_TIME
		var shake = maxf(0,.305-down_time if landed<0 else .16-landed) if game.settings.values.shake else 0.0
		game.camera.h_offset = sin(down_time*83)*shake*.52
		game.camera.v_offset = cos(down_time*63)*shake*.32
	game.frame_camera(focus,game.NEAR,30.,11.3*zoom,1.25)
	game.camera.far = maxf(52.,2.4*game.camera.position.distance_to(focus))
	town.sync(s,game.camera.position,dt)
	stage.sync(self,dt)
	if siege_view:
		siege_view.sync(self,dt)
	elif panel=="fall":
		patrol.visuals.finish_strike(patrol,s,town,down_time)
	else:
		patrol.sync(s,town,dt)
	if panel!="fall":
		dressing.audio(self,dt)
