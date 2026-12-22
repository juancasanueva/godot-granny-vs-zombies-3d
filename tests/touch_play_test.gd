extends SceneTree

# Run with -- --touch-preview for the phone route, without it for desktop.
var game
var failed := false
var pad = preload("res://mobile/touch_controls.gd").new()
const DT = 1.0 / 60

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func finger(id, at, down := true):
	var event := InputEventScreenTouch.new()
	event.index = id
	event.position = at
	event.pressed = down
	root.push_input(event,true)

func tap(at):
	finger(7,at)
	finger(7,at,false)

# Use the rendered touch preview to check the raised caps, not just their hit areas.
func check_caps():
	await RenderingServer.frame_post_draw
	var image = root.get_texture().get_image()
	var pixels = Vector2(image.get_size()) / game.hud.size
	for action in ["auto","interact","burst"]:
		var rect: Rect2 = pad.rects[action]
		var center = rect.get_center() * pixels
		var radius = rect.size.y * pixels.y / 2
		var shine = image.get_pixelv(Vector2i(center + Vector2.UP * radius * 0.74))
		var face = image.get_pixelv(Vector2i(center + Vector2.UP * radius * 0.51))
		var rim = image.get_pixelv(Vector2i(center + Vector2.DOWN * radius * 0.81))
		check(shine.get_luminance() > face.get_luminance() and face.get_luminance() > rim.get_luminance(),
			action + " has a bright highlight and a darker lower rim")

func drag(at, id := 1):
	var event := InputEventScreenDrag.new()
	event.index = id
	event.position = at
	root.push_input(event,true)

func click(at):
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.position = at
	for down in [true,false]:
		event.pressed = down
		root.push_input(event,true)

func _initialize():
	call_deferred("run")

func run():
	game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	await process_frame
	var h = game.hud
	if not OS.get_cmdline_user_args().has("--touch-preview"):
		click(h.play_center())
		check(game.mode == "depot", "Desktop click still visits depot")
		quit(int(failed))
		return
	click(h.play_center())
	check(game.mode == "title", "Mouse emulation cannot double a tap")
	tap(h.about_button().get_center())
	tap(h.play_center())
	check(h.about_open and game.mode == "title", "About consumes taps over Play")
	tap(h.centered(h.ABOUT_BACK).get_center())
	tap(h.settings_button().get_center())
	tap(h.play_center())
	check(h.menu.is_open and game.mode == "title", "Settings consumes Play")
	tap(h.menu.origin(h.size)+h.menu.DONE.get_center())
	tap(h.play_center())
	check(game.mode == "depot", "Play tap visits depot")
	if failed:
		quit(1)
		return
	await process_frame
	pad.layout(root.get_visible_rect(),"depot",1)
	var buttons = [h.shop_button(),h.board_button(),h.perks_button(),h.depot_panel(-1),h.mission_button(),
		h.depot_back(),h.companions_button(),pad.rects.stick,pad.rects.interact]
	for i in game.stations.roots.size():
		buttons.append(game.stations._tag(h,i))
	for i in buttons.size():
		for j in i:
			check(not buttons[i].intersects(buttons[j]), "Depot overlap: %s vs %s" % [buttons[i],buttons[j]])
	var stick = pad.rects.stick.get_center()
	var start = game.hero.position
	finger(1,stick)
	drag(stick + Vector2.RIGHT*180)
	game._physics_process(DT)
	check((game.hero.position-start).normalized().dot(game.LOT_RIGHT)>0.999, "Screen right in depot")
	tap(h.shop_button().get_center())
	await process_frame
	tap(h.item_rect(2).get_center())
	tap(h.centered(h.CHOOSE).get_center())
	tap(h.centered(h.EXIT).get_center())
	check(game.mode == "depot" and game.armory.current() == 2, "Tap to buy and equip in armory")
	start = game.hero.position
	game._physics_process(DT)
	check(game.hero.position == start, "Shop interrupts movement")
	var corner = pad.rects.interact.get_center()
	var hub = game.stations
	# Both the Armory and Wardrobe are within reach along the left counter.
	for booth in [[Vector3(-5.4,0,0.68),"shop",game.armory.current()], [Vector3(-0.7,0,0),"perks",1]]:
		game.hero.position = game.depot.position + booth[0]
		tap(corner)
		check(game.mode == booth[1] and game.selection == booth[2] and hub.current == -1,
			"Corner opens the nearest shop: "+booth[1])
		if hub.current >= 0:
			tap(hub._back(h).get_center())
		else:
			tap(h.centered(h.EXIT).get_center())
		check(game.mode == "depot","Leave the shop without boarding")
	game.hero.position = game.depot.position + Vector3(-6.02,0,0.68)
	tap(corner)
	check(hub.current == hub.WARDROBE,"Wardrobe wins when closer than Armory")
	tap(hub._back(h).get_center())
	game.hero.position = hub.roots[hub.VENDING].global_position
	tap(corner)
	check(hub.current == hub.VENDING, "Nearby kiosk still has a corner action")
	tap(hub._back(h).get_center())
	game.hero.position = start
	tap(corner)
	check(game.mode == "depot" and game.boarding == 3 and game.hero.position == start and hub.current == -1,
		"Tapping the empty corner does not board or reopen a kiosk")
	tap(h.board_button().get_center())
	check(game.boarding < 3, "Helicopter button starts boarding")
	finger(1,stick)
	drag(stick + Vector2.LEFT*180)
	for i in 25:
		game._physics_process(DT)
	finger(1,stick,false)
	check(game.boarding == 3, "Walk off the ring to cancel boarding")
	tap(h.board_button().get_center())
	game._physics_process(3.1)
	check(game.mode == "play" and game.level == 0 and game.wave == 1, "Board Willow Park")
	if failed:
		quit(1)
		return
	await process_frame
	pad.layout(root.get_visible_rect(),"play",2)
	tap(pad.rects.slot1.get_center())
	check(game.armory.current() == 1, "Tap a loadout slot")
	for i in 50:
		game._physics_process(DT)
	check(game.aim.is_equal_approx(game.NEAR), "No mouse aiming when idle")
	start = game.hero.position
	var ammo = game.armory.ammo_left(1)
	finger(1,stick + Vector2.RIGHT*90)
	finger(2,pad.rects.auto.get_center())
	game._physics_process(DT)
	check((game.hero.position-start).normalized().dot(game.RIGHT)>0.999, "Screen right during assist")
	check(game.armory.ammo_left(1) == ammo-1 and game.aim.x < 0, "Second finger fires toward zombies")
	var pause = pad.rects.pause.get_center()
	var mouse = InputEventMouseButton.new()
	mouse.button_index = MOUSE_BUTTON_LEFT
	mouse.pressed = true
	game.settings.bindings.assign("pause",mouse)
	for interrupt in [0,Node.NOTIFICATION_WM_WINDOW_FOCUS_OUT,Node.NOTIFICATION_APPLICATION_FOCUS_OUT,Node.NOTIFICATION_APPLICATION_PAUSED]:
		if interrupt:
			finger(1,stick + Vector2.RIGHT*90)
			finger(2,pad.rects.auto.get_center())
			game.notification(interrupt)
		else:
			tap(pause)
		tap(pad.rects.burst.get_center())
		await process_frame
		check(game.mode == "pause" and game.jam == 0, "Pause blocks underlying actions")
		tap(h.size/2 + Vector2(0,64))
		drag(stick + Vector2.LEFT*180)
		start = game.hero.position
		for i in 20:
			game._physics_process(DT)
		check(game.mode == "play" and game.hero.position == start and game.armory.ammo_left(1) == ammo-1,
			"Resume drops both holds after interruption %d" % interrupt)
	# iOS can end a suspended app without another callback, even mid-wave.
	var wallet = "user://touch-armory-%d.cfg" % OS.get_process_id()
	var history = "user://touch-career-%d.cfg" % OS.get_process_id()
	game.armory.save_path = wallet
	game.career.save_path = history
	for paused in [false,true]:
		game._set_pause(paused)
		game.armory.cash += 125
		game.career.stats.kills += 3
		game.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
		var shop = load("res://armory.gd").new()
		shop.open(wallet)
		var career = load("res://career.gd").new()
		career.open(history)
		check(game.mode == "pause" and shop.cash == game.armory.cash and career.stats.kills == game.career.stats.kills,
			"Backgrounding saves the run when paused is %s" % paused)
	game.armory.save_path = ""
	game.career.save_path = ""
	for path in [wallet,history]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	game._set_pause(false)
	var aim_center = pad.rects.aim.get_center()
	ammo = game.armory.ammo_left(1)
	start = game.hero.position
	finger(1,stick + Vector2.RIGHT*90)
	finger(2,aim_center)
	game._physics_process(DT)
	check(game.armory.ammo_left(1) == ammo, "Centered aim stick does not fire")
	drag(aim_center + Vector2.UP*80,2)
	game._physics_process(DT)
	check(game.aim.is_equal_approx(-game.NEAR) and game.armory.ammo_left(1) == ammo-1,
		"Drag up to fire up while walking right")
	drag(aim_center + Vector2.LEFT*180,2)
	var cycle = ceili(game.armory.interval(1)/DT) + 1
	for i in cycle:
		game._physics_process(DT)
	check(game.aim.is_equal_approx(-game.RIGHT) and game.armory.ammo_left(1) == ammo-2,
		"Holding aim keeps firing in the new direction at the manual rate")
	finger(2,aim_center,false)
	for i in cycle:
		game._physics_process(DT)
	check(game.armory.ammo_left(1) == ammo-2 and (game.hero.position-start).normalized().dot(game.RIGHT)>0.999,
		"Releasing aim stops firing without interrupting movement")
	finger(1,stick,false)
	finger(2,aim_center + Vector2.UP*80)
	finger(3,pad.rects.auto.get_center())
	game._physics_process(DT)
	check(game.aim.is_equal_approx(-game.NEAR) and is_equal_approx(game.cooldown,game.armory.interval(1)),
		"Manual aim overrides a simultaneous Auto hold")
	finger(2,aim_center,false)
	for i in cycle:
		game._physics_process(DT)
	check(game.touch.assisted and game.cooldown > game.armory.interval(1),
		"Releasing manual aim restores the held Auto cadence")
	finger(3,pad.rects.auto.get_center(),false)
	var use = pad.rects.interact.get_center()
	check(not game.touch.can_use(game,null,{}), "USE is hidden without a target")
	tap(use)
	var crate = game.loot.crates[0]
	check(not crate.opened and game.jam == 0, "Hidden USE does nothing")
	game.hero.position = crate.node.position
	check(game.touch.can_use(game,crate,{}), "USE is available beside an unopened crate")
	if DisplayServer.get_name() != "headless":
		await check_caps()
	tap(use)
	check(not game.touch.can_use(game,crate,{}), "USE hides as soon as the crate opens")
	check(game.loot.crates[0].opened and game.jam == 0, "Interact opens crate without spending burst")
	tap(pad.rects.burst.get_center())
	check(game.jam > 0, "Separate burst action works near crate")
	tap(pause)
	tap(h.back_to_title_button().get_center())
	check(game.mode == "title", "Back to title")
	if DisplayServer.get_name() != "headless":
		game.free()
		await create_timer(0.25).timeout
	print("Touch play: ", "FAILED" if failed else "passed")
	quit(int(failed))
