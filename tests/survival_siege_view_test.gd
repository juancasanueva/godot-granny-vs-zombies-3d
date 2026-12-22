extends SceneTree

var failed := false

func _initialize():
	play.call_deferred()

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func play():
	var path := "res://survival/siege_view.gd"
	if not ResourceLoader.exists(path) or not load(path).can_instantiate():
		push_error("Missing rooftop presentation")
		quit(1)
		return
	var game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game._enter_survival()
	var r = game.survival
	r.begin(false,4321)
	r.act("continue")
	var roof = r.town.ROOF
	var lip = roof.get_center() - Vector2(0,roof.size.y/2-.65)
	var mob = {p=lip,face=Vector2.DOWN,fast=false,phase=1.0,climb=.22}
	var raid = {crate=roof.get_center(),armed=false,slot=0,kills=0,ammo=[200,100,50,100],
		mobs=[],effects=[],shots=[],fired=-10.}
	r.s.siege = raid
	r.s.countdown = 90.
	var view = load(path).new()
	r.world.add_child(view)
	view.build(r)
	view.sync(r,0.)
	view.pause_audio(false,true)
	check(not view.score,"Headless mode needs no mix")
	view.free()

	game.mix.setup(game)
	game.weather.setup_audio(game)
	game.settings.audio.setup(game)
	game.muted = false
	view = load(path).new()
	r.world.add_child(view)
	view.build(r)
	view.sync(r,0.)
	var music = view.score
	var quiet = music.brass.volume_db
	check(music.strings.playing and music.strings.bus==game.settings.audio.buses.music,
		"The beacon starts a new score on the music bus")
	check(music.strike.playing and view.lightning.visible,"Thunder and lightning at the beacon")
	check(view.lid.rotation.x==0 and view.cue.visible,"Supplies start closed and marked")
	r.s.countdown = 89.
	r.s.time += 1.
	view.sync(r,1.)
	check(view.lid.rotation.x < -1.5 and view.stock.get_child_count()==4,"Four props revealed")
	var grip = game.hero.get_node("Body/Chest/Grip")
	for prop in grip.get_children():
		check(not prop.visible,"Opening the crate is not equipping it")
	raid.armed = true
	raid.mobs.append(mob)
	r.s.countdown = 60.
	view.sync(r,.1)
	check(grip.get_node("Blueberry").visible and not view.stock.visible and not view.cue.visible,
		"Pickup moves the selected gear from crate to hero")
	var actor = view.walkers[0]
	check(actor.get_node("Hands").visible and not actor.get_node("Body").visible,
		"Fingers grip the ledge before the head emerges")
	mob.climb = .75
	load("res://weapon_sounds.gd").setup(game)
	var pulses := []
	game.haptics.device = func(ms,strength): pulses.append([ms,strength])
	var touch = game.touch
	game.touch = RefCounted.new()
	raid.slot = 3
	raid.fired = r.s.time
	raid.shots.append({p=lip,dir=Vector2.DOWN,gear=6,life=.5})
	raid.effects.append({p=lip,age=.1,gear=6,kill=false})
	var before = raid.duplicate(true)
	view.sync(r,.1)
	game.touch = touch
	check(game.sounds.shot6.playing and pulses.size()==1,"The rooftop gun has its own sound and pulse")
	check(actor.get_node("Body").visible and not actor.get_node("FootShadow").visible,
		"Vaulting over the ledge without a floating shadow")
	var fx = view.get_node_or_null("StreetFX")
	check(fx and fx.pulse>0 and not fx.debris.is_empty(),"Play firing effects on the rooftop")
	check(view.trails[0].visible and view.hits[0].visible and grip.get_node("Lime").visible,
		"Impacts, tracers and equipment changes are reflected in the world")
	check(raid==before,"Rendering never mutates the siege")
	var round_mesh = view.trails[0]
	check(round_mesh is MeshInstance3D and round_mesh.scale.is_equal_approx(Vector3(.084,.084,.56))
		and is_equal_approx(round_mesh.position.y,r.town.RISE+1.07),"Play's slim glowing projectile at chest height")
	raid.shots[0].gear = 5
	view.sync(r,.1)
	check(view.trails[0]==round_mesh and round_mesh.scale.is_equal_approx(Vector3(.2,.2,.56))
		and round_mesh.material_override==game.art.material("+"+game.armory.GEAR[5].tint),"Pooled Pepper Pop uses Play's larger red projectile")
	mob.climb = 1.
	raid.shots.clear()
	raid.effects.clear()
	r.s.countdown = 9.
	r.stage.sync(r,.1)
	view.sync(r,.1)
	check(actor.get_node("FootShadow").visible and actor.position==r.point(lip),
		"After cresting, the normal stride takes over at the simulation position")
	check(not view.trails[0].visible and not view.hits[0].visible,"Expired effects return to pool")
	var aim = view.beams[0].basis
	var red = view.sirens[0].light_energy
	r.s.time += .4
	view.sync(r,.4)
	check(view.sirens[0].light_energy!=red,"Emergency lights pulse")
	check(view.beams[0].visible and view.beams[0].basis!=aim,"Searchlights sweep on approach")
	check(music.brass.volume_db>quiet,"The score builds as the helicopter closes in")
	game.settings.values.flashes = false
	view.sync(r,.1)
	red = view.sirens[0].light_energy
	r.s.time += .5
	view.sync(r,.5)
	check(view.sirens[0].light_energy==red and not view.lightning.visible,"Reduced flashes")
	view.pause_audio(true,false)
	check(music.strings.stream_paused,"Pause freezes the score")
	view.pause_audio(false,true)
	check(music.strings.stream_paused,"Mute persists through unpause")
	view.pause_audio(false,false)
	check(not music.strings.stream_paused,"The score resumes")
	view.stop()
	check(not music.strings.playing and not music.strike.playing,"Fall and boarding stop audio")
	view.free()
	game.muted = true
	r.s.countdown = 90.
	view = load(path).new()
	r.world.add_child(view)
	view.build(r,false)
	view.sync(r,0.)
	check(view.score.strings.stream_paused and not view.score.strike.playing and not view.lightning.visible,
		"Silent restore with no lightning")
	view.free()
	check_deaths(r)
	game.queue_free()
	await process_frame
	await create_timer(.4).timeout
	print("Rooftop presentation: ", "FAILED" if failed else "OK")
	quit(int(failed))

func check_deaths(r):
	r.s.erase("siege")
	r.s.pos = r.town.sites.board.p
	r.start_siege()
	var raid = r.s.siege
	var view = r.siege_view
	var at = r.s.pos
	for i in 3:
		var offset = [Vector2.RIGHT,Vector2.RIGHT*1.65,Vector2.LEFT*3][i]
		raid.mobs.append({p=at+offset,face=Vector2.LEFT,fast=i==1,phase=.3+i,
			climb=1.,route=PackedVector2Array(),retry=0.})
	view.sync(r,0.)
	var walker = view.walkers[0]
	var runner = view.runners[0]
	var survivor = view.walkers[1]
	raid.shots.append({p=at,dir=Vector2.RIGHT,gear=5,life=.95})
	r.step(.04,Vector2.ZERO,false)
	check(raid.kills==2 and raid.mobs.size()==1,"Simultaneous kills leave only the survivor active")
	check(not view.hits.any(func(hit): return hit.visible),"No expanding circle on a kill")
	var sprays = view.fx.debris.filter(func(bit): return bit.kind=="blood")
	check(sprays.size()==2,"Direct and splash hits each create one blood spray")
	for spray in sprays:
		check(spray.node.is_visible_in_tree() and spray.node.multimesh.instance_count>spray.stains
			and spray.contacts.size()<spray.stains,"Play's fine spray and airborne drops appear on impact")
	check(walker.get_parent()==view.fx and runner.get_parent()==view.fx and survivor.visible,
		"Both defeated rigs transfer to Play's fall animation without reusing the survivor")
	var body = walker.get_node("Body")
	var start = walker.position
	r.step(.59,Vector2.ZERO,false)
	check(walker.position.x>start.x and body.basis.y.y<.3,"The zombie recoils and lands on the roof")
	var frozen = body.global_transform
	r.act("pause")
	r.step(2.,Vector2.ZERO,false)
	check(body.global_transform==frozen,"Pause freezes fallen zombies")
	r.act("continue")
	r.step(.91,Vector2.ZERO,false)
	var head = body.get_node("Chest/Head")
	check(head.transparency>0 and head.transparency<1,"The fallen zombie fades before cleanup")
	r.step(.25,Vector2.ZERO,false)
	check(not is_instance_valid(walker) and not is_instance_valid(runner) and is_instance_valid(survivor),
		"Only fallen zombies are freed after Play's death animation")
	for spray in sprays:
		check(is_instance_valid(spray.node) and spray.node.is_visible_in_tree()
			and spray.node.multimesh.visible_instance_count==spray.stains and spray.contacts.size()==spray.stains,
			"Blood splatters stay on the roof after the zombie fades")
