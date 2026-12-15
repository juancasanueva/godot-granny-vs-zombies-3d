extends SceneTree

var game
var failures := 0

func _initialize():
	run.call_deferred()

func check(ok, message):
	if not ok:
		failures += 1
		printerr(message)

func key(code):
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	game._unhandled_input(event)

func tick(frames):
	for frame in frames:
		game.step(1./60,Vector2.ZERO,false,false)

func board():
	key(KEY_ENTER)
	tick(182)
	check(game.mode == "play" and game.level == 4,"Boarding failed")

func remove_mobs():
	for enemy in game.enemies.duplicate():
		if enemy.kind not in game.BOSSES:
			game.damage(enemy,Vector3.RIGHT,100,1)

func run():
	game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.armory = game.armory.get_script().new()
	game.endless = game.endless.get_script().new()
	if "career" in game:
		game.career = game.career.get_script().new()
	if not game.mix.music:
		game.mix.setup(game)
	key(KEY_Z)
	key(KEY_LEFT)
	key(KEY_LEFT)
	key(KEY_LEFT)
	key(KEY_LEFT)
	var book = game.hud.book
	check(book.is_open and book.ENTRIES[book.index].title == "The Ringmaster" and book.model.visible,"Missing guide entry")
	key(KEY_Z)
	key(KEY_ENTER)
	key(KEY_Q)
	key(KEY_Q)
	key(KEY_Q)
	key(KEY_Q)
	board()
	var map = game.district
	var fair = map.carnival
	var initial = map.obstacles.size()
	var angle = fair.rotor.rotation.z
	var energy = fair.lights[0].light_energy
	tick(24)
	check(fair.rotor.rotation.z != angle and fair.lights[0].light_energy > 3*energy,"Wheel or bulbs stationary")
	angle = fair.rotor.rotation.z
	key(KEY_P)
	tick(30)
	check(fair.rotor.rotation.z == angle and game.mix.music.stream_paused,"Pause did not freeze fair")
	key(KEY_P)
	for i in 3:
		var track = game.mix.layers[i].stream
		check(track.resource_path.contains("music/carnival") and track.loop and track.get_length() > 40,"Missing looping fair music")
	# Leave by the pause menu with a destroyed ride, then board again.
	var wheel = map.street.get_node("FerrisWheel")
	map.traffic.blast(game,wheel.position,0.5)
	check(not wheel.visible,"Wheel survived a direct blast")
	key(KEY_P)
	key(KEY_Q)
	tick(1)
	check(game.mix.music.stream == game.mix.SCORE[0],"Title music not restored")
	key(KEY_ENTER)
	board()
	check(initial == map.obstacles.size(),"Wrong obstacle count after restart")
	for ride in fair.attractions:
		check(ride.hp == ride.max_hp and ride.node.visible and map.obstacles.count(ride.rect) == 1,"Replay missing ride")
	# Fast-forward scheduled groups, leaving the boss and its minions for real-time steps.
	for frame in 1500:
		if game.wave == 9 and game.remaining == 0:
			break
		remove_mobs()
		game.delay = 0
		tick(1)
	check(game.enemies.size() == 1 and game.enemies[0].kind == game.RINGMASTER,"No solo entrance")
	var boss = game.enemies[0]
	tick(120)
	check(game.enemies.size() == 3 and boss.node.scale.x > 1.5 and game.mix.boss > 0,"Missing giant or first pair")
	for enemy in game.enemies:
		if enemy != boss:
			check(enemy.kind == game.CLOWN and enemy.small and enemy.node.scale.x < 1,"Wrong summon")
	remove_mobs()
	check(boss.lane.visible,"Missing charge warning")
	var origin = boss.node.position
	var hp = game.health
	game.damage(boss,Vector3.RIGHT,ceili(boss.hp*0.5),1)
	tick(114)
	check(game.health == hp-40 and origin.distance_to(boss.node.position) > 8 and boss.calls == 1,"Charge or deferred second act failed")
	tick(160)
	check(game.enemies.size() == 4 and game.remaining == 0,"Expected three extra clowns")
	game.damage(boss,Vector3.RIGHT,boss.hp,1)
	tick(1)
	check(game.mode == "play" and game.collection_time == 0,"Premature finish")
	remove_mobs()
	tick(1)
	if game.mode == "play":
		key(KEY_ENTER)
	check(game.mode == "won","No campaign victory")
	if "career" in game:
		check(game.career.stats.bosses == 1 and game.career.stars[4] > 0,"Credit one boss and the fifth district")
	key(KEY_ENTER)
	check(game.level == 5,"Win advances from carnival to Central Station")
	key(KEY_Q)
	key(KEY_ESCAPE)
	key(KEY_E)
	board()
	check(game.endless.active,"Endless not active")
	for wave in [5,10]:
		remove_mobs()
		game.wave = wave
		game.remaining = 1
		game.approach()
		check(game.enemies[0].kind == (game.RINGMASTER if wave == 5 else game.CONDUCTOR),"Unexpected Endless boss")
		game.damage(game.enemies[0],Vector3.RIGHT,100,1)
		tick(1)
		check(game.wave == wave+1 and game.mode == "play","Endless stopped")
	game.free()
	await create_timer(0.35).timeout
	print("Carnival run failures: ",failures)
	quit(int(failures > 0))
