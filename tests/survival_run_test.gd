extends SceneTree

var failed := false

func _initialize():
	run.call_deferred()

func check(ok,rule):
	if not ok:
		push_error(rule)
		failed = true

func press(game,code):
	var e = InputEventKey.new()
	e.pressed = true
	e.keycode = code
	game._unhandled_input(e)

func visit(r,id):
	r.s.pos = r.town.sites[id].p
	r.act("use")

func run():
	var game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	var wallet = game.armory.cash
	var records = game.endless.get("records")
	press(game,KEY_S)
	if not game.mode=="survival":
		push_error("S on the title opens Survival")
		quit(1)
		return
	var r = game.survival
	var prefix = "user://run_test_%d" % Time.get_ticks_usec()
	r.journal = r.journal.get_script().new(prefix)
	r.begin(false,413)
	r.act("continue")
	check(r.s.pos == r.town.start and game.hero.get_node("Body/Chest/Grip").get_children().all(func(prop):return not prop.visible),"Home, no gear")
	check(game.enemies.is_empty() and not game.endless.active,"No wave lifecycle")
	for k in [KEY_SPACE,KEY_1,KEY_2,KEY_3,KEY_4]:
		press(game,k)
	var click = InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	game._unhandled_input(click)
	check(game.shots.is_empty() and game.armory.cash==wallet,"No inherited combat")
	r.step(0.1,Vector2.ZERO,false)
	var before = r.s.duplicate(true)
	var storm = game.weather.elapsed
	press(game,KEY_B)
	game._physics_process(3.0)
	check(r.panel=="bag" and before==r.s and storm==game.weather.elapsed,"Bag pauses entire simulation")
	press(game,KEY_ESCAPE)
	visit(r,"beacon")
	check(r.s.countdown<0 and not r.message.is_empty(),"Early visit explains missing radio")
	visit(r,"police")
	check(r.s.contact,"Police radio works without inventory")
	visit(r,"beacon")
	check(r.s.countdown==90,"One countdown")
	r.step(0.1,Vector2.ZERO,false)
	visit(r,"beacon")
	check(r.s.countdown<90 and r.s.countdown>89,"Beacon cannot restart")
	r.s.enemies[0].state = "chasing"
	r.s.sounds.append({p=r.s.pos,radius=3.0,kind="search"})
	press(game,KEY_ESCAPE)
	check(r.panel=="pause","Pause")
	r.act("save")
	check(game.mode=="title" and game.hero.get_node("Body/Chest/Grip").get_children().any(func(prop):return prop.visible),"Return to armed title")
	press(game,KEY_S)
	r = game.survival
	r.journal = r.journal.get_script().new(prefix)
	r.act("resume")
	check(r.s.contact and r.s.countdown>89 and r.s.countdown<90 and r.s.enemies[0].state=="chasing"
		and not r.s.sounds.is_empty() and r.journal.read_run().is_empty(),"Exact one-use restoration")
	r.s.health=0.0
	r.step(.1,Vector2.ZERO,false)
	check(r.panel=="lost" and r.journal.profile.extractions==0,"Death before boarding loses")
	r.act("retry")
	check(r.s.countdown<0 and not r.s.contact and r.s.pos==r.town.start,"Normal restores the initial snapshot")
	for id in r.town.sites:
		if r.town.sites[id].kind=="safe":
			r.s.enemies[0].state = "chasing"
			visit(r,id)
			check(r.s.refuge=="","No chase into refuge")
			r.s.enemies[0].state = "patrol"
			r.s.health = 58.0
			r.s.bag.Apple = 1
			visit(r,id)
			check(r.s.refuge==id,"Enter the marked refuge")
			r.kit.drop(r.s,"Apple")
			r.s.health = 0.0
			r.step(.1,Vector2.ZERO,false)
			r.act("retry")
			check(r.s.refuge==id and r.s.health==58 and r.s.bag.Apple==1 and r.s.drops.is_empty(),"Checkpoint restores the entire moment")
			r.act("use")
			break
	check(r.s.refuge=="","Leave refuge")
	visit(r,"police")
	visit(r,"beacon")
	r.s.countdown = .05
	r.step(.1,Vector2.ZERO,false)
	check(not r.s.won and r.s.countdown==0,"Landing is not extraction")
	visit(r,"board")
	r.act("use")
	check(r.panel=="flight" and r.s.won,"Board alive")
	r.step(8.0,Vector2.ZERO,false)
	check(r.panel=="results" and r.journal.profile.extractions==1,"Exactly one flight")
	r.act("title")
	press(game,KEY_S)
	r=game.survival
	r.journal = r.journal.get_script().new(prefix)
	r.begin(true,414)
	r.act("continue")
	game._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	var suspended = r.journal.read_run()
	check(r.panel=="pause" and suspended.get("current",{})==r.s,"Interruption suspends Hardcore")
	r.act("continue")
	check(r.panel=="play" and r.journal.read_run().is_empty(),"Continuing retires the interrupted run")
	r.act("save")
	press(game,KEY_S)
	r = game.survival
	r.journal = r.journal.get_script().new(prefix)
	r.act("resume")
	check(r.s.hard and r.s.run_seed==414 and not r.journal.read_run(),"Resume Hardcore once")
	r.s.health=0.0
	r.step(.1,Vector2.ZERO,false)
	check(r.panel=="lost" and r.checkpoint.is_empty(),"No Hardcore checkpoint")
	r.act("retry")
	check(r.s.run_seed!=414 and r.s.hard,"Hardcore restarts with a new seed")
	r.act("menu")
	r.act("outfit")
	check(r.journal.get_script().new(prefix).profile.outfit=="Rescue red","Keep the chosen outfit across sessions")
	r.act("title")
	press(game,KEY_E)
	check(game.mode=="depot" and game.endless.active and game.endless.get("records")==records,"Endless still works")
	game.title()
	press(game,KEY_ENTER)
	check(game.mode=="depot" and not game.endless.active and game.armory.cash==wallet,"Play still works")
	print("Survival lifecycle: ","FAILED" if failed else "OK")
	quit(int(failed))
