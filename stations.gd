extends RefCounted

enum { WARDROBE, VENDING, BOARD, TROPHIES }
const INTERACT_RANGE := 2.25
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
	return h.station_tag_rect(roots[i].global_position+Vector3.UP*2.7)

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
	var distance = INTERACT_RANGE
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

func _confirm(game,second := false):
	var accepted = true
	match current:
		WARDROBE:
			accepted = wardrobe.equip(cursor,game.career,game.hero)
		VENDING:
			accepted = vending.buy(cursor,game.armory)
		BOARD:
			accepted = displays.select_mission(cursor,game.mission,game.career,game.endless.active,second)
	game.sound("ready" if accepted else "hurt")
	if accepted:
		close(game)

func handle(game,code,click,point):
	var h = game.hud
	if code == KEY_ESCAPE or code == KEYS[current] or (click and _back(h).has_point(point)):
		close(game)
	elif current == BOARD and (code == KEY_SPACE or (click and extra_rect(h).has_point(point))):
		_confirm(game,true)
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
	var mouse = h.get_local_mouse_position()
	var under_mouse = _pick(game,mouse)
	h.station_tag(h.shop_button(),"E","Armory",h.GOLD,under_mouse < 0 and h.shop_hit(mouse))
	h.station_tag(h.perks_button(),"F","Perks",Color("d4a3ff"),under_mouse < 0 and h.perks_hit(mouse))
	h.station_tag(h.board_button(),"ENTER","Board",h.BLUE,under_mouse < 0 and h.board_hit(mouse))
	for i in roots.size():
		h.station_tag(_tag(h,i),SHORTCUTS[i],NAMES[i],COLORS[i],nearby == i or under_mouse == i)
	var hint = Vector2(h.size.x/2,h.depot_panel(-1).position.y-28)
	if nearby >= 0:
		h.label("Space   •   " + NAMES[nearby],hint,20,COLORS[nearby])
	else:
		h.label("Mouse to face   •   W/S forward & back   •   A/D strafe   •   Step into the blue ring",hint,19)
	if vending.queued >= 0:
		var soda = vending.DRINKS[vending.queued]
		h.label("%s  •  Ready" % soda.title,Vector2(144,149),17,Color(soda.tint))

func draw_timer(h):
	if vending.active < 0:
		return
	var soda = vending.DRINKS[vending.active]
	var tint = Color(soda.tint)
	var y = 132+84*h.game.mission.banner_count()
	h.pill(Rect2(18,y,219,43),Color("19142aea"),12)
	h.label(soda.title.to_upper(),Vector2(94,y+18),16,tint,0,h.heavy)
	h.label("%ds" % ceili(vending.remaining),Vector2(198,y+18),18,h.PAPER,0)
	h.pill(Rect2(29,y+32,197*vending.remaining/soda.duration,4),tint,2)

func _center(h):
	var area = h.safe
	return area.position+Vector2(minf(area.size.x*0.72,area.size.x-277),area.size.y/2)

func row_rect(h,i):
	var step = 424.0 / _count(h.game)
	return Rect2(_center(h)+Vector2(-237,-203+i*step),Vector2(474,step-6))

func _footer(h,x,width):
	var height = 60 if h.game.touch else 48
	return Rect2(_center(h)+Vector2(x,260-height/2),Vector2(width,height))

func _back(h):
	var width = 104 if h.game.touch else 84
	return _footer(h,-237,width if current == BOARD else 124)

func confirm_rect(h):
	if current == BOARD:
		return _footer(h,-119,151) if h.game.touch else _footer(h,-139,171)
	return _footer(h,-97,334)

func extra_rect(h):
	return _footer(h,46,191)

func daily_hint(game):
	if game.endless.active:
		return "Unavailable in Endless"
	var m = game.mission
	var day = m.daily.today()
	var status = "Claimed" if m.daily.claimed(game.career,day) else "+$%d" % m.daily.BONUS
	return "Daily   •   %s   •   %s" % [m.TITLES[m.daily.target(day,m.OFF)],status]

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
			return "LOCKED" if game.endless.active else "SKIP ALL" if cursor == game.mission.OFF else "PRIMARY"
	return "DONE"

func draw_menu(h):
	var game = h.game
	var center = _center(h)
	var colors = COLORS[current]
	var hints = ["Preview any look. Earn it to wear it.",
		"$%d   •   One drink per run. Starts on landing." % game.armory.cash,
		daily_hint(game),
		"%d of %d earned" % [game.career.earned(),game.career.BADGES.size()]]
	var frame = Rect2(center-Vector2(261,309),Vector2(522,618))
	h.pill(frame.grow(5),h.INK,28)
	h.pill(frame,Color("28213afa"),24)
	h.label(NAMES[current].to_upper(),center-Vector2(0,266),34,colors,0,h.heavy)
	h.label(hints[current],center-Vector2(0,227),17,h.GOLD if current == BOARD else h.PAPER,0)
	for i in _count(game):
		var row = row_rect(h,i)
		var info = _entry(game,i)
		var tint = info[3]
		var selected = i == cursor
		var at = row.get_center()
		if selected:
			h.pill(row.grow(2),tint,13)
		h.pill(row,Color("504260") if selected or row.has_point(h.get_local_mouse_position()) else h.INK,11)
		if current == BOARD:
			var m = game.mission
			var slot = 1 if i == m.choice else 2 if i == m.extra and i != m.OFF else 0
			var color = h.GOLD if slot == 2 else h.MINT
			h.draw_circle(at-Vector2(211,0),14,color if slot else Color("423854"))
			if slot:
				h.label(str(slot),at-Vector2(211,0),16,h.INK,0,h.heavy)
			h.label(info[0],at-Vector2(45,11),18,h.PAPER,0,h.heavy)
			h.label(info[1],at-Vector2(45,-11),14,h.PAPER,0)
			h.label(info[2],at+Vector2(172,-10),16,color,0,h.heavy)
			h.label(m.BONUSES[i],at+Vector2(172,10),14,h.PAPER,0)
			continue
		if current == TROPHIES:
			h.star(at-Vector2(210,0),13,tint,5)
		else:
			h.draw_circle(at-Vector2(210,0),11,tint,true,-1,true)
		h.label(info[0],at-Vector2(24,11),19 if current != TROPHIES else 16,h.PAPER,0,h.heavy)
		h.label(info[1],at-Vector2(24,-11),15 if current != TROPHIES else 14,h.PAPER,0)
		h.label(info[2],at+Vector2(175,0),16,tint,0,h.heavy)
	h.chip(_back(h),"BACK" if game.touch else "ESC",h.PAPER)
	var action = _action(game)
	var disabled = action in ["LOCKED","DRINK QUEUED","PLAY MODE ONLY"] or action.begins_with("NEED")
	h.chip(confirm_rect(h),action,Color("91859f") if disabled else colors,not disabled)
	if current == BOARD:
		var m = game.mission
		var enabled = not game.endless.active and m.choice != m.OFF and cursor not in [m.choice,m.OFF]
		h.chip(extra_rect(h),"REMOVE" if cursor == m.extra and enabled else "+ SECOND",h.GOLD if enabled else Color("91859f"),enabled)
	if game.touch:
		return
	if current == BOARD:
		h.label("Arrows   Browse    •    Enter   Primary    •    Space   Second",Vector2(center.x,frame.end.y+24),16,h.PAPER,3)
	else:
		h.label("Arrows   Browse     •     Enter   Confirm     •     Esc   Back",Vector2(center.x,frame.end.y+24),16,h.PAPER,3)
