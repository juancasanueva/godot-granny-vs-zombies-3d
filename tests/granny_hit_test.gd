extends SceneTree

const DT := 1.0 / 60
var failed := false
var game
var body: Node3D

func check(ok, rule):
	if not ok:
		failed = true
		push_error(rule)

func _initialize():
	call_deferred("run")

func contact(hp, side):
	game.start()
	game.health = hp
	var zombie = game.enemies.front()
	zombie.rising = 0.0
	zombie.node.position = game.hero.position + side * 0.72
	game.step(DT,Vector2.ZERO,false,true)

func key(code):
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	game._unhandled_input(event)

func run():
	game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.armory = preload("res://armory.gd").new()
	game.career = game.career.get_script().new()
	game.endless = game.endless.get_script().new()
	game.set_physics_process(false)
	game.settings.load_file("")
	body = game.hero.get_node("Body")
	var lids = body.get_node("Chest/Head/ClosedEyes")
	for side in [Vector3.LEFT,Vector3.RIGHT]:
		contact(100,side)
		for frame in 7:
			game.step(DT,Vector2.ZERO,false,true)
		var lean = body.global_transform.basis.y.normalized()
		check(lids.visible and lean.dot(side) < -0.15, "Granny flinches away from the contact")
		check(game.hero.position == Vector3.ZERO and game.health == 84, "Hit is visual, with normal damage and protection")
		var before = body.transform
		key(KEY_ESCAPE)
		game.step(0.5,Vector2.ZERO,false,true)
		check(before == body.transform, "Pause freezes flinch")
		key(KEY_ESCAPE)
		for frame in 25:
			game.step(DT,Vector2.RIGHT,true,true)
			check(game.hero.visible, "Hit animation stays visible")
		check(game.hero.position.length() > 0.4 and game.cooldown > 0, "Movement and firing continue through recovery")
		check(not lids.visible and body.rotation.length() < 0.001 and body.scale.is_equal_approx(Vector3.ONE), "Hit pose settles")
	contact(16,Vector3.LEFT)
	check(game.health == 0 and game.mode != "lost", "Last hit starts the fall before game over")
	if game.mode == "lost":
		quit(1)
		return
	var initial = game.hero.position
	var enemy = game.enemies.front().node.position
	key(KEY_E)
	for frame in 20:
		game.step(DT,Vector2.UP,true,true)
	check(game.hero.position == initial and game.enemies.front().node.position == enemy and game.shots.is_empty(), "No combat or movement during fall")
	check(body.position.y > 0.4 and body.global_transform.basis.y.x > 0.25, "Airborne fall away from attacker")
	key(KEY_ESCAPE)
	key(KEY_F1)
	for i in 3:
		key(KEY_TAB)
	for i in 3:
		key(KEY_DOWN)
	key(KEY_ENTER)
	check(not game.hero.get_node("FootRing").visible,"Opting in during a fall keeps the ring hidden")
	key(KEY_ESCAPE)
	var frozen = body.transform
	game.step(0.6,Vector2.UP,true,true)
	check(game.mode == "pause" and body.transform == frozen, "Pause freezes fall")
	key(KEY_ESCAPE)
	for frame in 100:
		game.step(DT,Vector2.ZERO,false,false)
	check(game.mode == "lost" and lids.visible and absf(body.global_transform.basis.y.y) < 0.15, "Land and remain down on game over")
	key(KEY_ENTER)
	check(game.mode == "depot" and not lids.visible and game.hero.get_node("FootRing").visible and body.rotation.is_zero_approx() and body.position.length() < 0.1, "Depot restores standing pose")
	game.start()
	check(game.health == 100 and game.hero.visible and body.scale.is_equal_approx(Vector3.ONE), "New run resets reactions")
	game.finish("lost")
	key(KEY_ESCAPE)
	check(game.mode == "title","Escape still leaves Game Over")
	for endless in [false,true]:
		game.endless.active = endless
		game.start()
		game.finish("lost")
		var click = InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.position = game.hud.size/2 + Vector2(0,146)
		game._unhandled_input(click)
		check(game.mode == "lost","Mouse release does not leave Game Over")
		click.pressed = true
		game._unhandled_input(click)
		check(game.mode == "title" and not game.endless.active,"Back to Title leaves Game Over in both modes")
	print("Granny reactions: ", "FAILED" if failed else "passed")
	quit(1 if failed else 0)
