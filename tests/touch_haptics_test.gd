extends SceneTree

# Run with -- --touch-preview.
var game
var pulses := []
var now := 0
var failed := false

func _initialize():
	run.call_deferred()

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func fresh():
	now += 5000
	pulses.clear()

func strongest():
	return pulses.map(func(p): return p[1]).max() if pulses else 0.0

func run():
	game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	if not "haptics" in game:
		check(false,"Missing haptics")
		quit(1)
		return
	game.armory.save_path = ""
	game.career.save_path = ""
	game.endless.save_path = ""
	game.haptics.device = func(ms,strength): pulses.append([ms,strength])
	game.haptics.clock = func(): return now
	gate()
	weapons()
	blows()
	switches()
	game.queue_free()
	await process_frame
	print("Haptics: ", "FAILED" if failed else "OK")
	quit(int(failed))

func gate():
	fresh()
	game.haptics.pulse("hurt")
	game.haptics.shot(1)
	check(pulses.size() == 1,"A shot can't interrupt a hit")
	game.haptics.pulse("burst")
	check(pulses.size() == 2,"A stronger pulse cuts through")
	now += 1000
	game.haptics.shot(1)
	check(pulses.size() == 3,"Shots return after the pulse ends")
	fresh()
	for i in 1000:
		now += 1
		game.haptics.shot(4)
	check(pulses.size() >= 5 and pulses.size() <= 15,"Rapid fire stays a rhythm, not a flood: %d" % pulses.size())

func arm(id):
	game.armory.owned = [id]
	game.armory.slots = [id]
	game.armory.active = 0
	game.start()
	game.clear_round()
	game.delay = 60.0
	fresh()

func weapons():
	var strength := {}
	for id in game.armory.GEAR:
		arm(id)
		game.step(1.0/60,Vector2.ZERO,true,false)
		check(pulses.size() == 1,"One pulse per attack with gear %d" % id)
		strength[id] = strongest()
	check(strength[4] < strength[1] and strength[1] < strength[5] and strength[5] < strength[9],
		"Heavier weapons kick harder")

func blows():
	arm(1)
	game.strike_granny(1,Vector3.RIGHT)
	var hurt = strongest()
	check(hurt > 0,"Feel a hit")
	fresh()
	game.health = 1
	game.strike_granny(3,Vector3.RIGHT)
	check(strongest() > hurt,"The last hit lands harder")
	arm(1)
	game.burst()
	check(strongest() > 0,"Feel a Jam Burst")
	arm(1)
	game.explode(5,Vector3(4,0,0),Vector3.RIGHT)
	check(strongest() > 0,"Feel an explosion")
	fresh()
	game.detonate_exploder(Vector3(6,0,0))
	check(strongest() > 0,"Feel an Exploder")
	game.add_enemy(Vector3(4,0,0),game.GARDENER)
	var boss = game.enemies.back()
	boss.rising = 0.0
	fresh()
	game.damage(boss,Vector3.RIGHT,boss.hp,1)
	check(strongest() == 1.0,"Feel a boss go down")

func switches():
	arm(1)
	game.settings.values.vibration = false
	game.burst()
	game.strike_granny(1,Vector3.RIGHT)
	check(pulses.is_empty(),"The setting stops every pulse")
	game.settings.values.vibration = true
	game.muted = true
	game.haptics.shot(1)
	check(pulses.size() == 1,"Muted play still vibrates")
	game.muted = false
	var touch = game.touch
	game.touch = null
	fresh()
	game.haptics.shot(1)
	check(pulses.is_empty(),"Desktop never vibrates")
	game.touch = touch
