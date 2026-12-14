extends "res://mobile/touch_controls.gd"

var safe := Rect2()
var pointer_id := -1

func sync(game):
	var view = game.get_viewport()
	var previous = safe
	safe = view.get_visible_rect()
	if OS.has_feature("ios"):
		var pixels = Rect2(DisplayServer.get_display_safe_area())
		var inset = safe.intersection(view.get_screen_transform().affine_inverse() * pixels)
		if inset.has_area():
			safe = inset
	if previous != safe and pointer_id != -1:
		interrupt(game.hud)
	var mode = game.mode
	if game.companions.is_open or game.stations.current >= 0 or (mode == "play" and game.health <= 0):
		mode = ""
	layout(safe,mode,game.armory.slots.size())

func interrupt(h):
	reset()
	h.menu.data.stop()
	h.menu.dragging = false
	h.book.dragging = false

func reset():
	super.reset()
	pointer_id = -1

# Secondary panels expect a single pointer, including releases for sliders
# and the hold-to-confirm dialog. Never let a stale drag start a press.
func menu_pointer(event):
	if event is InputEventScreenDrag:
		if event.index != pointer_id:
			return null
		var motion := InputEventMouseMotion.new()
		motion.position = event.position
		motion.relative = event.relative
		motion.button_mask = MOUSE_BUTTON_MASK_LEFT
		return motion
	var down = event.pressed and not event.canceled
	if down and pointer_id == -1:
		pointer_id = event.index
	elif down or pointer_id != event.index:
		return null
	else:
		pointer_id = -1
	var click := InputEventMouseButton.new()
	click.position = event.position
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = down
	return click

func draw_stick(h, aiming := false):
	var stick = rects.aim if aiming else rects.stick
	var offset = aim if aiming else arrows
	var center = stick.get_center()
	var radius = stick.size.x/2
	h.draw_circle(center,radius,Color(h.INK,0.52))
	h.draw_arc(center,radius-4,0,TAU,64,Color(h.PAPER,0.66),4,true)
	for i in 4:
		var d = Vector2.RIGHT.rotated(i*PI/2)
		h.draw_line(center+d*radius*0.76,center+d*radius*0.9,h.PAPER,6,true)
	var knob = center + offset*radius*0.58
	h.draw_circle(knob,radius*0.4,h.INK)
	if aiming:
		h.draw_circle(knob,radius*0.36,h.LIME if aim else h.GOLD)
		h.draw_arc(knob,radius*0.16,0,TAU,32,h.INK,4,true)
		for i in 4:
			var tick = Vector2.RIGHT.rotated(i*PI/2)*radius
			h.draw_line(knob+tick*0.1,knob+tick*0.25,h.INK,4,true)
	else:
		h.draw_circle(knob,radius*0.36,h.BLUE if arrows else h.PAPER)
		h.star(knob,radius*0.21,h.INK)

# Resolve the same nearby counter for drawing and tapping, including the
# overlap between the Armory and Wardrobe.
func depot_action(game) -> Dictionary:
	var stations = game.stations
	var nearest = stations._nearest(game)
	var distance = stations.INTERACT_RANGE
	if nearest >= 0:
		distance = game.hero.position.distance_to(stations.roots[nearest].global_position)
	var local = game.hero.position - game.depot.position
	var armory = local.distance_to(game.depot.WEAPONS)
	var perks = local.distance_to(game.depot.PERKS)
	if armory < distance and armory <= perks:
		return {key=KEY_E, title="ARMORY", tint=game.hud.GOLD}
	if perks < distance:
		return {key=KEY_F, title="PERKS", tint=Color("d4a3ff")}
	if nearest >= 0:
		return {key=stations.KEYS[nearest], title=stations.NAMES[nearest].to_upper(), tint=stations.COLORS[nearest]}
	return {}

func draw_depot(h):
	draw_stick(h)
	var game = h.game
	if game.boarding < 3:
		return
	var stations = game.stations
	h.chip(h.shop_button(),"ARMORY",h.GOLD)
	h.chip(h.perks_button(),"PERKS",Color("d4a3ff"))
	h.chip(h.board_button(),"BOARD",h.BLUE)
	for i in stations.roots.size():
		var box = stations._tag(h,i)
		h.pill(box,Color("211931ed"),12)
		h.label(stations.NAMES[i].to_upper(),box.get_center(),18,stations.COLORS[i],0,h.heavy)
	var target = depot_action(game)
	if target.is_empty():
		return
	var action = rects.interact
	h.pill(action,h.INK,40)
	h.pill(action.grow(-5),target.tint,36)
	h.label(target.title,action.get_center(),19,h.INK,0,h.heavy)

# Nearby targets can still provide feedback while opening or after use.
func can_use(game, crate, target) -> bool:
	if crate:
		return not crate.opened
	if not target or target.title.is_empty():
		return false
	if target.has("garage"):
		var house = game.district.interiors.house
		return not house._opening or not house._occupied(game)
	if target.action == target.room.bookcase:
		return not target.room._occupied(game,target.room.track)
	return not target.action.open

func draw_play(h, show_use):
	draw_stick(h)
	draw_stick(h,true)
	var game = h.game
	var shop = game.armory
	var pause = rects.pause
	h.pill(pause,Color("19142aea"),22)
	for side in [-1,1]:
		h.pill(Rect2(pause.get_center()+Vector2(side*13-7,-21),Vector2(14,42)),h.PAPER,4)
	for i in shop.slots.size():
		var box = rects["slot%d" % (i+1)]
		var id = shop.slots[i]
		var count = shop.ammo_left(id)
		h.pill(box,h.GOLD if i == shop.active else Color("615974"),18)
		h.pill(box.grow(-5),h.INK,15)
		h.icon(id,box.get_center()-Vector2(0,12),box.size.x*0.83)
		h.label(str(count),box.get_center()+Vector2(0,26),21,h.PAPER if count else h.RED,2,h.heavy)
	var hand = rects.auto.get_center()
	var radius = rects.auto.size.x/2
	h.draw_circle(hand,radius,h.INK)
	h.draw_circle(hand,radius-6,h.LIME if assisted else h.GOLD)
	h.label("AUTO",hand-Vector2(0,10),24,h.INK,0,h.heavy)
	h.label("ACTIVE" if assisted else "HOLD",hand+Vector2(0,16),16,h.INK,0,h.heavy)
	if show_use:
		var use = rects.interact
		h.pill(use,h.INK,30)
		h.pill(use.grow(-5),h.MINT,26)
		h.label("USE",use.get_center(),22,h.INK,0,h.heavy)
	var jam = rects.burst.get_center()
	h.draw_circle(jam,rects.burst.size.x/2,h.INK)
	h.star(jam,rects.burst.size.x*0.47,h.RED if game.jam <= 0 else Color("615974"),9)
	h.label(str(ceili(game.jam)) if game.jam > 0 else "BURST",jam,20,h.PAPER,3,h.heavy)
