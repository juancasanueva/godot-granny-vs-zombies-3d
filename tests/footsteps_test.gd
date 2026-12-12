extends SceneTree

const DT = 1.0/60
var game
var failed := false

func _initialize():
	call_deferred("run")

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func advance(frames, walking := false):
	# Walk along the center of the starting street, independently of aim.
	var east = Vector2(game.RIGHT.x,game.NEAR.x)
	for i in frames:
		game.step(DT,Vector2.ZERO,false,false,east if walking else Vector2.ZERO)

func run():
	game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.armory.save_path = ""
	game.muted = true
	game.start()
	game.clear_round()
	game.delay = 120.0
	advance(30)
	check(not game.has_node("WetSteps"),"Standing still leaves no marks")
	var rng_state = game.rng.state
	advance(9,true)
	if not game.has_node("WetSteps"):
		push_error("A walking Granny should leave wet footprints")
		quit(1)
		return
	var trail = game.get_node("WetSteps")
	var first = trail.get_child(0)
	check(first.basis.z.normalized().dot(Vector3.RIGHT)>0.98,"Print points along actual travel")
	check(first.position.y > game.ground(first.position) and first.position.y < 0.04,
		"Print lies just above the asphalt")
	var spray = first.get_node("Splash")
	var drizzle = spray.multimesh.instance_count
	check(drizzle > 0,"Light rain already wets the street")
	game.mode = "pause"
	advance(90,true)
	check(first.has_node("Splash") and trail.get_child_count() == 1,"Pause freezes wet steps")
	game.mode = "play"
	game.weather.elapsed = 3.0
	advance(15,true)
	check(trail.get_child_count() == 2,"Two strides leave two prints")
	var second = trail.get_child(1)
	check(first.position.z*second.position.z < 0,"Footprints alternate left and right")
	check(second.get_node("Splash").multimesh.instance_count > drizzle,"Storm kicks up more drops")
	check(game.rng.state == rng_state,"Footsteps do not consume gameplay randomness")
	advance(28)
	check(not second.has_node("Splash") and trail.get_child_count() == 2,
		"Spray lands before the prints fade")
	advance(150)
	check(not is_instance_valid(first) and not is_instance_valid(second),"Wet prints expire")
	game.add_enemy(Vector3(5,0,0),1)
	advance(30)
	check(not game.has_node("WetSteps") or game.get_node("WetSteps").get_child_count() == 0,
		"Emerging enemies leave no prints")
	advance(55)
	check(game.has_node("WetSteps") and game.get_node("WetSteps").get_child_count() > 0,
		"Nearby walking zombies leave tracks")
	game.clear_round()
	check(not game.has_node("WetSteps"),"Round cleanup removes every wet step immediately")
	game.queue_free()
	await process_frame
	print("Wet footsteps: ", "FAILED" if failed else "OK")
	quit(1 if failed else 0)
