extends RefCounted

const Run = preload("res://companion_run.gd")
const ROLE = ["", "Bites within 4.5 m", "Keeps cash bonuses", "Zaps within 9 m", "Restores Granny’s HP"]
const ACCENT = [Color.WHITE, Color("ffbf5d"), Color("d6a1ff"), Color("76e6ff"), Color("62efbc")]
const PANEL = Vector2(1112,576)
var art = preload("res://companion_art.gd").new()
var buddy: Node3D
var is_open := false
var cursor := 1
var stage: SubViewport
var portraits := {}
var pulse := 0.0

func button(h):
	return Rect2(h.size.x-418,27,232,44)

func card(h,id):
	return Rect2(h.safe.get_center()+Vector2(-528+(id-1)*268,-192),Vector2(252,306))

func swatch(h,index):
	if h.game.touch:
		return Rect2(h.safe.get_center()+Vector2(-528+index*54,188),Vector2(48,48))
	return Rect2(h.size/2+Vector2(-523+index*48,194),Vector2(36,36))

func upgrade(h):
	return Rect2(h.safe.get_center()+Vector2(-188,182),Vector2(340,60))

func confirm(h):
	return Rect2(h.safe.get_center()+Vector2(192,182),Vector2(328,60))

func back(h):
	var height = 56 if h.game.touch else 42
	return Rect2(h.safe.get_center()+Vector2(382,-237-height/2),Vector2(146,height))

func clear():
	is_open = false
	portraits.clear()
	if stage:
		stage.queue_free()
		stage = null
	if buddy:
		buddy.hide()
		buddy.queue_free()
		buddy = null

func join_depot(game):
	clear()
	var roster = game.armory.companions
	if roster.active:
		buddy = art.build(game.depot,roster.active,roster.tint(roster.active))
		buddy.position = _beside(game)
		buddy.rotation.y = 0.42

func _beside(game):
	var pos = game.hero.position-game.depot.position
	return pos + game.LOT_RIGHT * (1.3 if pos.x < 4.9 else -1.3) + game.LOT_NEAR*0.22

func step(game,dt):
	if is_open:
		pulse = maxf(0,pulse-dt*2.7)
		for id in portraits:
			var model = portraits[id]
			model.rotation.y = (0.32 if id < 3 else -0.32) + 0.16*sin(game.clock*1.6+id)
			art.animate(model,game.clock+id,false,pulse if id == cursor else 0.0)
	elif buddy:
		var delta = _beside(game)-buddy.position
		var moving = delta.length() > 0.08
		var yaw = atan2(delta.x,delta.z) if moving else 0.42
		buddy.position = buddy.position.move_toward(_beside(game),dt*7)
		buddy.rotation.y = lerp_angle(buddy.rotation.y,yaw,minf(1,dt*9))
		art.animate(buddy,game.clock,moving,0)

func open(game):
	var roster = game.armory.companions
	is_open = true
	cursor = maxi(1,roster.active)
	# One isolated portrait strip, only while the roster is open.
	stage = game.hud.book.studio(game.hud,Vector2i(1280,320),2.16,0.82)
	for id in range(1,5):
		_preview(roster,id)
	step(game,0)

func _preview(roster,id):
	if portraits.has(id):
		portraits[id].hide()
		portraits[id].queue_free()
	var model = art.build(stage,id,roster.tint(id))
	model.position = Vector3((id-2.5)*2.16,-0.65 if id == Run.DRONE else 0.0,0)
	portraits[id] = model

func handle(game,code,click,point):
	var h = game.hud
	var shop = game.armory
	var roster = shop.companions
	if code in [KEY_ESCAPE,KEY_C] or (click and back(h).has_point(point)):
		join_depot(game)
		return
	if code in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE] or (click and confirm(h).has_point(point)):
		roster.active = 0 if roster.active == cursor else cursor
		shop.save()
		game.sound("ready")
		join_depot(game)
		return
	if code == KEY_U or (click and upgrade(h).has_point(point)):
		if roster.buy(shop,cursor):
			pulse = 1.0
			game.sound("ready")
		return
	for i in roster.TINTS.size():
		if (click and swatch(h,i).has_point(point)) or (code == KEY_X and i == (roster.colors[cursor]+1)%roster.TINTS.size()):
			roster.colors[cursor] = i
			shop.save()
			_preview(roster,cursor)
			pulse = 1.0
			return
	for id in range(1,5):
		if code == KEY_1+id-1 or (click and card(h,id).has_point(point)):
			cursor = id
			pulse = 1.0
			return
	if code in [KEY_LEFT,KEY_RIGHT,KEY_TAB]:
		cursor = posmod(cursor-1+(-1 if code == KEY_LEFT else 1),4)+1
		pulse = 1.0

func draw_button(h):
	var area = button(h)
	h.pill(area,h.GOLD if area.has_point(h.get_local_mouse_position()) else h.MINT,13)
	h.label("C   •   COMPANIONS",area.get_center(),18,h.INK,0,h.heavy)

func draw(h):
	var center = h.safe.get_center()
	var touch = h.game.touch
	var shop = h.game.armory
	var roster = shop.companions
	var tier = roster.tiers[cursor]
	var area = Rect2(center-PANEL/2,PANEL)
	h.draw_rect(Rect2(Vector2.ZERO,h.size),Color("0c071dba"))
	h.pill(area.grow(6),h.INK,34)
	h.pill(area,Color("302046"),29)
	h.label("COMPANIONS",center-Vector2(0,239),42,h.PAPER,4,h.heavy)
	h.star(center+Vector2(-500,-238),17,h.GOLD,5)
	h.label("$%d" % shop.cash,center+Vector2(-417,-238),25,h.LIME,0,h.heavy)
	h.chip(back(h),"BACK" if touch else "BACK ESC",h.BLUE)
	for id in range(1,5):
		_draw_card(h,roster,id)
	h.label("COLOR" if touch else "X   •   COLOR",center+Vector2(-369 if touch else -384,160),17,h.PAPER,0,h.heavy)
	for i in roster.TINTS.size():
		var at = swatch(h,i).get_center()
		if roster.colors[cursor] == i:
			h.draw_circle(at,24 if touch else 23,h.PAPER)
		h.draw_circle(at,21 if touch else 20,h.INK)
		h.draw_circle(at,18 if touch else 16,roster.TINTS[i])
	var price = roster.COST[tier] if tier < 3 else 0
	var can_buy = price > 0 and shop.cash >= price
	var hint = "Next: "+Run.stats(cursor,tier+1) if price else "All upgrades unlocked"
	if price and not can_buy:
		hint = "Need $%d more" % (price-shop.cash)
	h.label(hint,center+Vector2(-18,157),17,h.GOLD,0)
	var buy = "UPGRADE  $%d" if touch else "U   UPGRADE  $%d"
	h.chip(upgrade(h),buy % price if price else "MAX TIER",h.GOLD if can_buy else Color("9686a9"),can_buy)
	h.label("Active: "+roster.NAMES[roster.active],center+Vector2(356,157),17,h.MINT,0)
	var action = "GO SOLO" if cursor == roster.active else "EQUIP"
	h.chip(confirm(h),action if touch else "ENTER   •   "+action,h.MINT)

func _draw_card(h,roster,id):
	var rect = card(h,id)
	var at = rect.get_center()
	var color = ACCENT[id]
	var selected = cursor == id
	var hover = rect.has_point(h.get_local_mouse_position())
	h.pill(rect.grow(5),color if selected else (h.PAPER if hover else h.INK),21)
	h.pill(rect,h.INK,16)
	h.pill(Rect2(rect.position,Vector2(252,178)),color.darkened(0.52 if selected else 0.72),16)
	h.draw_circle(at-Vector2(0,63),76,Color(color,0.13))
	h.draw_texture_rect_region(stage.get_texture(),Rect2(at-Vector2(94,159),Vector2(188,188)),Rect2((id-1)*320,0,320,320))
	if not h.game.touch:
		h.label(str(id),rect.position+Vector2(21,22),18,color,2,h.heavy)
	if roster.active == id:
		h.pill(Rect2(at+Vector2(25,-145),Vector2(92,26)),h.MINT,9)
		h.label("EQUIPPED",at+Vector2(71,-132),13,h.INK,0,h.heavy)
	h.label(roster.NAMES[id].to_upper(),at+Vector2(0,48),26,color,0,h.heavy)
	h.label(ROLE[id],at+Vector2(0,78),17,h.PAPER,0)
	h.label(Run.stats(id,roster.tiers[id]),at+Vector2(0,103),16,color,0)
	for i in 3:
		h.star(at+Vector2((i-1)*26,132),10,h.GOLD if i < roster.tiers[id] else Color("594b69"),5)
