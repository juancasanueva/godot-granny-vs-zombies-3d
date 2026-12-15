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
	game.health = 100
	game.shield = 0
	game.wave = 2
	game.remaining = 1

func put(kind, x):
	game.add_enemy(Vector3(x,0,0),kind)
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
	game.career = game.career.get_script().new()
	game.endless = game.endless.get_script().new()
	if game.LIFE.size() < 26:
		push_error("Missing night shift roster")
		quit(1)
		return
	game.start()
	schedule()
	firefighter()
	spider()
	magician()
	thief()
	necromancer()
	game.free()
	await create_timer(0.2).timeout
	print("Night shift: ", "FAILED" if failed else "OK")
	quit(int(failed))

func schedule():
	var debut = [3,2,4,3,4]
	for waves in game.WAVE_SETS:
		game.WAVES = waves
		var seen := {}
		for wave in range(1,5):
			reset()
			game.wave = wave
			game.remaining = game.wave_size()
			while game.remaining > 0:
				game.approach()
			check(game.enemies.size() == game.wave_size(),"No extra scheduled slots")
			for e in game.enemies:
				if not seen.has(e.kind):
					seen[e.kind] = wave
		for i in 5:
			check(seen.get(21+i) == debut[i],"Campaign debut for %d" % (21+i))
	game.WAVES = game.WAVE_SETS[0]
	game.endless.rng.seed = 190
	for wave in range(1,5):
		game.wave = wave
		var seen := {}
		for i in 500:
			seen[game.endless.pick(game)] = true
		for i in 5:
			check(seen.has(21+i) == (wave >= debut[i]),"Endless unlock for %d" % (21+i))

func firefighter():
	reset()
	var walker = put(1,4)
	game.damage(walker,Vector3.LEFT,1,1)
	var before = game.score
	game.detonate_exploder(walker.node.position)
	check(game.enemies.is_empty() and game.score == before+100,"Walker blast and bounty unchanged")
	reset()
	var e = put(21,4)
	var hp = e.hp
	var bomber = put(game.EXPLODER,5)
	game.damage(bomber,Vector3.LEFT,bomber.hp,1)
	check(e.hp == hp-0.75,"Firefighter takes quarter blast damage")
	game.damage(e,Vector3.RIGHT,1,1)
	check(e.hp == hp-1.75,"Direct hits bypass the suit")
	game.explode(5,e.node.position,Vector3.RIGHT)
	check(e.hp == hp-1.75-game.armory.GEAR[5].power*0.25,"Area damage is reduced")
	var oil = game.district.traffic.oil
	var drum = oil.drums.front()
	e.node.position = drum.node.position
	hp = e.hp
	oil.detonate(game,drum)
	check(e.hp == hp-oil.POWER*0.25,"Barrel blast is reduced too")

func spider():
	reset()
	var e = put(22,5)
	tick(6)
	var leg = e.node.get_node("Body/Chest/MiddleL")
	var before = leg.rotation
	tick(6)
	check(e.node.position.x < 4.35 and leg.rotation != before and leg.global_position.y < 1,"Fast low animated chase")
	tick(48)
	check(e.node.position.x < 2,"Spider rapidly closes the gap")
	tick(24)
	check(game.health < 100,"Spider attacks on contact")

func magician():
	reset()
	var e = put(23,6)
	tick(1)
	check(e.mark.visible and e.node.position.x == 6,"Magician warns before blinking")
	tick(36)
	check(not e.mark.visible and e.node.position.x > 2 and e.node.position.x < 4,"Short teleport")
	var after = e.node.position.x
	tick(30)
	check(not e.mark.visible and e.node.position.x > after-1,"No consecutive teleports")
	reset()
	e = put(23,6)
	tick(2)
	var block = Rect2(4,-1,0.5,2)
	game.district.add_block(block)
	tick(30)
	check(not e.mark.visible and e.node.position.x > 5,"A blocked route cancels the blink")
	game.district.remove_block(block)

func thief():
	reset()
	game.armory.cash = 42
	var e = put(24,0.5)
	tick(30)
	check(game.armory.cash == 17 and game.health == 100 and e.node.position.x > 1,"Grab once and flee")
	game.damage(e,Vector3.RIGHT,10,1)
	check(game.armory.cash == 42,"Recover exact amount")
	for wallet in [0,5,50]:
		reset()
		game.armory.cash = wallet
		var first = put(24,0.5)
		var second = put(24,-0.5)
		tick(30)
		check(game.armory.cash == 0 and second.node.position.x < -1,"Two thieves never overdraw and flee")
		game.damage(first,Vector3.RIGHT,first.hp,1)
		check(game.armory.cash == mini(wallet,25),"One refund per defeated thief")
		tick(610)
		check(game.armory.cash == mini(wallet,25) and game.enemies.is_empty() and game.loot.defeats == 1,"Escape without another theft, refund or reward")
	game.damage(put(1,5),Vector3.LEFT,10,1)
	game.remaining = 0
	game.step(1.0/60,Vector2.ZERO,false,false)
	check(game.wave == 3 and game.night.fallen.is_empty(),"Advance the wave and clear old bodies")

func necromancer():
	reset()
	var victim = put(game.SPIDER,4)
	game.damage(victim,Vector3.RIGHT,10,1)
	var score = game.score
	put(25,6)
	put(25,7)
	tick(180)
	check(game.enemies.size() == 3 and game.remaining == 1,"One revival without consuming scheduled slots")
	var risen = game.enemies.back()
	check(risen.kind == game.SPIDER and risen.get("revived",false),"Return same enemy type")
	game.damage(risen,Vector3.RIGHT,10,1)
	tick(420)
	check(game.enemies.size() == 2 and game.score == score and game.loot.defeats == 1,"No duplicate rewards or recursion")
	game.damage(put(2,3),Vector3.RIGHT,10,1)
	reset()
	put(25,6)
	tick(180)
	check(game.enemies.size() == 1,"No corpses from previous rounds")
	var caster = game.enemies.front()
	game.damage(put(1,3),Vector3.RIGHT,10,1)
	tick(110)
	check(caster.mark.visible,"Revival has a warning")
	game.damage(caster,Vector3.RIGHT,10,1)
	tick(60)
	check(game.enemies.is_empty(),"Defeating the caster interrupts the revival")
	reset()
	for kind in game.BOSSES+[game.THIEF,game.GOLDEN,game.NECROMANCER]:
		game.damage(put(kind,4),Vector3.RIGHT,game.LIFE[kind],1)
	put(25,6)
	tick(180)
	check(game.enemies.size() == 1,"No bosses, cash carriers or Necromancers revived")
	reset()
	game.endless.active = true
	game.damage(put(1,4),Vector3.RIGHT,10,1)
	put(25,6)
	tick(110)
	put(game.CLOWN,5)
	for i in game.endless.LIVE_LIMIT-3:
		put(1,-6)
	tick(60)
	check(game.enemies.size() == game.endless.LIVE_LIMIT-1,"Pending revival respects the Clown split reservation")
	game.endless.active = false
