extends SceneTree

var failed := false
var game

func check(ok, rule):
	if not ok:
		failed = true
		push_error(rule)

func _initialize():
	call_deferred("run")

func key(code, echo := false):
	var event = InputEventKey.new()
	event.keycode = code
	event.pressed = true
	event.echo = echo
	game._unhandled_input(event)

func run():
	var view = SubViewport.new()
	view.size = Vector2i(1280,720)
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	game = load("res://street.tscn").instantiate()
	view.add_child(game)
	game.muted = true
	game.set_physics_process(false)
	game.armory = preload("res://armory.gd").new()
	game.start()
	var loot = game.loot
	if not loot.has_method("nearby_crate"):
		push_error("Missing supply crates")
		quit(1)
		return
	check(loot.crates.size() == 3 and not loot.nearby_crate(game.hero.position), "Start outside crate range")
	key(KEY_E)
	check(game.shots.size() == 24 and loot.items.is_empty(), "E still bursts away from crates")
	game.start()
	for crate in loot.crates:
		var closest = crate.node.position.clamp(-game.BOUNDS,game.BOUNDS)
		check(loot.nearby_crate(closest) == crate, "Each crate can be reached from inside the street")
		check(crate.lid.mesh != null, "Each chest has a painted hinged lid")
	var box = loot.crates.front()
	game.hero.position = box.node.position+Vector3.BACK*1.6
	key(KEY_E,true)
	key(KEY_ESCAPE)
	key(KEY_E)
	check(not box.opened and loot.items.is_empty(), "Key repeat and pause cannot open crates")
	key(KEY_ESCAPE)
	key(KEY_E)
	key(KEY_E)
	check(box.opened and not loot.nearby_crate(game.hero.position), "Only an unopened crate offers an interaction")
	check(game.jam == 0 and game.shots.is_empty(), "Opening doesn't waste Jam Burst")
	check(loot.items.size() == 4 and loot.defeats == 0 and game.armory.cash == 200, "One guaranteed physical bundle without kill credit")
	var click = InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_RIGHT
	click.pressed = true
	game._unhandled_input(click)
	check(game.shots.size() == 24, "Right-click always triggers Jam Burst")
	game.health = 60
	game.step(0.15,Vector2.ZERO,false,true)
	var angle = box.lid.rotation.x
	key(KEY_P)
	game.step(1.0,Vector2.ZERO,false,true)
	check(angle < 0 and box.lid.rotation.x == angle and loot.items.size() == 4, "Opening animation pauses")
	key(KEY_P)
	game.step(0.35,Vector2.ZERO,false,true)
	check(game.armory.cash == 250 and loot.items.size() == 3, "Walking over the bundle collects cash")
	var before = game.armory.ammo_left(1)
	for item in loot.items.duplicate():
		game.hero.position = item.node.position
		game.step(0.02,Vector2.ZERO,false,true)
	check(game.health == 85 and game.jam == 0 and loot.items.is_empty(), "Medkit and jam use normal pickups")
	check(game.armory.ammo_left(1) == before+game.armory.PACK[1], "Crate supplies one ammo pack")
	game.start()
	check(loot.crates.size() == 3 and not loot.crates.front().opened, "New run restocks crates")
	game.hero.position = loot.crates.front().node.position
	game.health = 0
	key(KEY_E)
	check(loot.items.is_empty() and not loot.crates.front().opened, "No opening while knocked out")
	game.visit_depot()
	check(loot.crates.is_empty(), "Depot clears street crates")
	key(KEY_E)
	check(game.mode == "shop", "E still opens the Armory at the depot")
	# Sweep a fixed aspect ratio across the opposite marker's camera plane.
	# Run after the input checks because window focus can change during rendering.
	if DisplayServer.get_name() != "headless":
		game.start()
		for i in 52:
			if game.mode == "pause":
				key(KEY_P)
			game.hero.position = Vector3(-9.0-i*0.06,0.124,-4.81)
			game.track(1.0)
			game.hud.queue_redraw()
			await RenderingServer.frame_post_draw
	view.queue_free()
	await process_frame
	print("Supply crates: ", "FAILED" if failed else "passed")
	quit(1 if failed else 0)
