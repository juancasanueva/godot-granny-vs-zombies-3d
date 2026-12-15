extends "res://survival/controls.gd"

const INK = Color("10162b")
const DEEP = Color("131e34fa")
const TILE = Color("263651")
const EDGE = Color("45617b")
const COOL = Color("a6c4d6")
const WHITE = Color("fff5d8")
const SKY = Color("98e3ff")
const TEAL = Color("6cf4c4")
const AMBER = Color("ffd16b")
const RED = Color("ff8683")
var panels = preload("res://survival/panels.gd").new()
var bag = preload("res://survival/backpack.gd").new()
var atlas = preload("res://survival/atlas.gd").new()
var siege = preload("res://survival/siege_hud.gd").new()
var touch_layout = preload("res://mobile/touch_controls.gd").new()
var h
var canvas := Vector2.ZERO
var origin := Vector2.ZERO
var scale := 1.0
var tall := false
var touch := false
var keys
var safe := Rect2()

func draw(hud,r):
	h = hud
	if h.safe != safe:
		reset()
		safe = h.safe
	if not safe.has_area():
		return
	rects.clear()
	if r.panel=="fall":
		return
	keys = r.game.settings.bindings
	touch = r.game.touch != null
	if r.panel == "pause":
		_pause(r)
		h.draw_set_transform(Vector2.ZERO)
		return
	tall = safe.size.aspect() < 1.38
	var design = Vector2(720,1040) if tall else Vector2(1220,720)
	scale = minf(safe.size.x/design.x,safe.size.y/design.y)
	canvas = safe.size/scale
	origin = safe.position
	if r.panel not in ["menu","wardrobe","play","flight"]:
		h.draw_rect(Rect2(Vector2.ZERO,h.size),Color("060d20a0" if r.panel != "search" else "060d2044"))
	h.draw_set_transform(origin,0,Vector2.ONE*scale)
	match r.panel:
		"play": _play(r)
		"bag","search": bag.draw(self,r)
		"map": atlas.draw(self,r)
		"flight": pass
		_: panels.draw(self,r)
	if r.message_left > 0 and r.panel in ["play","search","bag","menu"]:
		var y = (209 if tall else 136) if r.panel == "play" else canvas.y/2-332
		if r.aim_item == "":
			strip(r.message,Vector2(canvas.x/2,y),660,AMBER)
	if r.panel=="play" and not touch:
		_cursor(AMBER if r.aim_item!="" else h.LIME)
	h.draw_set_transform(Vector2.ZERO)
	if rects.has("pause"):
		stick.draw_pause(h,rects.pause)

func _cursor(tint):
	# Use the same viewport point as aiming, above the HUD and throw preview.
	var p = (pointer-origin)/scale
	h.draw_arc(p,18,0,TAU,48,INK,9,true)
	h.draw_arc(p,18,0,TAU,48,tint,4,true)
	h.draw_circle(p,5.5,INK)
	h.draw_circle(p,3,WHITE)

func _pause(r):
	h.draw_rect(Rect2(Vector2.ZERO,h.size),Color(0,0,0,.6))
	# Play draws its controls in viewport coordinates, not the bag's design grid.
	# Keep them at native size unless cutouts or a small screen require a fit.
	tall = false
	scale = minf(1.0,minf(safe.size.x,safe.size.y)/720.0)
	canvas = safe.size/scale
	origin = safe.position
	h.draw_set_transform(origin,0,Vector2.ONE*scale)
	_meters(r.s)
	var mute = Rect2(canvas.x-150,17,134,52)
	h.chip(mute,"UNMUTE" if r.game.muted else "MUTE",h.MINT)
	rects.mute = Rect2(origin+mute.position*scale,mute.size*scale)

	var offset = safe.get_center()-h.size/2*scale
	h.draw_set_transform(offset,0,Vector2.ONE*scale)
	panels.pause(self,r)
	var resume = h.action_rect()
	var save = h.back_to_title_button()
	rects["continue"] = Rect2(offset+resume.position*scale,resume.size*scale)
	rects.save = Rect2(offset+save.position*scale,save.size*scale)

func text(caption,at,px,tint := WHITE,width := 0.0,bold := false):
	var face = h.heavy if bold else h.font
	if width:
		var length = face.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
		if length > width:
			px = maxi(10,floori(px*width/length))
	h.label(caption,at,px,tint,0,face)

func card(box,fill := DEEP,edge := EDGE):
	h.pill(box,edge,18)
	h.pill(box.grow(-2),fill,16)

func strip(caption,at,width,tint):
	var w = minf(h.font.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x+38,width)
	h.pill(Rect2(at-Vector2(w/2,19),Vector2(w,38)),Color("0a1229ed"),16)
	text(caption,at,19,tint,w-22)

func button(key,caption,box,fill := TILE,px := 19):
	var hit = Rect2(origin+box.position*scale,box.size*scale)
	rects[key] = hit
	var hover = not touch and hit.has_point(h.get_local_mouse_position())
	var accent = fill != TILE
	h.pill(box,WHITE if hover else (fill.darkened(.46) if accent else EDGE),13)
	h.pill(box.grow_individual(-2,-2,-2,-4),fill.lightened(.13) if hover else fill,11)
	text(caption,box.get_center()-Vector2(0,1),px,INK if accent else WHITE,box.size.x-16,true)

func shortcut(binding,caption):
	return caption if touch else binding+"  "+caption

func use_button(r,box):
	var target = r.target()
	if target.get("kind")!="board" or r.s.countdown==0:
		button("use",shortcut(keys.label("interact"),target.get("title","Use")),box,AMBER if target else TILE,21)
	return target

func clock(seconds):
	return "%02d:%02d" % [floori(seconds/60.0),int(seconds)%60]

func _meters(s) -> float:
	var stats = [["hunger",AMBER],["thirst",SKY],["stamina",TEAL]]
	var width = 96 if canvas.x < 900 else 135
	var meters_width = stats.size()*width
	# Play's heart and bar end at x=256. Leave a gap before the other meters.
	var health_width = 267
	var x = (canvas.x-health_width-meters_width)/2 if tall else 0
	h.health_bar(s.health,100.0,origin+Vector2(x,0)*scale,scale)
	h.draw_set_transform(origin,0,Vector2.ONE*scale)
	x += health_width
	h.pill(Rect2(x,14,meters_width,58),DEEP,14)
	for i in stats.size():
		var id = stats[i][0]
		var value = ceili(s[id])
		var hue = stats[i][1]
		var left = Vector2(x+i*width+10,53)
		text("%s  %d" % [id.capitalize(),value],left+Vector2(width/2-10,-20),17,hue,width-14)
		h.pill(Rect2(left,Vector2(width-20,8)),TILE,4)
		if value:
			h.pill(Rect2(left,Vector2((width-20)*value/100.0,8)),hue,4)
	return x+meters_width

func joystick(bottom):
	var area = Rect2(24,bottom-196,196,196)
	rects.stick = Rect2(origin+area.position*scale,area.size*scale)
	h.draw_circle(area.get_center(),98,Color("10162b99"))
	h.draw_arc(area.get_center(),94,0,TAU,48,COOL,3,true)
	h.draw_circle(area.get_center()+motion*55,39,Color("b1edfedd"))

func _play(r):
	var s = r.s
	var meters_end = _meters(s)
	var cx = canvas.x/2
	var right = canvas.x-16
	var bottom = canvas.y-15
	var y = 81 if tall else 14
	var row_end = right
	if touch:
		touch_layout.layout(safe,"play",0)
		rects.pause = touch_layout.rects.pause
		row_end = (rects.pause.position.x-origin.x)/scale-12
	var stride = 136 if tall else 85
	var actions = ["bag","map","mute","light"]
	var names = ["Bag","Map","Sound" if r.game.muted else "Mute","Light"]
	var hints = ["B","Tab",keys.label("mute"),"F"]
	var row_width = actions.size()*stride-8
	var group = cx-row_width/2 if tall else row_end-row_width
	for i in actions.size():
		button(actions[i],shortcut(hints[i],names[i]),Rect2(group+i*stride,y,stride-8,58),AMBER if actions[i]=="light" and s.lit else TILE,17)
	if not tall:
		text(clock(s.time),Vector2((group+meters_end)/2,42),22,WHITE,group-meters_end-20)
	var mid = 166 if tall else 95
	if s.has("siege"):
		siege.status(self,r,Vector2(cx,mid))
	else:
		strip(r.objective(),Vector2(cx,mid),650,TEAL if s.countdown < 0 else AMBER)
	var warning = ""
	if s.hunger < 15: warning = "Eat soon"
	if s.thirst < 15: warning = "Drink soon"
	if s.exhausted: warning = "Exhausted"
	if s.thunder > 0: warning = "Thunder • steps masked"
	if warning:
		strip(warning,Vector2(cx,mid+84),460,AMBER)
	if touch and s.has("siege") and s.siege.armed and r.aim_item=="":
		siege.touch_controls(self,r,bottom)
		return
	if touch:
		joystick(bottom)
		button("sprint","Run",Rect2(right-116,bottom-100,116,100),TEAL if sprint else TILE)
	else:
		var move = "".join([keys.label("forward"),keys.label("left"),keys.label("back"),keys.label("right")])
		strip(move+"  Move   /   Shift  Run",Vector2(149,bottom-28),272,COOL)
	var row = bottom-(86 if touch else 59)
	if tall:
		row = bottom-(302 if touch else 217)
	var stride_x = 164 if tall else 146
	var center = cx-54 if touch and not tall else cx
	if s.has("siege") and r.aim_item == "":
		siege.controls(self,r,bottom)
	else:
		for i in 2:
			var caption = s.quick[i] if s.quick[i] else "Quick %d" % (i+1)
			button("quick%d" % (i+1),shortcut(keys.label("slot%d" % (i+1)),caption),
				Rect2(center+(i-2)*stride_x,row,stride_x-8,72 if touch else 58))
		button("crouch",shortcut("C","Sneak"),Rect2(center,row,stride_x-8,72 if touch else 58),TEAL if s.crouch else TILE)
		button("distract",shortcut("Q","Distract"),Rect2(center+stride_x,row,stride_x-8,72 if touch else 58))
	if r.aim_item != "":
		var hint = "Drag and release" if touch else "Click to throw"
		strip(r.aim_item+"  •  "+hint,Vector2(cx,row-38),480,AMBER)
		button("cancel",shortcut("Esc","Cancel"),Rect2(right-196,bottom-201 if touch else bottom-60,196,60),RED)
		if touch and thrower != -1:
			var p = (pointer-origin)/scale
			h.draw_arc(p,16,0,TAU,32,INK,7,true)
			h.draw_arc(p,16,0,TAU,32,AMBER,3,true)
			h.draw_circle(p,3,WHITE)
		return
	var box = Rect2(right-343,bottom-100,214,100) if touch else Rect2(right-277,bottom-62,277,62)
	if not touch and not tall and s.has("siege") and s.siege.armed:
		box.position.x = cx-box.size.x/2
	var target = use_button(r,box)
	var dy = box.position.y-77
	if target.get("kind") == "door" and r.town.inside(s.pos):
		button("lock","Lock",Rect2(right-260,dy,119,67))
		button("block","Block",Rect2(right-132,dy,132,67))
	elif target.get("kind") == "window":
		button("break","Break glass",Rect2(right-190,dy,190,67),RED)
	if not s.contact and s.gear.has("Portable radio") and s.gear.has("Radio battery"):
		button("transmit",shortcut("R","Transmit"),Rect2(18,mid+(108 if tall else 0),184,60),TEAL)
