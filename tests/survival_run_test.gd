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

func watch_hit(r,enemy,actor,side,damage):
	var start = r.s.pos
	var health = r.s.health
	var body = r.game.hero.get_node("Body")
	var eyes = body.get_node("Chest/Head/ClosedEyes")
	var attacker = actor.get_node("Body")
	enemy.p = start+side*.25
	enemy.face = side
	enemy.phase = 0.
	r.s.hit_at = -5.
	r.step(.02,Vector2.ZERO,false)
	var reach = attacker.position.z
	r.step(.085,Vector2.ZERO,false)
	var away = -Vector3(side.x,0,side.y)
	check(actor.global_basis.z.normalized().dot(away)>.99 and attacker.position.z>reach+.008,
		"A stopped zombie faces Granny and reaches forward as it attacks")
	check(eyes.visible and body.global_basis.y.normalized().dot(away)>.2,
		"Granny flinches away from the actual attacker")
	var frozen = [body.transform,attacker.transform]
	r.act("pause")
	r.step(.5,Vector2.ZERO,false)
	check([body.transform,attacker.transform]==frozen,"Pause freezes both hit animations")
	r.act("continue")
	r.step(.4,Vector2.ZERO,false)
	check(not eyes.visible and body.rotation.is_zero_approx() and body.scale.is_equal_approx(Vector3.ONE),
		"Granny recovers even with the zombie still in contact")
	check(r.s.pos==start and is_equal_approx(r.s.health,health-damage),
		"Contact damage applies once without displacing Granny")

func watch_fall(r):
	var game = r.game
	var body = game.hero.get_node("Body")
	var ring = game.hero.get_node("FootRing")
	var start = r.s.pos
	var distance = game.camera.position.distance_to(r.point(start))
	r.step(.05,Vector2.ZERO,false)
	check(r.panel=="fall" and not r.live() and game.hero.visible,"Show Granny before the loss report")
	var frozen = r.s.duplicate(true)
	press(game,KEY_ENTER)
	r.act("retry")
	r.step(.27,Vector2.RIGHT,true)
	check(r.s==frozen and r.panel=="fall","No movement, combat, or early retry during the fall")
	check(body.position.y>.4 and not ring.visible and body.get_node("Chest/Head/ClosedEyes").visible,
		"Granny goes airborne with eyes shut and no ground ring")
	r.step(game.art.LAND_TIME-.32+.01,Vector2.ZERO,false)
	check(not game.effects.debris.is_empty(),"Impact raises dust")
	check((game.camera.h_offset!=0 or game.camera.v_offset!=0)==game.settings.values.shake,
		"Landing respects the camera shake setting")
	r.step(.32,Vector2.ZERO,false)
	check(game.camera.position.distance_to(r.point(start)) < distance*.8,"Camera pushes in on Granny")
	check(r.panel=="fall" and absf(body.global_basis.y.y)<.15,"Stay on the ground before showing the report")
	r.step(game.art.DOWN_TIME-game.art.LAND_TIME-.32,Vector2.ZERO,false)
	check(r.panel=="lost" and r.s==frozen and game.effects.debris.is_empty(),"Loss follows the settled pose")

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
	var normal_distance = game.camera.position.distance_to(game.hero.position)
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
	watch_hit(r,r.s.enemies[0],r.patrol.visuals.views[0].actor,Vector2.RIGHT,21)
	visit(r,"beacon")
	check(r.s.countdown<0 and not r.message.is_empty(),"Early visit explains missing radio")
	visit(r,"police")
	check(r.s.contact and not r.s.has("siege"),"Radio works without inventory and leaves Granny unarmed")
	visit(r,"beacon")
	check(r.s.countdown==90 and r.s.has("siege"),"One countdown and one siege")
	if failed:
		quit(1)
		return
	r.step(0.1,Vector2.ZERO,false)
	visit(r,"beacon")
	check(r.s.countdown<90 and r.s.countdown>89,"Beacon cannot restart")
	press(game,KEY_SPACE)
	r.s.pos = r.s.siege.crate
	r.act("use")
	r.step(.02,Vector2.ZERO,false)
	check(r.s.siege.shots.is_empty(),"No auto fire inherited from before pickup")
	press(game,KEY_3)
	var supplies = r.s.siege.duplicate(true)
	check(supplies.armed and supplies.slot==2 and supplies.mobs.is_empty(),"Take supplies and switch slots before the horde")
	r.s.enemies[0].state = "chasing"
	r.s.sounds.append({p=r.s.pos,radius=3.0,kind="search"})
	press(game,KEY_ESCAPE)
	r.step(6.,Vector2.ZERO,false)
	check(r.panel=="pause" and r.s.siege==supplies,"Pause freezes preparation")
	r.act("save")
	check(game.mode=="title" and game.hero.get_node("Body/Chest/Grip").get_children().any(func(prop):return prop.visible),"Return to armed title")
	press(game,KEY_S)
	r = game.survival
	r.journal = r.journal.get_script().new(prefix)
	r.act("resume")
	check(r.s.contact and r.s.countdown>89 and r.s.countdown<90 and r.s.enemies[0].state=="chasing"
		and r.s.siege==supplies and not r.s.sounds.is_empty() and r.journal.read_run().is_empty(),"Exact one-use restoration")
	r.s.countdown=84.
	r.step(.03,Vector2.ZERO,false)
	game._unhandled_input(click)
	r.step(.03,Vector2.ZERO,false)
	var assault = r.s.siege.duplicate(true)
	check(assault.mobs.size()==2 and assault.shots.size()==1,"Live stair wave and projectile")
	r.interrupt(true)
	r.act("title")
	press(game,KEY_S)
	r = game.survival
	r.journal = r.journal.get_script().new(prefix)
	r.act("resume")
	check(r.s.siege==assault and not r.ui.fire and not r.siege_view.opening,
		"Resume mid-wave with no restock, held input or opening strike")
	# Let the restored Pepper Pop burst against the vent before staging the hit.
	r.step(.06,Vector2.ZERO,false)
	check(r.s.siege.shots.is_empty() and not r.s.siege.effects.is_empty(),"Restored shot continues")
	watch_hit(r,r.s.siege.mobs[0],r.siege_view.walkers[0],Vector2.LEFT,12)
	r.s.health=1.0
	r.s.hit_at=-5.0
	r.s.siege.mobs[0].p=r.s.pos-Vector2.RIGHT*.45
	r.s.siege.mobs[0].face=Vector2.RIGHT
	game.settings.values.shake=true
	watch_fall(r)
	check(game.hero.get_node("Body").global_basis.y.x>.9,"Fall away from the lethal hit")
	check(r.panel=="lost" and r.journal.profile.extractions==0,"Death before boarding loses")
	r.act("retry")
	check(game.hero.get_node("Body").rotation.is_zero_approx() and not game.hero.get_node("Body/Chest/Head/ClosedEyes").visible
		and game.hero.get_node("FootRing").visible==game.settings.values.ground_indicators
		and game.hero.get_node("FootShadow").position.is_equal_approx(Vector3.UP*.038),"Retry restores Granny and her shadow")
	check(is_equal_approx(game.camera.position.distance_to(game.hero.position),normal_distance)
		and game.camera.h_offset==0 and game.camera.v_offset==0,
		"Retry restores the normal view")
	check(r.s.countdown<0 and not r.s.contact and r.s.pos==r.town.start and not r.s.has("siege")
		and not game.hero.get_node("Body/Chest/Grip").get_children().any(func(prop):return prop.visible),
		"Normal restores the initial unarmed snapshot")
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
			r.step(game.art.DOWN_TIME,Vector2.ZERO,false)
			check(r.panel=="lost" and game.hero.visible and not r.stage.marker.visible,"Death in a refuge reveals Granny")
			r.act("retry")
			check(r.s.refuge==id and r.s.health==58 and r.s.bag.Apple==1 and r.s.drops.is_empty(),"Checkpoint restores the entire moment")
			r.act("use")
			break
	check(r.s.refuge=="","Leave refuge")
	visit(r,"police")
	visit(r,"beacon")
	r.s.pos = r.s.siege.crate
	r.act("use")
	r.s.pos = r.town.sites.board.p
	r.s.countdown = 84.
	r.step(.02,Vector2.ZERO,false)
	var z = r.s.siege
	z.mobs[0].p = r.s.pos+Vector2.RIGHT*3
	z.mobs[1].p = r.s.pos+Vector2.LEFT*2
	var stock = z.ammo[0]
	press(game,KEY_SPACE)
	r.tick(.02)
	check(z.ammo[0]==stock-1 and r.s.face.x<-.99,"Space targets the closest visible zombie")
	r.tick(.11)
	check(z.ammo[0]==stock-1,"Auto uses Play's slower cadence")
	r.tick(.04)
	check(z.ammo[0]==stock-2 and r.s.face.x>.99,"Hold to fire again and reacquire a target")
	var release = InputEventKey.new()
	release.keycode = KEY_SPACE
	game._unhandled_input(release)
	r.tick(.2)
	check(z.ammo[0]==stock-2,"Release Space to stop firing")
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
	game.settings.values.shake=false
	watch_fall(r)
	check(r.panel=="lost" and r.checkpoint.is_empty(),"No Hardcore checkpoint")
	r.act("retry")
	check(r.s.run_seed!=414 and r.s.hard,"Hardcore restarts with a new seed")
	r.act("continue")
	r.s.health=1.
	r.s.enemies[0].p=r.s.pos+Vector2.RIGHT*.45
	var last_attacker = r.patrol.visuals.views[0].actor
	r.step(.01,Vector2.ZERO,false)
	var pull = last_attacker.get_node("Body").position.z
	r.step(.075,Vector2.ZERO,false)
	check(r.panel=="fall" and last_attacker.is_visible_in_tree() and last_attacker.get_node("Body").position.z>pull+.2,
		"A lethal patrol swipe completes while Granny starts falling")
	r.step(game.art.DOWN_TIME,Vector2.ZERO,false)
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
