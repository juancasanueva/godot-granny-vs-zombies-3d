extends SceneTree

var failed := false

class Game extends Node3D:
	var hero: Node3D
	var camera := Camera3D.new()
	var art = preload("res://cast.gd").new()
	var settings = preload("res://settings.gd").new()
	var mix = preload("res://game_audio.gd").new()
	var weather = {thunder=null,rain_sound=null}
	var sounds := {}
	var muted := false

	func frame_camera(focus, toward, pitch, height, _aspect):
		camera.position = focus + (toward*cos(deg_to_rad(pitch))+Vector3.UP*sin(deg_to_rad(pitch)))*height
		camera.look_at(focus)

class Town:
	var sites = {board={p=Vector2(1,-81)}}
	var center := Vector2.ZERO

	func sync(s, _camera):
		center = s.pos

	func ray(_from, to):
		return to

class Pointer:
	func aim_point(r):
		return r.s.pos+Vector2.RIGHT*20

class Run:
	var game := Game.new()
	var s = {pos=Vector2(1,-81),lit=false,time=1.0,countdown=-1.0,face=Vector2.DOWN,
		hidden="",refuge="",slots=6,rings=[],drops={},growl=-10.0,scream=-10.0,
		hit_at=-10.0,enemies=[],bag={},crouch=false}
	var town := Town.new()
	var journal = {profile={outfit="Nightfall"}}
	var aim_item := ""
	var actions = preload("res://survival/actions.gd").new()
	var ui := Pointer.new()

	func point(p):
		return Vector3(p.x,3.6,p.y)

func _initialize():
	call_deferred("run")

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func run():
	var script = load("res://survival/stage.gd")
	if not script or not script.can_instantiate():
		quit(1)
		return
	var r = Run.new()
	var game = r.game
	root.add_child(game)
	game.add_child(game.camera)
	game.hero = game.art.actor(game,0)
	for prop in game.hero.get_node("Body/Chest/Grip").get_children():
		prop.hide()
	game.hero.position = r.point(r.s.pos)
	var original = game.hero.get_child_count()
	var stage = script.new()
	game.add_child(stage)
	stage.build(r)
	stage.sync(r,0.0)
	check(not stage.aircraft.visible and not stage.beam.visible,"No early rescue or free beam")
	var bag = stage.bag
	r.s.slots = 12
	r.s.lit = true
	r.aim_item = "Stone"
	r.s.bag.Flashlight = 1
	r.s.rings.append({p=Vector2(2,-81),time=1.0,radius=18.0})
	r.s.drops.a = {p=Vector2(3,-81),items=["Radio"],playing=true}
	stage.sync(r,0.1)
	check(stage.bag!=bag and stage.beam.is_visible_in_tree(),"Upgraded backpack and flashlight")
	check(stage.beam.position.z>game.hero.position.z+.9,"Beam originates beyond hands")
	check(stage.target.visible and stage.target.position.x==14,"Trajectory uses capped landing point")
	r.aim_item = ""
	r.journal.profile.outfit = "Rescue red"
	stage.sync(r,.1)
	check(not stage.target.visible and stage.bag.has_node("Beret"),"Cancel hides arc; unlock changes costume")
	check(stage.drops.a.position==r.point(r.s.drops.a.p),"Dropped radio stays at sound origin")
	var ring = stage.rings[0]
	var size = ring.scale.x
	r.s.time += .4
	r.s.drops.clear()
	r.s.hidden = "closet"
	game.hero.hide()
	stage.sync(r,.4)
	check(stage.marker.visible and not stage.beam.is_visible_in_tree(),"Hiding leaves a marker, no light")
	check(ring.scale.x>size and ring.position.x==2 and stage.drops.is_empty(),"Growing ring and recovered pile")
	r.s.hidden = ""
	game.hero.show()
	r.s.rings.clear()
	r.s.countdown = 3.0
	stage.sync(r,.1)
	var pad = r.point(r.town.sites.board.p)
	check(not ring.visible and stage.aircraft.visible and stage.aircraft.position.y>pad.y,"Approaching rescue")
	r.s.countdown = 0.0
	game.camera.position = pad+Vector3(0,8,12)
	stage.sync(r,.1)
	check(stage.aircraft.position.y==pad.y and game.hero.visible,"Landing is not boarding")
	check(stage.cabin.transparency==0,"Cabin stays solid when standing in front of it")
	game.hero.position = stage.aircraft.position
	stage.sync(r,.1)
	check(stage.cabin.transparency>.5,"Cabin fades when crossing Granny's sightline")
	var snapshot = r.s.duplicate(true)
	stage.fly(r,1.0)
	var first = game.camera.position
	stage.fly(r,5.0)
	check(not game.hero.visible and stage.aircraft.position.y>pad.y+6,"Boarding starts ascent")
	check(game.camera.position.distance_to(first)>20 and r.town.center.y>pad.z+25 and r.s==snapshot,
		"Camera and scenery follow the flight, not the simulation")
	stage.free()
	check(game.hero.get_child_count()==original,"No persistent Survival accessories")
	var audio = script.new()
	game.add_child(audio)
	audio.setup(game)
	audio.pause_audio(true,true)
	audio.audio(r,.1)
	check(audio.get_child_count()==0,"No mixer in headless mode")
	game.mix.setup(game)
	game.settings.audio.setup(game)
	audio.setup(game)
	r.s.growl = r.s.time
	audio.audio(r,.1)
	var mix = audio.score
	check(mix.music.playing and mix.music.bus==game.settings.audio.buses.music,"Survival music uses shared levels")
	check(mix.rotor.playing and mix.growl.playing,"Rescue and first detection cues")
	audio.pause_audio(true,false)
	check(mix.music.stream_paused and mix.rotor.stream_paused,"Pausing freezes loops")
	audio.pause_audio(false,true)
	check(mix.music.stream_paused and mix.growl.stream_paused,"Mute persists through unpause")
	audio.pause_audio(false,false)
	r.s.scream = r.s.time
	audio.audio(r,.1)
	check(mix.scream.playing and not mix.music.stream_paused,"Screamer warning is distinct")
	r.s.time += .1
	r.s.drops.a = {p=r.s.pos,items=["Radio"],playing=true}
	r.s.rings = [{p=r.s.pos,time=r.s.time,kind="Radio",radius=18.0}]
	audio.audio(r,.1)
	check(mix.radio.playing,"The diversion is audible at the radio")
	r.s.drops.clear()
	r.s.time += .1
	r.s.rings.append({p=r.s.pos,time=r.s.time,kind="Alarm clock",radius=25.0})
	audio.audio(r,.1)
	check(not mix.radio.playing and mix.alarm.playing,"Recovery cuts off the radio, not the alarm")
	audio.reset_audio()
	check(not mix.rotor.playing and not mix.scream.playing,"Reset clears previous run cues")
	await process_frame
	game.queue_free()
	await process_frame
	await create_timer(.4).timeout
	print("Survival stage: ", "FAILED" if failed else "OK")
	quit(int(failed))
