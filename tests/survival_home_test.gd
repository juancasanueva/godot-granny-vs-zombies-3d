extends SceneTree

var game
var failed := false

func _initialize():
	run.call_deferred()

func check(ok,rule):
	if not ok:
		push_error(rule)
		failed = true

func press(key):
	var event = InputEventKey.new()
	event.keycode = key
	event.pressed = true
	game._unhandled_input(event)

func look(direction: Vector3):
	var motion = InputEventMouseMotion.new()
	motion.position = game.camera.unproject_position(game.hero.position+Vector3.UP*1.1+direction*3)
	game._unhandled_input(motion)
	game._physics_process(.05)

func hold(key,down):
	var event = InputEventKey.new()
	event.keycode = key
	event.physical_keycode = key
	event.pressed = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func run():
	game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	press(KEY_S)
	var r = game.survival
	var prefix = "user://house_%s_%s" % [OS.get_process_id(),Time.get_ticks_usec()]
	r.journal = r.journal.get_script().new(prefix)
	r._open_home()
	check(game.hero.visible and r.panel=="menu" and not r.town,"Survival opens inside a playable house")
	for fixture in ["GrannyWardrobe","GrannyBed","GrannyTelevision","GrannyClock","GrannyLandscape",
			"FoyerJournal","FoyerArmchair","FoyerRug","FoyerPlanter","FoyerDrapes"]:
		var part = r.home.find_child(fixture,true,false)
		check(part is MeshInstance3D and part.mesh is ArrayMesh and part.is_visible_in_tree()
				and part.mesh.surface_get_material(0).vertex_color_use_as_albedo,
				"Show painted house furnishing: "+fixture)
	look(Vector3.LEFT)
	var start = game.hero.position
	hold(KEY_W,true)
	game._physics_process(.05)
	hold(KEY_W,false)
	check(game.hero.position.x<start.x and game.hero.basis.z.x<-.99,"Walk toward the mouse in the house")
	press(KEY_J)
	check(r.panel=="profile","The desk shortcut opens the Field Journal")
	press(KEY_ESCAPE)
	press(KEY_V)
	check(r.panel=="wardrobe" and r.home.display.outfit=="Nightfall","Preview Granny's current outfit")
	press(KEY_ESCAPE)
	press(KEY_N)
	press(KEY_ENTER)
	look(Vector3.LEFT)
	check(r.s.face.x < -.99 and game.hero.basis.z.x < -.99,"Idle Granny turns toward the pointer")
	hold(KEY_S,true)
	game._physics_process(.05)
	hold(KEY_S,false)
	check(r.s.pos.x>0 and r.s.face.x < -.99,"Back away without turning away from the mouse")
	r.s.pos = r.town.sites.beacon.p
	r.step(.1,Vector2.ZERO,false)
	look(Vector3.RIGHT)
	check(r.s.face.x > .99 and absf(r.s.face.y)<.01,"Facing uses rooftop elevation")
	press(KEY_B)
	var snapshot = r.s.duplicate(true)
	look(Vector3.BACK)
	check(r.s==snapshot,"The bag freezes facing too")
	press(KEY_ESCAPE)
	r.act("save")
	press(KEY_S)
	r = game.survival
	r.journal = r.journal.get_script().new(prefix)
	r._open_home()
	check(r.home.visible and r.panel=="menu" and r.has_save,"Save & quit returns through the house")
	for id in ["normal","hard","wardrobe","profile","resume"]:
		var stop = r.home.stations[id]
		game.hero.position = stop
		game._physics_process(.05)
		press(KEY_E)
		var expected = "replace" if id in ["normal","hard"] else ("play" if id=="resume" else id)
		check(r.panel==expected,"Walk up and use "+id)
		if id!="resume":
			press(KEY_ESCAPE)
			check(r.panel=="menu" and not r.journal.read_run().is_empty(),"Keep the suspended run")
	check(not r.home.visible and r.s.pos==snapshot.pos and not r.journal.read_run(),"Resume once from the TV")
	r.act("title")
	press(KEY_S)
	r = game.survival
	r.journal = r.journal.get_script().new(prefix)
	r._open_home()
	check(not r.home.stations.has("resume"),"The TV no longer offers the consumed save")
	press(KEY_H)
	check(r.panel=="briefing" and r.s.hard,"Hardcore shortcut still works")
	r.act("menu")
	check(r.home.visible and game.hero.visible and not r.town,"Play again restores the house")
	press(KEY_ESCAPE)
	check(game.mode=="title" and not game.survival,"Leave for the title")
	print("Survival house: ","FAILED" if failed else "OK")
	quit(int(failed))
