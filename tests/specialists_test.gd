extends SceneTree

var game
var failed := false

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func _initialize():
	call_deferred("run")

func tick(frames):
	for frame in frames:
		game.step(1.0/60,Vector2.ZERO,false,true)

func put(kind, pos):
	game.add_enemy(pos,kind)
	var enemy = game.enemies.back()
	enemy.rising = 0.0
	return enemy

func run():
	game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.armory.save_path = ""
	game.start()
	for wave in range(1,5):
		game.clear_round()
		game.wave = wave
		game.remaining = game.WAVES[wave-1]
		while game.remaining > 0:
			game.approach()
		var kinds = game.enemies.map(func(e): return e.kind)
		check(kinds.size() == game.WAVES[wave-1], "Specialists replace existing slots")
		check(kinds.count(7) == [0,1,1,2][wave-1], "Introduce Spitters in wave two")
		check(kinds.count(8) == [0,0,1,2][wave-1], "Introduce Disco in wave three")
		check(game.enemies.all(func(e): return e.kind not in [7,8] or e.hp == game.LIFE[1]), "Preserve walker HP")
	if failed:
		quit(1)
		return
	game.clear_round()
	game.remaining = 1
	game.delay = 60
	game.district.obstacles.clear()
	var origin = game.hero.position
	var spitter = put(7,origin-Vector3.RIGHT*5)
	check(spitter.node.has_node("Body/Chest/Head/Crest"), "Spitters have a distinct crest")
	tick(40)
	var shot = spitter.spit
	check(shot.visible and shot.get_node("Glob").visible, "Warn Granny and throw a glob")
	var glob_pos = shot.get_node("Glob").global_position
	game.mode = "pause"
	tick(90)
	check(shot.get_node("Glob").global_position == glob_pos, "Pause freezes a midair glob")
	game.mode = "play"
	game.hero.position.z += 2.5
	tick(45)
	check(game.health == 100 and not shot.visible, "Dodge a locked target")
	spitter.cooldown = 0
	tick(80)
	check(game.health == 100-game.CONTACT_DAMAGE[7], "Standing in the marked circle costs one hit")
	spitter.cooldown = 0
	tick(40)
	check(shot.visible, "Spitters can attack again")
	game.damage(spitter,Vector3.RIGHT,spitter.hp,1)
	check(not shot.visible, "Defeat clears a pending glob")
	game.clear_round()
	game.hero.position = origin
	var walker = put(1,origin-Vector3.RIGHT*6)
	var start = walker.node.position
	tick(1)
	var normal = start.distance_to(walker.node.position)
	var disco = put(8,start+Vector3.BACK*2)
	check(disco.node.has_node("Body/Chest/Head/Headphones"), "Disco wears headphones")
	start = walker.node.position
	tick(1)
	var fast = start.distance_to(walker.node.position)
	check(fast > normal*1.3, "Disco speeds up nearby walkers")
	var second = put(8,start+Vector3.FORWARD*2)
	start = walker.node.position
	tick(1)
	check(is_equal_approx(start.distance_to(walker.node.position),fast), "Two DJs cannot stack")
	game.damage(disco,Vector3.RIGHT,disco.hp,1)
	second.node.position += Vector3.FORWARD*6
	start = walker.node.position
	tick(1)
	check(is_equal_approx(start.distance_to(walker.node.position),normal), "Leaving the beat restores normal speed")
	second.node.position = start+Vector3.BACK*2
	game.damage(second,Vector3.RIGHT,second.hp,1)
	start = walker.node.position
	tick(1)
	check(is_equal_approx(start.distance_to(walker.node.position),normal), "Defeated DJs grant no boost")
	quit(1 if failed else 0)
