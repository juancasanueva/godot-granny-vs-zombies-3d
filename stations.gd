extends RefCounted

enum { WARDROBE, VENDING, BOARD, TROPHIES }
const NAMES = ["Wardrobe", "Soda Pop", "Missions", "Trophies"]
const KEYS = [KEY_G, KEY_V, KEY_B, KEY_T]
const SHORTCUTS = ["G", "V", "B", "T"]
const COLORS = [Color("ff94ce"),Color("82ddff"),Color("53ebbf"),Color("ffce46")]

var wardrobe = preload("res://wardrobe.gd").new()
var vending = preload("res://vending.gd").new()
var displays = preload("res://depot_displays.gd").new()
var roots := []
var current := -1
var cursor := 0
var _return_pose: Transform3D

func build(depot):
	for i in NAMES.size():
		var side = -1 if i < 2 else 1
		var kiosk = depot.art.group(depot,Vector3(side*7.62,0,0.68 + (i%2)*3.15))
		kiosk.name = NAMES[i]
		kiosk.rotation.y = -side*0.94
		roots.append(kiosk)
		depot.art.light(kiosk,Vector3(0,2.1,1.05),COLORS[i].to_html(false),1.04,3.8)
	wardrobe.build(roots[WARDROBE],depot.art)
	vending.build(roots[VENDING],depot.art)
	displays.build_board(roots[BOARD],depot.art)
	displays.build_cabinet(roots[TROPHIES],depot.art)

func refresh(game):
	displays.refresh(game.mission,game.career,game.endless.active)
	vending.restore(game.armory)

func _tag(h,i):
	var top = h.game.camera.unproject_position(roots[i].global_position+Vector3.UP*2.7)
	return Rect2(top-Vector2(78,36),Vector2(156,34))

func _hit(game,point,i):
	var kiosk = roots[i]
	var normal = kiosk.basis.z
	var front = kiosk.global_position + normal*0.35
	var cam = game.camera
	var hit = Plane(normal,normal.dot(front)).intersects_ray(cam.project_ray_origin(point),cam.project_ray_normal(point))
	return hit != null and absf(kiosk.basis.x.dot(hit-front)) < 1.24 and hit.y >= 0 and hit.y < 2.7

func interact(game,code,click,point):
	var id = KEYS.find(code)
	if click:
		id = _pick(game,point)
	elif code == KEY_SPACE:
		id = _nearest(game)
	if id < 0:
		return false
	refresh(game)
	current = id
	cursor = [wardrobe.equipped,maxi(vending.queued,0),game.mission.choice,0][id]
	_return_pose = game.hero.transform
	game.hero.visible = current == WARDROBE
	focus(game)
	game.sound("ready")
	return true

func _pick(game,point):
	# A foreground label can cover the stand behind it.
	for i in roots.size():
		if _tag(game.hud,i).has_point(point):
			return i
	for i in [VENDING,TROPHIES,WARDROBE,BOARD]:
		if _hit(game,point,i):
			return i
	return -1

func _nearest(game):
	var closest = -1
	var distance = 2.25
	for i in roots.size():
		var gap = game.hero.position.distance_to(roots[i].global_position)
		if gap < distance:
			closest = i
			distance = gap
	return closest

func focus(game):
	var kiosk = roots[current]
	var span = 4.65 if current == WARDROBE else 4.3
	var aspect = game.get_viewport().get_visible_rect().size.aspect()
	var offset = span * maxf(1.7,aspect) * 0.21
	var center = kiosk.global_position + Vector3.UP*1.35
	if current == WARDROBE:
		game.hero.position = kiosk.global_position + kiosk.basis.z*1.72 + kiosk.basis.x*0.86
		game.hero.rotation.y = kiosk.rotation.y + sin(game.clock*1.7)*0.45
		game.art.pose(game.hero,game.clock*2.6,0.1,0,0)
		center += kiosk.basis.z*1.2 + kiosk.basis.x*0.44
	game.follow.position = center - Vector3.UP*1.35
	game.frame_camera(center+kiosk.basis.x*offset,kiosk.basis.z,13.0,span,1.7)

func close(game):
	if current < 0:
		return
	if current == WARDROBE and cursor != wardrobe.equipped:
		wardrobe.preview(wardrobe.equipped,game.hero)
	game.hero.transform = _return_pose
	game.hero.visible = true
	game.follow.position = game.hero.position
	current = -1
	game.fit_camera()

func _count(game):
	return [wardrobe.OUTFITS.size(),vending.DRINKS.size(),game.mission.TITLES.size(),game.career.BADGES.size()][current]

func _select(game,id):
	cursor = id
	if current == WARDROBE:
		wardrobe.preview(cursor,game.hero)

func _confirm(game):
	var accepted = true
	match current:
		WARDROBE:
			accepted = wardrobe.equip(cursor,game.career,game.hero)
		VENDING:
			accepted = vending.buy(cursor,game.armory)
		BOARD:
			accepted = displays.select_mission(cursor,game.mission,game.career,game.endless.active)
	game.sound("ready" if accepted else "hurt")
	if accepted:
		close(game)

func handle(game,code,click,point):
	var h = game.hud
	if code == KEY_ESCAPE or code == KEYS[current] or (click and _back(h).has_point(point)):
		close(game)
	elif code in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE] or (click and confirm_rect(h).has_point(point)):
		_confirm(game)
	elif code in [KEY_UP,KEY_LEFT,KEY_DOWN,KEY_RIGHT,KEY_TAB]:
		var move = -1 if code in [KEY_UP,KEY_LEFT] else 1
		_select(game,posmod(cursor+move,_count(game)))
	elif click:
		for i in _count(game):
			if row_rect(h,i).has_point(point):
				_select(game,i)
				break

func draw_tags(h):
	var game = h.game
	var nearby = _nearest(game)
	var under_mouse = _pick(game,h.get_local_mouse_position())
	for i in roots.size():
		var rect = _tag(h,i)
		var highlighted = nearby == i or under_mouse == i
		var tint = COLORS[i]
		h.pill(rect.grow(2),h.INK,12)
		h.pill(rect,tint if highlighted else Color("211931ed"),11)
		h.pill(Rect2(rect.position+Vector2(5,4),Vector2(28,26)),tint,8)
		h.label(SHORTCUTS[i],rect.position+Vector2(19,17),16,h.INK,0,h.heavy)
		h.label(NAMES[i].to_upper(),rect.get_center()+Vector2(14,0),15,h.INK if highlighted else tint,0,h.heavy)
	if nearby >= 0:
		h.label("Space   •   " + NAMES[nearby],Vector2(h.size.x/2,h.size.y-121),20,COLORS[nearby])
	else:
		h.label("Mouse to face   •   W/S forward & back   •   A/D strafe   •   Step into the blue ring",Vector2(h.size.x/2,h.size.y-121),19)
	if vending.queued >= 0:
		var soda = vending.DRINKS[vending.queued]
		h.label("%s  •  Ready" % soda.title,Vector2(144,149),17,Color(soda.tint))

func draw_timer(h):
	if vending.active < 0:
		return
	var soda = vending.DRINKS[vending.active]
	var tint = Color(soda.tint)
	var y = 216 if h.game.mission.active or h.game.mission.notice > 0 else 132
	h.pill(Rect2(18,y,219,43),Color("19142aea"),12)
	h.label(soda.title.to_upper(),Vector2(94,y+18),16,tint,0,h.heavy)
	h.label("%ds" % ceili(vending.remaining),Vector2(198,y+18),18,h.PAPER,0)
	h.pill(Rect2(29,y+32,197*vending.remaining/soda.duration,4),tint,2)

func _center(h):
	return Vector2(h.size.x*0.72,h.size.y/2)

func row_rect(h,i):
	var step = 424.0 / _count(h.game)
	return Rect2(_center(h)+Vector2(-237,-203+i*step),Vector2(474,step-6))

func _back(h):
	return Rect2(_center(h)+Vector2(-237,236),Vector2(124,48))

func confirm_rect(h):
	return Rect2(_center(h)+Vector2(-97,236),Vector2(334,48))

func _entry(game,i):
	match current:
		WARDROBE:
			var look = wardrobe.OUTFITS[i]
			var tag = "EQUIPPED" if i == wardrobe.equipped else "OWNED" if wardrobe.unlocked(i,game.career) else "LOCKED"
			return [look.title,look.hint,tag,Color(look.tint)]
		VENDING:
			var drink = vending.DRINKS[i]
			var tag = "QUEUED" if i == vending.queued else "$%d" % drink.cost
			return [drink.title,"%s  •  %ds" % [drink.detail,drink.duration],tag,Color(drink.tint)]
		BOARD:
			var m = game.mission
			var tag = "+$%d" % m.PAY[i] if i != m.OFF else "OFF"
			return [m.TITLES[i],m.HINTS[i],tag,COLORS[BOARD]]
		_:
			var badge = game.career.BADGES[i]
			var value = game.career.value(badge)
			var earned = value >= badge.goal
			return [badge.title,badge.hint,"EARNED" if earned else "%d / %d" % [value,badge.goal],COLORS[TROPHIES] if earned else Color("a89ab6")]

func _action(game):
	match current:
		WARDROBE:
			if not wardrobe.unlocked(cursor,game.career):
				return "LOCKED"
			return "WEAR OUTFIT"
		VENDING:
			if vending.queued >= 0:
				return "DRINK QUEUED"
			var cost = vending.DRINKS[cursor].cost
			return "BUY  •  $%d" % cost if game.armory.cash >= cost else "NEED $%d" % cost
		BOARD:
			return "PLAY MODE ONLY" if game.endless.active else "SKIP MISSION" if cursor == game.mission.OFF else "TAKE MISSION"
	return "DONE"

func draw_menu(h):
	var game = h.game
	var center = _center(h)
	var colors = COLORS[current]
	var hints = ["Preview any look. Earn it to wear it.",
		"$%d   •   One drink per run. Starts on landing." % game.armory.cash,
		"Unavailable in Endless" if game.endless.active else "Selected: " + game.mission.TITLES[game.mission.choice],
		"%d of %d earned" % [game.career.earned(),game.career.BADGES.size()]]
	var frame = Rect2(center-Vector2(261,309),Vector2(522,618))
	h.pill(frame.grow(5),h.INK,28)
	h.pill(frame,Color("28213afa"),24)
	h.label(NAMES[current].to_upper(),center-Vector2(0,266),34,colors,0,h.heavy)
	h.label(hints[current],center-Vector2(0,227),17,h.PAPER,0)
	for i in _count(game):
		var row = row_rect(h,i)
		var info = _entry(game,i)
		var tint = info[3]
		var selected = i == cursor
		var at = row.get_center()
		if selected:
			h.pill(row.grow(2),tint,13)
		h.pill(row,Color("504260") if selected or row.has_point(h.get_local_mouse_position()) else h.INK,11)
		if current == TROPHIES:
			h.star(at-Vector2(210,0),13,tint,5)
		else:
			h.draw_circle(at-Vector2(210,0),11,tint,true,-1,true)
		h.label(info[0],at-Vector2(24,11),19 if current != TROPHIES else 16,h.PAPER,0,h.heavy)
		h.label(info[1],at-Vector2(24,-11),15 if current != TROPHIES else 14,h.PAPER,0)
		h.label(info[2],at+Vector2(175,0),16,tint,0,h.heavy)
	h.chip(_back(h),"ESC",h.PAPER)
	var action = _action(game)
	var disabled = action in ["LOCKED","DRINK QUEUED","PLAY MODE ONLY"] or action.begins_with("NEED")
	h.chip(confirm_rect(h),action,Color("91859f") if disabled else colors,not disabled)
	h.label("Arrows   Browse     •     Enter   Confirm     •     Esc   Back",Vector2(center.x,frame.end.y+24),16,h.PAPER,3)
