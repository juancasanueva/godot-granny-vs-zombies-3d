extends RefCounted

const RESET = Rect2(272,427,396,58)
const CANCEL = Rect2(140,365,225,60)
const HOLD = Rect2(388,365,412,60)
const SECONDS = 3.0
const DANGER = Color("ff687b")
var confirming := false
var message := ""
var held: int = KEY_NONE
var elapsed := 0.0

func stop():
	held = KEY_NONE
	elapsed = 0.0

func prompt():
	message = ""
	confirming = true
	stop()

func handle(h,event,code,click):
	var origin = h.menu.origin(h.size)
	if code == KEY_ESCAPE or (click and CANCEL.has_point(event.position-origin)):
		confirming = false
		stop()
	elif held == MOUSE_BUTTON_LEFT:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
			stop()
		elif event is InputEventMouseMotion and (not HOLD.has_point(event.position-origin) or (event.button_mask & MOUSE_BUTTON_MASK_LEFT) == 0):
			stop()
	elif held != KEY_NONE:
		if event is InputEventKey and not event.pressed and event.keycode == held:
			stop()
	elif click and HOLD.has_point(event.position-origin):
		held = MOUSE_BUTTON_LEFT
	elif code in [KEY_ENTER,KEY_KP_ENTER]:
		held = code

func step(game,dt):
	if held == KEY_NONE:
		return
	if game.mode != "title" or not confirming or not game.hud.menu.is_open or game.hud.menu.tab != game.hud.menu.DATA:
		stop()
		return
	elapsed += minf(dt,0.1)
	if elapsed >= SECONDS:
		stop()
		confirming = false
		message = game.progress_store.reset(game)

func draw(h,mouse):
	var game = h.game
	var menu = h.menu
	h.pill(Rect2(36,164,868,339),menu.ROW,18)
	if confirming:
		h.label("RESET ALL PROGRESS?",Vector2(470,218),32,DANGER,0,h.heavy)
		h.label("All your progress will be permanently deleted.",Vector2(470,276),22,h.PAPER,0)
		h.label("This action cannot be undone.",Vector2(470,309),20,menu.MUTED,0)
		h.pill(CANCEL,h.PAPER if CANCEL.has_point(mouse) else h.BLUE,15)
		h.label("CANCEL",CANCEL.get_center(),21,h.INK,0,h.heavy)
		h.pill(HOLD,DANGER.lightened(0.15) if HOLD.has_point(mouse) else DANGER,15)
		h.label("HOLD TO RESET (3s)",HOLD.get_center(),21,h.INK,0,h.heavy)
		h.pill(Rect2(388,436,412,8),h.INK,4)
		if elapsed > 0:
			h.pill(Rect2(388,436,412*elapsed/SECONDS,8),DANGER,4)
		var hint = "Esc   Cancel     •     Hold Enter or the red button for 3 seconds"
		if game.touch:
			hint = "Hold the red button for 3 seconds to reset. Lift your finger to stop."
		h.label(hint,Vector2(470,565),18,h.PAPER,0)
		return

	var stats = [["CASH","$%d" % game.armory.cash,h.LIME],["CAREER LEVEL",str(game.career.level()),h.BLUE],
		["ACHIEVEMENTS","%d / %d" % [game.career.earned(),game.career.BADGES.size()],h.GOLD]]
	for i in stats.size():
		var at = Vector2(192+i*278,231)
		h.pill(Rect2(at-Vector2(130,46),Vector2(260,92)),menu.PANEL,13)
		h.label(stats[i][0],at-Vector2(0,19),16,menu.MUTED,0)
		h.label(stats[i][1],at+Vector2(0,13),28,stats[i][2],0,h.heavy)
	h.label("Start over with $200 and the Preserver.",Vector2(470,307),21,h.PAPER,0)
	h.label("Clears weapons, ammo, upgrades, perks, drinks, outfits, companions,",Vector2(470,343),18,menu.MUTED,0)
	h.label("career stats, achievements, stars and Endless records.",Vector2(470,369),18,menu.MUTED,0)
	h.label("Your settings and controls stay the same.",Vector2(470,401),17,h.MINT,0)
	h.pill(RESET,DANGER.lightened(0.15) if RESET.has_point(mouse) else DANGER,15)
	h.label("RESET ALL PROGRESS",RESET.get_center(),22,h.INK,0,h.heavy)
	var review = "Tap Reset All Progress to review first" if game.touch else "Enter   Review reset"
	menu._left(h,message if message else review,Vector2(36,565),17,h.PAPER)
	h.pill(menu.DONE,h.PAPER if menu.DONE.has_point(mouse) else h.GOLD,16)
	h.label("DONE",menu.DONE.get_center(),23,h.INK,0,h.heavy)
