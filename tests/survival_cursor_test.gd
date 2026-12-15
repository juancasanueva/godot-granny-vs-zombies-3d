extends SceneTree

# The native pointer is not part of the rendered frame. Check both the OS
# cursor mode and the actual HUD pixels at the same spot used for aiming.
var failed := false

func _initialize():
	run.call_deferred()

func check(ok,rule):
	if not ok:
		push_error(rule)
		failed = true

func cursor_at(r,point,tint):
	var motion = InputEventMouseMotion.new()
	motion.position = point
	r.event(motion)
	r.game.hud.queue_redraw()
	await RenderingServer.frame_post_draw
	var pic = root.get_texture().get_image()
	var ratio = Vector2(pic.get_size())/r.game.hud.size
	var center = Vector2i(point*ratio)
	var color = pic.get_pixelv(center)
	check(color.r>.88 and color.g>.88 and color.b>.68,"White center matches the aim point")
	for dir in [Vector2i.RIGHT,Vector2i.LEFT,Vector2i.UP,Vector2i.DOWN]:
		var outline = false
		var ring = false
		for i in range(5,roundi(34*r.ui.scale*ratio.x)):
			var sample = pic.get_pixelv(center+dir*i)
			if (Vector3(sample.r,sample.g,sample.b)-Vector3(tint.r,tint.g,tint.b)).length()<.09:
				ring = true
			if ring and sample.get_luminance()<.2:
				outline = true
		check(outline,"Colored ring and dark outer edge in direction "+str(dir))

func run():
	if DisplayServer.get_name()=="headless":
		print("SKIP: Survival cursor pixels require a renderer")
		quit()
		return
	var game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	await process_frame
	game._enter_survival()
	var r = game.survival
	r.begin(false,413)
	await process_frame
	check(Input.mouse_mode==Input.MOUSE_MODE_VISIBLE,"Briefing uses the system pointer")
	r.act("continue")
	check(Input.mouse_mode==Input.MOUSE_MODE_HIDDEN,"Only the HUD cursor appears during play")
	await cursor_at(r,game.hud.size*Vector2(.33,.45),game.hud.LIME)
	r.act("pause")
	await process_frame
	check(Input.mouse_mode==Input.MOUSE_MODE_VISIBLE,"Restore pointer when paused")
	r.act("continue")
	r.aim_item = "Stone"
	await cursor_at(r,game.hud.size*Vector2(.62,.67),r.ui.AMBER)
	for action in ["bag","map"]:
		r.act(action)
		check(Input.mouse_mode==Input.MOUSE_MODE_VISIBLE,"Restore pointer for "+action)
		r.act("continue")
		check(Input.mouse_mode==Input.MOUSE_MODE_HIDDEN,"Hide pointer on resume")
	r.act("title")
	check(Input.mouse_mode==Input.MOUSE_MODE_VISIBLE,"Title restores the pointer")
	game.free()
	await create_timer(.25).timeout
	print("Survival cursor: ","FAILED" if failed else "OK")
	quit(int(failed))
