extends Node3D

# Survival uses real time only while the world is live. Checkpoints contain
# data, never scene references, so the same map can be rebuilt after a restart.
const Town = preload("res://survival/town.gd")
const Patrol = preload("res://survival/patrol.gd")
const Stage = preload("res://survival/stage.gd")
const WEATHER_KEYS = ["rain_time","active_strike","intensity","_bolt","elapsed","duration",
	"strike_at","thunder_in","power_cut","outage_end"]
var game
var town
var patrol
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
var suspended := false
var has_save := false
var replace_hard := false
var storm_seed: int
var storm_state: int
var dressing

func setup(owner_game):
	game = owner_game
	# Grip includes Granny’s arms. Only its loadout children should disappear.
	for prop in game.hero.get_node("Body/Chest/Grip").get_children():
		prop.hide()
	game.hero.hide()
	game.mix.pause(true)
	storm_seed = game.weather.rng.seed
	storm_state = game.weather.rng.state
	has_save = not journal.read_run().is_empty()
	dressing = Stage.new()
	add_child(dressing)
	dressing.setup(game)
	ui.reset()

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
	game.follow.position = point(s.pos)
	_render(0.0)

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
	if next=="menu":
		dressing.reset_audio()
	var paused = not live() and panel!="flight"
	game.weather.pause(paused)
	dressing.pause_audio(paused and panel!="menu",game.muted)

func live():
	return panel in ["play","search"]

func say(text):
	message = text
	message_left = 3.4

func interrupt(background := false):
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
		"menu": show_panel("menu")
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
			dressing.pause_audio(not live() and panel!="menu",game.muted)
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
	var move = ui.motion
	var sprint = ui.sprint
	if not game.touch:
		var arrows = Vector2(int(Input.is_key_pressed(KEY_RIGHT))-int(Input.is_key_pressed(KEY_LEFT)),
			int(Input.is_key_pressed(KEY_DOWN))-int(Input.is_key_pressed(KEY_UP)))
		move = (game.settings.bindings.movement()+arrows).limit_length()
		sprint = Input.is_key_pressed(KEY_SHIFT)
	var direction = game.RIGHT*move.x+game.NEAR*move.y
	step(dt,Vector2(direction.x,direction.z),sprint)

func step(dt: float,motion: Vector2,sprint: bool):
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
	patrol.step(s,town,dt)
	if s.health<=0:
		finish(false)
		return
	_render(dt)

func finish(won):
	if panel in ["lost","flight","results"]:
		return
	if not journal.record(s):
		say("Could not save your Survival record")
	show_panel("flight" if won else "lost")
	game.sound("fanfare" if won else "lost")

func _render(dt):
	var hero = game.hero
	hero.visible = s.hidden=="" and s.refuge==""
	hero.position = point(s.pos)
	hero.rotation.y = atan2(s.face.x,s.face.y)
	game.art.pose(hero,s.distance*2.35+s.time*1.1,s.stride,0,0)
	hero.get_node("Body").scale.y = .68 if s.crouch else 1.0
	game.follow.position = game.follow.position.lerp(hero.position,minf(1,dt*10))
	var focus = game.follow.position+Vector3.UP*.92
	game.view_scale = move_toward(game.view_scale,game.target_view_scale,dt*.75)
	game.frame_camera(focus,game.NEAR,30.,11.3*game.view_scale,1.25)
	game.camera.far = maxf(52.,2.4*game.camera.position.distance_to(focus))
	town.sync(s,game.camera.position,dt)
	patrol.sync(s,town,dt)
	stage.sync(self,dt)
	dressing.audio(self,dt)
