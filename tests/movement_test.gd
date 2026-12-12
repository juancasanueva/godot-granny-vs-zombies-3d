extends SceneTree

var game
var failed := false
const DT = 1.0 / 60

func check(ok, rule):
	if not ok:
		failed = true
		push_error(rule)

func _initialize():
	call_deferred("run")

func press(code, down):
	var key := InputEventKey.new()
	key.physical_keycode = code
	key.keycode = code
	key.pressed = down
	Input.parse_input_event(key)
	Input.flush_buffered_events()

func point(direction):
	var at = game.hero.position + direction * 3.0
	at.y = 0.0 if game.mode == "depot" else 1.1
	var mouse := InputEventMouseMotion.new()
	mouse.position = game.camera.unproject_position(at)
	game.get_viewport().push_input(mouse, true)

func run():
	game = load("res://street.tscn").instantiate()
	# SubViewport accepts a synthetic mouse position even on a headless display.
	var view := SubViewport.new()
	view.size = Vector2i(1280,720)
	root.add_child(view)
	view.add_child(game)
	game.set_physics_process(false)
	await process_frame
	for mode in ["depot", "play"]:
		if mode == "play":
			game.start()
		else:
			game.visit_depot()
		for ahead in [Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK]:
			for i in 26:
				point(ahead)
				game._physics_process(DT)
			var right = Vector3(-ahead.z,0,ahead.x)
			check(game.hero.basis.z.dot(ahead) > 0.999, mode + ": mouse turns Granny while standing still")
			for key in [KEY_W, KEY_S, KEY_A, KEY_D]:
				var expected = {KEY_W:ahead, KEY_S:-ahead, KEY_A:-right, KEY_D:right}[key]
				var before = game.hero.position
				point(ahead)
				press(key,true)
				game._physics_process(DT)
				press(key,false)
				var delta = game.hero.position - before
				check(delta.distance_to(expected*4.86*DT) < 0.001, "%s: %s relative to %s" % [mode, char(key), ahead])
				check(game.hero.basis.z.dot(ahead) > 0.999, mode + ": movement must not turn Granny")
		var base = game.hero.position
		press(KEY_W,true)
		press(KEY_D,true)
		game._physics_process(DT)
		press(KEY_D,false)
		press(KEY_W,false)
		check(absf(base.distance_to(game.hero.position) - 4.86*DT) < 0.001, "Diagonal speed matches walking")
	game.start()
	var start = game.hero.position
	press(KEY_RIGHT,true)
	game._physics_process(DT)
	press(KEY_RIGHT,false)
	check((game.hero.position-start).normalized().dot(game.RIGHT)>0.999, "Arrow keys stay screen-relative")
	game.start()
	start = game.hero.position
	game.step(DT,Vector2.RIGHT,false,true)
	check(game.aim.is_equal_approx(game.NEAR), "No auto target: strafe keeps the last heading")
	check((game.hero.position-start).normalized().dot(-game.hero.basis.x)>0.999, "Strafe follows visible facing")
	game.enemies[0].rising = 0.0
	start = game.hero.position
	game.step(DT,Vector2.UP,true,true)
	check((game.hero.position-start).normalized().dot(game.hero.basis.z)>0.999, "Forward follows auto-aim in the same frame")
	print("Facing-relative movement: ", "FAILED" if failed else "passed")
	quit(1 if failed else 0)
