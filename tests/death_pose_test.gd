extends SceneTree

var failed := false

func check(ok: bool, rule: String):
	if not ok:
		push_error(rule)
		failed = true

func _initialize():
	call_deferred("exercise")

func exercise():
	var game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.muted = true
	game.start()
	var fx = game.effects
	var art = game.art
	var walker = art.actor(game, 1)
	walker.rotation.y = PI/2
	art.pose(walker, 1.2, 0.8, 0.0, 0.4)
	var body = walker.get_node("Body")
	var head = body.get_node("Chest/Head")
	var jaw = head.get_node("Jaw")
	var hand = body.get_node("Chest/SleeveL/HandL")
	var boot = body.get_node("Left/BootL")
	var before = [head.rotation, jaw.rotation, hand.rotation, boot.rotation]
	var start = head.global_transform
	fx.fall(walker, Vector3.BACK)
	fx.step(0.0)
	check(head.global_transform.is_equal_approx(start), "Keep the last live pose at impact")
	fx.step(0.1)
	check(head.global_position.z > start.origin.z+0.25, "Recoil follows the world hit across actor yaw")
	check(head.rotation != before[0] and jaw.rotation != before[1], "Head snaps and jaw opens")
	var hit = head.global_transform
	game.mode = "pause"
	game.step(1.0, Vector2.ZERO, false, false)
	check(head.global_transform.is_equal_approx(hit), "Pause freezes recoil")
	game.mode = "play"
	fx.step(0.2)
	check(hand.rotation != before[2] and boot.rotation != before[3], "Wrists and knees react independently")
	fx.step(0.26)
	var landing = body.position.y
	fx.step(0.1)
	check(body.position.y > landing+0.04, "Weight rebounds after hitting the ground")
	fx.step(0.4)
	var rest = head.global_transform
	check(rest.origin.z > 1.2 and rest.origin.y < 0.8, "Settle along the knockback direction")
	fx.step(0.2)
	check(head.global_transform.is_equal_approx(rest), "Hold the resting pose")
	fx.step(0.24)
	check(head.transparency > 0 and head.transparency < 1, "Fade the whole rig before cleanup")
	fx.step(0.26)
	check(not is_instance_valid(walker) and fx.get_child_count() == 1, "Keep the 1.75 second lifetime")

	var dog = art.actor(game, art.DOG)
	var paw = dog.get_node("Body/Chest/HindL")
	var ear = dog.get_node("Body/Chest/Head/EarR")
	var giant = art.actor(game, game.BIG_JOE)
	var little = art.actor(game, game.CLOWN)
	little.scale *= 0.62
	for actor in [dog, giant, little]:
		fx.fall(actor, Vector3.FORWARD)
	fx.step(0.38)
	check(absf(dog.get_node("Body").basis.y.x) > 0.8, "Dog rolls onto its flank")
	check(not paw.rotation.is_zero_approx() and not ear.rotation.is_zero_approx(), "Paws and ears follow through")
	check(little.get_node("Body").basis.y.y < 0.25 and giant.get_node("Body").basis.y.y > 0.55,
		"Miniatures tumble before the giant lands")
	fx.step(0.8)
	check(little.position.z < giant.position.z and giant.position.z < 0, "Heavy bodies slide less")
	fx.clear()
	check(fx.get_child_count() == 1, "Reset clears all fallen rigs")

	game.add_enemy(Vector3(0,0,-4),game.MIME)
	var mime = game.enemies.back()
	mime.rising = 0.0
	mime.wall.step(game,mime,0.6)
	var wall = mime.wall.marker
	check(mime.wall.active, "Mime has a live wall when defeated")
	if wall:
		# Visit the temporary effect first so a broken fade leaves the rig visibly opaque.
		mime.node.move_child(wall,0)
		game.damage(mime,Vector3.RIGHT,mime.hp,1)
		await process_frame
		check(not is_instance_valid(wall), "The wall disappears before the body fades")
		fx.step(1.55)
		var meshes = mime.node.find_children("*","MeshInstance3D",true,false)
		check(meshes.all(func(mesh): return is_equal_approx(mesh.transparency,0.5)),
			"The Mime and shadow fade after the wall is freed")
		fx.step(0.21)
		check(not is_instance_valid(mime.node), "The fallen Mime is cleaned up")
	print("Zombie death poses: ", "failed" if failed else "passed")
	game.clear_round()
	await process_frame
	game.queue_free()
	await process_frame
	quit(1 if failed else 0)
