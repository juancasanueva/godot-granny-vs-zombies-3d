extends SceneTree

var game
var failed := false

func check(ok, rule):
	if not ok:
		failed = true
		push_error(rule)

func _initialize():
	call_deferred("run")

func reset():
	game.clear_round()
	game.mode = "play"
	game.hero.position = Vector3.ZERO
	game.remaining = 1
	game.delay = 60.0
	game.health = 100
	game.wave = 2
	game.shield = 0

func put(kind, pos):
	game.add_enemy(pos,kind)
	var e = game.enemies.back()
	e.rising = 0.0
	e.node.get_node("Body").position.y = 0
	return e

func tick(frames):
	for frame in frames:
		game.update_enemies(1.0/60)
		game.effects.step(1.0/60)

func run():
	game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.armory = game.armory.get_script().new()
	if "career" in game:
		game.career = game.career.get_script().new()
	game.endless = game.endless.get_script().new()
	if game.LIFE.size() < 19:
		push_error("Missing five new zombie types")
		quit(1)
		return
	game.start()
	starting_health()
	schedule()
	clown()
	endless_split()
	scream()
	burrow()
	medic()
	mime()
	game.free()
	await create_timer(0.2).timeout
	print("New enemies: ", "FAILED" if failed else "OK")
	quit(int(failed))

func starting_health():
	var expected = [0, 3, 2, 7, 33, 41, 51, 3, 3, 3, 3, 2, 3, 61, 3, 3, 4, 4, 3, 73]
	reset()
	for kind in range(1,expected.size()):
		var enemy = put(kind,Vector3.ZERO)
		check(enemy.hp == expected[kind], "Starting HP for zombie type %d" % kind)

func schedule():
	var debut = [2,3,3,4,4]
	for district in game.WAVE_SETS.size():
		game.WAVES = game.WAVE_SETS[district]
		var seen := {}
		for wave in range(1,5):
			reset()
			game.wave = wave
			game.remaining = game.wave_size()
			while game.remaining > 0:
				game.approach()
			check(game.enemies.size() == game.wave_size(),"No extra scheduled slots")
			if wave == 4:
				var roster = game.enemies.map(func(e): return e.kind)
				for kind in range(game.CLOWN,game.MIME+1):
					check(roster.count(kind) == 1,"One of each newcomer in wave four")
			for e in game.enemies:
				if not seen.has(e.kind):
					seen[e.kind] = wave
		for i in 5:
			check(seen.get(14+i) == debut[i],"Campaign debut for %d" % (14+i))
	game.WAVES = game.WAVE_SETS[0]
	game.endless.rng.seed = 228
	for wave in range(1,5):
		game.wave = wave
		var seen := {}
		for i in 500:
			seen[game.endless.pick(game)] = true
		for i in 5:
			check(seen.has(14+i) == (wave >= debut[i]),"Endless unlock at wave %d" % debut[i])

func clown():
	reset()
	var jester = put(game.CLOWN,Vector3(0,0,-6))
	var left = false
	var right = false
	for i in 115:
		var old = jester.node.position.x
		tick(1)
		left = left or jester.node.position.x < old-0.002
		right = right or jester.node.position.x > old+0.002
	check(left and right,"Clown changes lateral direction")
	game.damage(jester,Vector3.RIGHT,20,1)
	check(game.enemies.size() == 2 and game.remaining == 1,"Clown splits without spending scheduled slots")
	for child in game.enemies.duplicate():
		check(child.node.scale.x < jester.node.scale.x and child.hp == 2,"Miniatures are small and fragile")
		tick(50)
		game.damage(child,Vector3.FORWARD,child.hp,1)
	check(game.enemies.is_empty(),"No recursive splitting")

func endless_split():
	reset()
	game.endless.active = true
	game.wave = 6
	game.remaining = 30
	var jester = put(game.CLOWN,Vector3.ZERO)
	var limit = game.endless.LIVE_LIMIT
	for i in limit-2:
		put(1,Vector3(0,0,-6))
	game.approach()
	check(game.enemies.size() == limit-1 and game.remaining == 30,"Reserve space for a Clown split")
	game.damage(jester,Vector3.RIGHT,20,1)
	check(game.enemies.size() == limit,"Both children fit within the Endless limit")
	game.clear_round()
	game.wave = 15
	game.remaining = game.wave_size()
	game.endless.rng.seed = 123
	var seen := {}
	for i in 50:
		if game.remaining <= 1:
			break
		game.approach()
		for e in game.enemies.duplicate():
			seen[e.kind] = true
			if e.kind == game.CLOWN and not e.small:
				game.damage(e,Vector3.RIGHT,e.hp,1)
		check(game.enemies.size() <= limit,"Splits respect the live cap during a boss wave")
		if game.enemies.size() >= limit-1:
			game.clear_round()
	for kind in range(game.CLOWN,game.MIME+1):
		check(seen.has(kind),"Endless appearance: %s" % kind)
	game.clear_round()
	game.approach()
	check(game.remaining == 0 and game.enemies.size() == 1 and game.enemies[0].kind in game.BOSSES,"Boss still gets a solo slot")
	game.endless.active = false

func scream():
	reset()
	var caller = put(game.SCREAMER,Vector3(0,0,-5))
	var friend = put(1,Vector3(2,0,-5))
	var far = put(1,Vector3(0,0,9))
	game.remaining = 3
	tick(30)
	check(friend.rally == 0,"A scream has a windup")
	tick(35)
	check(game.delay < 1 and game.remaining == 3,"Call draws the scheduled group in early")
	check(friend.rally > 0 and far.rally == 0,"Scream attracts only nearby zombies")
	var before = friend.node.position.length()
	tick(6)
	check(before-friend.node.position.length() > 0.15,"Called walkers rush Granny")
	game.damage(caller,Vector3.LEFT,20,1)
	tick(230)
	check(friend.rally == 0,"The rally expires")

func burrow():
	reset()
	var digger = put(game.BURROWER,Vector3(0,0,-8))
	for i in 150:
		tick(1)
		if digger.rising > 0:
			break
	check(digger.rising > 0,"Burrower leaves the surface")
	tick(28)
	check(digger.node.get_node("Body").position.y < -2,"Rig hidden underground")
	var exit = digger.node.position
	check(game.effects.debris.any(func(f): return f.kind == "dig" and f.node.position.distance_to(exit) < 0.2),"Dig warning at the exit")
	put(1,Vector3(-5,0,0))
	game.face_target(1.0/60,true,true)
	check(game.aim.x < -0.99,"Automatic aim skips the nearer buried enemy")
	game.explode(5,exit,Vector3.RIGHT)
	game.damage(digger,Vector3.RIGHT,20,1)
	check(digger.hp == game.LIFE[game.BURROWER],"Underground enemies are untouchable")
	var clock = digger.rising
	game.mode = "pause"
	game.step(1.0,Vector2.ZERO,false,false)
	check(digger.rising == clock,"Pause freezes tunneling")
	game.mode = "play"
	for i in 180:
		if digger.rising <= 0:
			break
		tick(1)
	check(digger.rising <= 0 and digger.node.position.length() < 3.5,"Reappears near Granny")
	check(game.health == 100 and digger.node.position.length() >= 1.4,"No unavoidable contact on reentry")
	game.damage(digger,Vector3.RIGHT,1,1)
	check(digger.hp == game.LIFE[game.BURROWER]-1,"Vulnerable again after surfacing")

func medic():
	reset()
	var healer = put(game.MEDIC,Vector3(0,0,-5))
	var patient = put(3,Vector3(2,0,-5))
	var far = put(3,Vector3(0,0,8))
	var full = put(1,Vector3(-2,0,-5))
	var armored = put(game.ARMORED,Vector3(1,0,-6))
	armored.hp = game.LIFE[game.ARMORED]-0.5
	for e in [healer,patient,far]:
		game.damage(e,Vector3.RIGHT,1,1)
	tick(110)
	check(patient.hp == game.LIFE[3] and full.hp == game.LIFE[1],"Nearby healing is capped")
	check(far.hp == game.LIFE[3]-1 and healer.hp == game.LIFE[game.MEDIC]-1,"No self or distant healing")
	check(armored.hp == game.LIFE[game.ARMORED],"Fractional healing is capped")
	armored.hp = 1
	tick(20)
	check(armored.hp == 1,"The Medic must wait to heal again")

func mime():
	reset()
	var artist = put(game.MIME,Vector3(0,0,-4))
	for i in 180:
		tick(1)
		if artist.wall.active:
			break
	check(artist.wall.active,"Mime casts a wall")
	game.hero.position = artist.wall.center + artist.wall.normal*0.36
	game.step(0.06,Vector2.UP,false,true)
	var gap = (game.hero.position-artist.wall.center).dot(artist.wall.normal)
	check(is_equal_approx(gap,artist.wall.CLEARANCE),"Granny stops at the wall when walking forward")
	game.damage(artist,Vector3.RIGHT,20,1)
	check(not artist.wall.active,"Defeating the Mime drops the wall")
	for i in 12:
		game.step(1.0/60,Vector2.UP,false,true)
	check((game.hero.position-artist.wall.center).dot(artist.wall.normal) < 0,"Granny can cross after the Mime falls")
