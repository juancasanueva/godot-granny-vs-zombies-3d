extends SceneTree

var failed := false

func _initialize():
	run.call_deferred()

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func run():
	var game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.armory.save_path = ""
	game.career.save_path = ""
	game.endless.save_path = ""
	game.level = game.District.BEACH
	game.start()
	game.clear_round()
	game.delay = 45.0
	var map = game.district
	var balls = map.traffic.props.balls
	check(balls.size() == 6,"Two beach balls at arrival and four near the parasols")
	for ball in balls:
		check(ball.model.name == "BeachBall" and ball.model.mesh != map.models.Football,
			"Use the striped beach ball instead of the park football")
		var start = ball.root.position
		check(map.constrain(start).is_equal_approx(start*Vector3(1,0,1)), "Start outside solid scenery")
		game.hero.position = start-game.RIGHT*0.86
		game.step(1./60,Vector2.ZERO,false,false,Vector2.RIGHT)
		check(ball.speed.dot(game.RIGHT)>0 and ball.height>0, "Walking into the ball kicks it forward and up")
		var kicked = ball.root.position
		for i in 12:
			game.step(1./60,Vector2.ZERO,false,false)
		check(ball.root.position.distance_to(kicked)>0.5 and not ball.model.basis.is_equal_approx(Basis.IDENTITY),
			"The ball keeps rolling after Granny stops")
		game.mode = "pause"
		var frozen = ball.root.position
		game.step(0.5,Vector2.ZERO,false,false)
		check(ball.root.position==frozen,"Pause freezes rolling")
		game.mode = "play"
	if not balls.is_empty():
		var first = balls.front()
		var mid = map.beach.channels.front().get_center()
		first.root.position = Vector3(mid.x,0,mid.y)
		map.beach.advance(game,12.0)
		check(not map.beach.channels.front().has_point(Vector2(first.root.position.x,first.root.position.z)),
			"A rising tide moves a resting ball back onto dry ground")
		game.start()
		check(balls.size()==6 and balls.all(func(b): return b.root.position==b.home and b.speed.is_zero_approx() and b.height==0),
			"Restart restores the original balls without duplicates")
	game.free()
	await create_timer(0.25).timeout
	print("Beach balls: ", "FAILED" if failed else "OK")
	quit(int(failed))
