extends SceneTree

func _initialize():
	call_deferred("verify")

func verify():
	var game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.muted = true
	game.start()
	if not game.has_node("StreetFX"):
		push_error("Missing animated combat effects")
		quit(1)
		return
	var effects = game.get_node("StreetFX")
	game.step(1.0/60, Vector2.ZERO, true, true)
	var flash = effects.get_node("Flash")
	var lit = flash.light_energy > 0 and flash.position.distance_to(game.art.muzzle(game.hero)) < 0.3
	var flared = effects.has_node("Flare")
	for frame in 24:
		game.step(1.0/60, Vector2.ZERO, false, false)
	var faded = flash.light_energy == 0 and flared and not effects.has_node("Flare")
	for frame in 100:
		game.step(1.0/60, Vector2.ZERO, true, true)
	var fallen = game.score > 0 and effects.has_node("Splatter")
	game.start()
	effects.impact(Vector3.ZERO, Vector3.RIGHT, false)
	var spray = effects.get_node_or_null("BloodSpray")
	var blood = spray is MultiMeshInstance3D and spray.multimesh.instance_count >= 48
	# The dummy rendering server returns zero transforms for MultiMesh.
	if blood and DisplayServer.get_name() != "headless":
		for i in 8:
			effects.step(1.0/60)
		var airborne = spray.multimesh.get_instance_transform(0).origin
		for i in 60:
			effects.step(1.0/60)
		var landed = spray.multimesh.get_instance_transform(0).origin
		blood = airborne.y > 0.4 and landed.x > airborne.x and landed.y < 0.1
	else:
		effects.step(68.0/60)
	# Fine spray disappears before the longer-lived pavement marks.
	blood = blood and spray.multimesh.visible_instance_count == 16
	effects.impact(Vector3.ZERO, Vector3.LEFT, true)
	var pool = effects.get_node_or_null("Splatter")
	blood = blood and pool is MultiMeshInstance3D and pool.multimesh.instance_count >= 80
	effects.step(6.0)
	blood = blood and pool.multimesh.visible_instance_count == 38
	game.burst()
	var blast = effects.get_node_or_null("Blast")
	var explosion = blast != null and game.shots.size() == 24
	if explosion:
		game.step(0.05, Vector2.ZERO, false, false)
		var flare = blast.get_node("Light")
		explosion = flare.light_energy > 0 and game.health == 100
		game.mode = "pause"
		var frozen = flare.light_energy
		game.step(1.0, Vector2.ZERO, false, false)
		explosion = explosion and frozen == flare.light_energy
		game.mode = "play"
		effects.step(0.48)
		explosion = explosion and flare.light_energy == 0 and effects.has_node("Embers")
	effects.step(12.0)
	var expired = effects.get_child_count() == 1
	game.start()
	game.spawn(Vector3(2,0,0),3)
	var brute = game.enemies.back()
	brute.rising = 0.0
	brute.hp = 1
	game.fire(Vector3.RIGHT)
	game.update_shots(0.08)
	var heavy = effects.has_node("Blast") and game.score == 350 and game.enemies.size() == 3
	print("Blood: ", blood, "; burst: ", explosion, "; brute: ", heavy, "; cleanup: ", expired)
	game.start()
	var reset = effects.get_child_count() == 1 and flash.light_energy == 0
	print("Muzzle lit: ", lit, "; fades: ", faded, "; impact: ", fallen, "; reset: ", reset)
	game.clear_round()
	await process_frame
	game.queue_free()
	await process_frame
	quit(0 if lit and faded and fallen and reset and blood and explosion and heavy and expired else 1)
