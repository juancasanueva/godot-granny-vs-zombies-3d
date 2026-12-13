extends SceneTree

var game
var failed := false

func check(ok, rule):
	if not ok:
		failed = true
		push_error(rule)

func key(code):
	var event = InputEventKey.new()
	event.keycode = code
	event.pressed = true
	game._unhandled_input(event)

func click(pos):
	var event = InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.position = pos
	event.pressed = true
	game._unhandled_input(event)

func _initialize():
	run.call_deferred()

func run():
	game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.visit_depot()
	var hub = game.stations
	var m = game.mission
	key(KEY_B)
	if not hub.has_method("extra_rect"):
		push_error("Missing secondary mission control")
		game.free()
		quit(1)
		return
	check(hub.daily_hint(game).contains(m.TITLES[m.daily.target(m.daily.today(),m.OFF)]),"Daily feature identified")
	game.career.stats.daily_day = m.daily.today()
	check(hub.daily_hint(game).contains("Claimed"),"Daily claim status")
	key(KEY_SPACE)
	check(m.extra == m.OFF and hub.current == hub.BOARD,"Cannot duplicate primary")
	key(KEY_DOWN)
	key(KEY_SPACE)
	check(m.choice == m.RESCUE and m.extra == m.DEFEND and hub.current == -1,"Space selects the second objective")
	check(hub.displays.highlights[m.DEFEND].visible and hub.displays.highlights[m.RESCUE].visible,"Both notes highlighted")
	key(KEY_TAB)
	check(m.choice == m.DEFEND and m.extra == m.RESCUE,"Cycling swaps slots rather than duplicating")
	key(KEY_B)
	click(hub.row_rect(game.hud,m.ESCORT).get_center())
	click(hub.extra_rect(game.hud).get_center())
	check(m.extra == m.ESCORT and m.choice == m.DEFEND,"Mouse replaces second contract")
	key(KEY_B)
	click(hub.row_rect(game.hud,m.ESCORT).get_center())
	key(KEY_SPACE)
	check(m.extra == m.OFF,"Selecting the same extra removes it")
	key(KEY_B)
	key(KEY_DOWN)
	key(KEY_SPACE)
	key(KEY_B)
	click(hub.row_rect(game.hud,m.OFF).get_center())
	key(KEY_ENTER)
	check(m.choice==m.OFF and m.extra==m.OFF,"No mission clears both")
	game.endless.active = true
	key(KEY_B)
	key(KEY_DOWN)
	key(KEY_SPACE)
	check(m.extra==m.OFF and hub.current==hub.BOARD,"No side selection in Endless")
	game.free()
	await create_timer(0.25).timeout
	print("Mission board: ","FAILED" if failed else "OK")
	quit(int(failed))
