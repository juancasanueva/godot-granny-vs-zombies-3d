extends "res://mobile/touch_controls.gd"

var safe := Rect2()
var pointer_id := -1
var _burst_duration := 0.0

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

# The cap artwork uses a 108-unit diameter, independent of the touch target.
func _cap_arc(h, center, radius, angle, spread, tint, width):
	h.draw_arc(center,radius,angle-spread,angle+spread,24,tint,width,true)
	for end in [angle-spread,angle+spread]:
		h.draw_circle(center+Vector2.RIGHT.rotated(end)*radius,width/2,tint)

func _arcade_cap(h, center, scale, face, rim, shine, shade):
	h.draw_circle(center,54*scale,h.INK)
	h.draw_circle(center,48*scale,rim)
	h.draw_circle(center+Vector2.UP*4*scale,44*scale,face)
	_cap_arc(h,center+Vector2.UP*3*scale,37*scale,-PI/2,0.86,shine,6*scale)
	_cap_arc(h,center+Vector2.UP*8*scale,43*scale,PI/2,0.54,shade,5*scale)

func _draw_auto(h):
	var center = rects.auto.get_center()
	var scale = rects.auto.size.x/108.0
	if assisted:
		scale *= 0.96
		center.y += 2*scale
		_arcade_cap(h,center,scale,h.LIME,Color("508c35"),Color("f4ffc3"),Color("95c727"))
	else:
		_arcade_cap(h,center,scale,h.GOLD,Color("bc6216"),Color("fff398"),Color("ee9c19"))
	h.label("AUTO",center+Vector2.UP*10*scale,roundi(23*scale),h.PAPER,6,h.heavy)
	h.label("ACTIVE" if assisted else "HOLD",center+Vector2.DOWN*15*scale,roundi(15*scale),h.INK,0,h.heavy)

func _draw_burst(h):
	var center = rects.burst.get_center()
	var scale = rects.burst.size.x/108.0
	var remaining = h.game.jam
	if remaining <= 0:
		_burst_duration = 0.0
		_arcade_cap(h,center,scale,h.RED,Color("a81942"),Color("ffac94"),Color("dd2443"))
		h.label("BURST",center,roundi(21*scale),h.PAPER,6,h.heavy)
		return
	# Berry Rush can shorten a cooldown and expire before the ring fills.
	_burst_duration = maxf(_burst_duration,remaining)
	var progress = 1.0-remaining/_burst_duration
	h.draw_circle(center,54*scale,h.INK)
	h.draw_circle(center,47*scale,Color("54465e"))
	if progress > 0:
		h.draw_arc(center,44*scale,-PI/2,-PI/2+TAU*progress,64,h.RED,7*scale,true)
	h.label(str(ceili(remaining)),center,roundi(48*scale),h.PAPER,3,h.heavy)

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
	_draw_auto(h)
	if show_use:
		var center = rects.interact.get_center()
		var scale = rects.interact.size.x/108.0
		_arcade_cap(h,center,scale,h.MINT,Color("128c89"),Color("c9fff1"),Color("18d8b8"))
		h.label("USE",center,roundi(28*scale),h.PAPER,6,h.heavy)
	_draw_burst(h)
