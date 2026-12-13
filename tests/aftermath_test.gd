extends SceneTree

var game
var failed := false

func _initialize():
	call_deferred("run")

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func run():
	game = preload("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.armory.save_path = ""
	game.endless.save_path = ""
	game.muted = true
	game.start()
	game.clear_round()
	destruction()
	game.clear_round()
	tracks()
	game.clear_round()
	check(not game.has_node("WetSteps") and game.footsteps.walkers.is_empty() and
		game.effects.debris.is_empty(),"Round cleanup removes fragments and tracked blood")
	game.queue_free()
	await process_frame
	print("Aftermath: ", "FAILED" if failed else "OK")
	quit(int(failed))

func destruction():
	var fx = game.effects
	var oil = game.district.traffic.oil
	oil.detonate(game,oil.drums.front())
	# Traffic hit reactions use game.spray; isolate the visual simulation.
	var rng_state = game.rng.state
	var batches = fx.debris.filter(func(bit): return bit.kind == "fragments")
	check(batches.size() >= 2,"Destruction throws several kinds of fragments")
	if batches.is_empty():
		return
	var batch = batches.front()
	var mesh = batch.node.multimesh
	check(mesh.mesh is ArrayMesh and mesh.instance_count >= 6 and
		mesh.mesh != batches.back().node.multimesh.mesh,"Distinct faceted shards share draw calls")
	# The dummy rendering server doesn't retain MultiMesh transforms.
	var shard = batch.shards.front()
	check(shard.spin != batch.shards.back().spin,"Fragments tumble independently")
	var origin = shard.point
	game.mode = "pause"
	game.step(0.5,Vector2.ZERO,false,false)
	check(shard.point == origin,"Pause freezes flying debris")
	game.mode = "play"
	var bounced := false
	for frame in 125:
		var before = shard.velocity.y
		fx.step(1.0/60)
		if before < 0 and shard.velocity.y > 0:
			bounced = true
	check(bounced and shard.velocity == Vector3.ZERO and shard.point != origin,
		"Shards bounce and settle on the pavement")
	for i in 12:
		fx.detonate(Vector3.ZERO,3.0)
	check(fx.debris.filter(func(bit): return bit.kind == "fragments").size() <= 18,
		"Chain reactions have a fixed batch budget")
	fx.step(5.0)
	check(not is_instance_valid(batch.node) and fx.debris.is_empty(),"No lingering fragments")
	check(game.rng.state == rng_state,"Debris does not consume gameplay randomness")

func tracks():
	var fx = game.effects
	var steps = game.footsteps
	var start = Vector3.LEFT*0.65
	game.hero.position = start
	game.add_enemy(start,1)
	var enemy = game.enemies.back()
	enemy.rising = 0.0
	var rng_state = game.rng.state
	steps.step(game,0.1)
	fx.impact(Vector3.ZERO,Vector3.BACK,false)
	enemy.node.position = Vector3.ZERO
	steps.step(game,0.1)
	check(steps.prints.back().get("blood",0.0) == 0.0,"Airborne spray doesn't stain walking feet")
	fx.clear()
	fx.impact(Vector3.RIGHT*0.73,Vector3.BACK,true)
	fx.step(2.0)
	game.hero.position = Vector3.RIGHT*0.73
	enemy.node.position = game.hero.position
	steps.step(game,0.15)
	var first = steps.prints.back()
	check(first.get("blood",0.0) > 0.9,"A zombie picks up blood from a settled pool")
	check(steps.prints[-2].get("blood",0.0) == 0.0,"Granny leaves only wet prints in the same pool")
	fx.step(10.0)
	var last = first.get("blood",0.0)
	for i in 6:
		enemy.node.position.x += 0.73
		steps.step(game,0.1)
		var amount = steps.prints.back().get("blood",0.0)
		if i < 3:
			check(amount > 0.0 and amount < last,"Each stride transfers less blood")
		last = amount
	check(last == 0.0 and steps.prints.back().spray,"The trail returns to normal wet steps")
	steps.step(game,5.0)
	check(not is_instance_valid(first.node) and steps.prints.is_empty(),"Bloody soles fade away")
	check(game.rng.state == rng_state,"Tracks do not consume gameplay randomness")
