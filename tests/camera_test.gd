extends SceneTree

var failed := false

func check(ok, rule):
	if not ok:
		failed = true
		push_error(rule)

func _initialize():
	call_deferred("run")

func scroll(view, button, amount = 1.0):
	var event = InputEventMouseButton.new()
	event.button_index = button
	event.factor = amount
	event.pressed = true
	view.push_input(event,true)
	event.pressed = false
	view.push_input(event,true)

func check_zoom(view, game):
	var cam = game.camera
	var wide = cam.position
	var at = game.hero.position
	var initial = height(cam,at)
	var front = at + game.NEAR*4
	var back = at - game.NEAR*4
	check(height(cam,front)>height(cam,back),"The wide view preserves perspective")
	scroll(view,MOUSE_BUTTON_WHEEL_DOWN)
	game.step(0.15,Vector2.ZERO,false,false)
	check(cam.position.is_equal_approx(wide),"Gameplay starts at maximum zoom out")
	scroll(view,MOUSE_BUTTON_WHEEL_UP)
	game.step(1.0/60,Vector2.ZERO,false,false)
	var first = height(cam,at)
	game.step(0.15,Vector2.ZERO,false,false)
	check(initial<first and first<height(cam,at),"Wheel up smoothly moves closer")
	check(absf(height(cam,at)/initial-1.25/1.2)<0.01,"Only wheel presses count")
	scroll(view,MOUSE_BUTTON_WHEEL_UP,12.0)
	game.step(0.5,Vector2.ZERO,false,false)
	check(absf(height(cam,at)/initial-1.25)<0.02,"Zoom in stops at the close view")
	check(height(cam,front)>height(cam,back)*1.2, "Near characters appear larger than distant ones at close zoom")
	scroll(view,MOUSE_BUTTON_WHEEL_DOWN,12.0)
	game.step(0.5,Vector2.ZERO,false,false)
	check(cam.position.is_equal_approx(wide),"Wheel down returns to the widest view and stops")
	var top_ray = cam.project_ray_normal(Vector2(view.size.x*0.5,0))
	var top_ground = Plane(Vector3.UP,0).intersects_ray(cam.position,top_ray)
	check((cam.position-top_ground).dot(cam.basis.z)<cam.far,"The ground reaches the top of the wider view")
	var motion = InputEventMouseMotion.new()
	motion.position = cam.unproject_position(at+Vector3.UP*1.1+Vector3.RIGHT*5)
	view.push_input(motion,true)
	game.step(0.016,Vector2.ZERO,false,false)
	check(game.aim.dot(Vector3.RIGHT)>0.999,"Mouse aiming follows the wider projection")
	game.mode = "pause"
	scroll(view,MOUSE_BUTTON_WHEEL_UP)
	game.mode = "play"
	game.step(0.15,Vector2.ZERO,false,false)
	check(cam.position.is_equal_approx(wide),"Scrolling while paused does not change zoom")

func run():
	var view := SubViewport.new()
	view.size = Vector2i(1280,720)
	root.add_child(view)
	var game = load("res://street.tscn").instantiate()
	view.add_child(game)
	game.set_physics_process(false)
	await process_frame
	var cam = game.camera
	check(cam.projection == Camera3D.PROJECTION_PERSPECTIVE, "The main camera uses perspective")
	for size in [Vector2i(1280,720),Vector2i(1261,1386)]:
		view.size = size
		game.visit_depot()
		scroll(view,MOUSE_BUTTON_WHEEL_DOWN)
		var lot = game.depot
		var hud = game.hud
		var footer = Rect2(0,size.y-100,size.x,100)
		var mission = hud.mission_button()
		check(footer.encloses(mission),"Mission card fits the bottom row")
		for side in [-1,1]:
			var arrow = hud.level_arrow(side)
			check(footer.encloses(arrow) and arrow.end.x < mission.position.x,"Level arrows sit left of the mission")
			check(arrow.get_center().y == mission.get_center().y,"Depot selectors share a baseline")
		var tags = [hud.shop_button(),hud.perks_button(),hud.board_button()]
		var anchors = [lot.WEAPONS,lot.PERKS,lot.HELIPAD]
		for i in tags.size():
			var tag = tags[i]
			var anchor = cam.unproject_position(lot.position+anchors[i])
			check(tag.size == game.stations._tag(hud,0).size,"Match the other station labels")
			check(absf(tag.get_center().x-anchor.x) < tag.size.x/2 and tag.end.y < anchor.y,"Label sits above its destination")
			check(view.get_visible_rect().encloses(tag) and not tag.intersects(hud.mission_button()),"Label stays visible and clear of missions")
		for booth in [lot.WEAPONS,lot.PERKS]:
			for offset in [Vector3(-1.9,3.3,0.28),Vector3(1.9,0.8,0.28)]:
				var p = cam.unproject_position(lot.position+booth+offset)
				check(view.get_visible_rect().has_point(p), "Booths fit both aspect ratios")
				check(game.hud.booth_hit(p,booth), "Booth click follows projection")
				check(not game.hud.booth_hit(p,lot.PERKS if booth==lot.WEAPONS else lot.WEAPONS), "No cross-booth clicks")
		for dir in [Vector3.LEFT,Vector3.RIGHT,Vector3.BACK,Vector3.FORWARD]:
			var pad = lot.position+lot.BOARDING
			check(game.hud.board_hit(cam.unproject_position(pad+dir*1.48)), "Boarding ring is clickable to its edge")
			check(not game.hud.board_hit(cam.unproject_position(pad+dir*1.85)), "Outside the ring does not launch")
		game.start()
		check(cam.fov >= 30 and cam.fov <= 35, "Use a moderate vertical field of view")
		var at = game.hero.position
		var normal = cam.position.distance_to(at)
		check_zoom(view,game)
		game.health = 0
		game.hit_direction = Vector3.RIGHT
		game.step(0.9,Vector2.ZERO,false,false)
		check(cam.position.distance_to(at) < normal*0.8, "Knockout pushes the camera in")
		game.start()
		check(is_equal_approx(cam.position.distance_to(at),normal), "Restart resets the camera")
	print("Camera framing and picking: ", "FAILED" if failed else "passed")
	quit(1 if failed else 0)

func height(cam, point):
	return cam.unproject_position(point).distance_to(cam.unproject_position(point+2*Vector3.UP))
