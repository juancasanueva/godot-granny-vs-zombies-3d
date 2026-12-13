extends SceneTree

const DT = 1.0 / 60
const VIEWS = [Vector2i(1560,720), Vector2i(1280,960)]
const District = preload("res://district.gd")
var game
var route := ""
var failed := false

func _initialize():
	run.call_deferred()

func check(ok, rule):
	if not ok:
		push_error(route + ": " + rule)
		failed = true
	return ok

func finger(id, at, down := true):
	var event := InputEventScreenTouch.new()
	event.index = id
	event.position = at
	event.pressed = down
	root.push_input(event,true)

func tap(at):
	finger(3,at)
	finger(3,at,false)

func run():
	if DisplayServer.get_name() != "headless" or "--touch-preview" not in OS.get_cmdline_user_args():
		print("Touch districts: skipped (requires --headless and -- --touch-preview)")
		quit()
		return
	var scene = load("res://street.tscn")
	for view in VIEWS:
		root.size = view
		for level in District.LEVELS.size():
			route = "%s %s" % [view,District.LEVELS[level].title]
			# Fresh starter loadout for each route, without refilling between waves.
			game = scene.instantiate()
			root.add_child(game)
			game.set_physics_process(false)
			await process_frame
			if check(root.get_visible_rect().size == Vector2(view) and game.hud.size == Vector2(view),
					"Expected landscape viewport and full-size HUD"):
				await traverse(level)
			game.queue_free()
			await process_frame
	print("Touch districts: ", "FAILED" if failed else "passed")
	quit(int(failed))

func traverse(level):
	var h = game.hud
	if not check(game.mode == "title" and game.touch != null, "Touch title"):
		return
	tap(h.play_center())
	if not check(game.mode == "depot" and not game.endless.active, "Play enters campaign depot"):
		return
	await process_frame
	for i in level:
		tap(h.level_arrow(1).get_center())
		if not check(game.level == i+1, "Select district %d" % (i+1)):
			return
	tap(h.board_button().get_center())
	for tick in 4*60:
		if game.mode != "depot":
			break
		game._physics_process(DT)
	if not check(game.mode == "play" and game.level == level and game.district.index == level
			and game.wave == 1, "Board selected district on wave one"):
		return
	# Let the initial group emerge before testing Auto against a live target.
	for tick in 50:
		game._physics_process(DT)
	var rects = game.touch.rects
	if not check(rects.has_all(["stick","auto","pause"]), "Play controls available"):
		return
	for rect in rects.values():
		check(root.get_visible_rect().encloses(rect), "Off-screen control: %s" % rect)
	var right = rects.stick.get_center() + Vector2.RIGHT*90
	var assist = rects.auto.get_center()
	var start = game.hero.position
	var gear = game.armory.current()
	var ammo = game.armory.ammo_left(gear)
	finger(1,right)
	finger(2,assist)
	game._physics_process(DT)
	check((game.hero.position-start).normalized().dot(game.RIGHT) > 0.999, "Stick moves right")
	check(game.touch.assisted and game.aim.x < 0 and game.armory.ammo_left(gear) == ammo-1,
		"Auto targets and fires while moving")
	tap(rects.pause.get_center())
	if not check(game.mode == "pause", "Pause while holding both controls"):
		return
	tap(h.action_rect().get_center())
	start = game.hero.position
	for tick in 20:
		game._physics_process(DT)
	check(game.mode == "play" and game.hero.position == start and game.armory.ammo_left(gear) == ammo-1
		and not game.touch.assisted and game.touch.arrows == Vector2.ZERO, "Resume drops both holds")
	finger(1,right,false)
	finger(2,assist,false)
	finger(2,assist)
	for tick in 30*60:
		if game.mode != "play" or game.wave != 1 or game.health <= 0:
			break
		game._physics_process(DT)
	finger(2,assist,false)
	if not check(game.mode == "play" and game.wave == 2 and game.health > 0,
			"First wave not cleared: %s wave %d HP %d" % [game.mode,game.wave,game.health]):
		return
	check(not game.touch.assisted, "Release stops Auto")
	tap(rects.pause.get_center())
	tap(h.back_to_title_button().get_center())
	if check(game.mode == "title", "Return to title"):
		print(route, ": reached wave 2 and returned to title")
