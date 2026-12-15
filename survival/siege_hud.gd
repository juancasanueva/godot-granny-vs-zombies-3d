extends RefCounted

const Siege = preload("res://survival/siege.gd")
const LOADOUT = Siege.GEAR
const INK = Color("200831")
const LIME = Color("b4fa0b")
const HORDE_LINE = "THE HORDES!"
var layout = preload("res://mobile/touch_controls.gd").new()

func status(u,r,at):
	var s = r.s
	var caption = "Rescue  "+u.clock(ceili(s.countdown))
	if s.countdown>85:
		caption += "    •    Horde in %ds" % ceili(s.countdown-85)
	elif s.countdown<=0:
		caption = "Board the helicopter!"
	u.strip(caption+"    •    Kills  %d" % s.siege.kills,at,650,u.TEAL if s.countdown<=0 else u.AMBER)
	if s.countdown>88:
		_announce(u,90.0-s.countdown)

func controls(u,r,bottom):
	var siege = r.s.siege
	var center = u.canvas.x/2
	var row = bottom-84
	if u.touch:
		center -= 70 if not u.tall else 0
		row = bottom-336 if u.tall else row
		var left = 230 if u.tall else 61
		var y = bottom-92 if u.tall else bottom-282
		u.button("crouch","Sneak",Rect2(left,y,112,78),u.TEAL if r.s.crouch else u.TILE)
	elif u.tall:
		row = bottom-182
	if not siege.armed:
		_crate(u,r,Vector2(center,row+42))
		return
	var active = u.canvas-Vector2(144,180 if u.tall else 83)
	u.h.desktop_loadout(active,LOADOUT,siege.slot,siege.ammo,Siege.capacity(siege.slot),u.origin,u.scale,u.rects)
	if r.s.countdown>81:
		var tip = "Hold "+u.keys.label("attack")+" to fire    •    Hold "+u.keys.label("auto")+" for auto-fire"
		u.strip(tip,Vector2(center,active.y-92),510,u.WHITE)

func touch_controls(u,r,bottom):
	var siege = r.s.siege
	# Keep the Play thumb clusters. Run takes Burst's place on the roof.
	layout.layout(Rect2(Vector2.ZERO,u.canvas),"play",LOADOUT.size())
	var boxes = layout.rects
	var sneak = Rect2(boxes.stick.get_center().x-56,boxes.stick.position.y-92,112,78)
	if u.tall:
		boxes.stick = Rect2(24,bottom-211,196,196)
		boxes.aim = Rect2(u.canvas.x-224,bottom-211,200,200)
		boxes.auto = Rect2(u.canvas.x-182,bottom-346,120,120)
		boxes.interact = Rect2(240,bottom-211,232,90)
		boxes.burst = Rect2(360,bottom-110,112,100)
		sneak = Rect2(240,bottom-110,112,100)
		for i in LOADOUT.size():
			boxes["slot%d"%(i+1)] = Rect2(u.canvas.x/2-174+88*i,bottom-324,84,84)
	u.button("crouch","Sneak",sneak,u.TEAL if r.s.crouch else u.TILE)
	u.button("sprint","Run",boxes.burst,u.TEAL if u.sprint else u.TILE)
	var target = r.target()
	u.button("use",target.get("title","Use"),boxes.interact,u.AMBER if target else u.TILE,21)
	if r.s.countdown>81:
		u.strip("Right stick to fire    •    Hold AUTO to aim",Vector2(u.canvas.x/2,boxes.slot1.position.y-32),470,u.WHITE)
	# Play's touch drawings and stick events both use viewport coordinates.
	u.h.draw_set_transform(Vector2.ZERO)
	for id in ["stick","aim","auto"]:
		var box = Rect2(u.origin+boxes[id].position*u.scale,boxes[id].size*u.scale)
		u.rects[id] = box
		u.stick.rects[id] = box
	u.stick.draw_stick(u.h)
	u.stick.draw_stick(u.h,true)
	u.stick._draw_auto(u.h)
	for i in LOADOUT.size():
		var key = "slot%d"%(i+1)
		var box = Rect2(u.origin+boxes[key].position*u.scale,boxes[key].size*u.scale)
		u.rects[key] = box
		u.h.touch_slot(box,LOADOUT[i],siege.ammo[i],i==siege.slot)
	u.h.draw_set_transform(u.origin,0,Vector2.ONE*u.scale)

func _crate(u,r,at):
	var delta = r.s.siege.crate-r.s.pos
	var displacement = Vector3(delta.x,0,delta.y)
	var direction = Vector2(displacement.dot(r.game.RIGHT),displacement.dot(r.game.NEAR)).normalized()
	var box = Rect2(at-Vector2(262,38),Vector2(524,76))
	u.card(box,u.DEEP,u.AMBER)
	var center = at-Vector2(216,0)
	u.h.draw_circle(center,25,u.AMBER)
	u.h.draw_line(center-14*direction,center+10*direction,u.INK,6,true)
	for side in [-1,1]:
		u.h.draw_line(center+14*direction,center+12*direction.orthogonal()*side,u.INK,6,true)
	var hint = "Use" if u.touch else u.keys.label("interact")
	u.text("Walk to the supply crate   •   %.1f m" % delta.length(),at+Vector2(33,-14),21,u.AMBER,430,true)
	u.text("Or press "+hint+" nearby for all four weapons",at+Vector2(33,14),18,u.WHITE,430)

# Two tilted rows share the title's deep plum silhouette and glossy bevels.
func _announce(u,t):
	var h = u.h
	var leave = smoothstep(1.48,2.0,t)
	var pop = 1.0+.045*sin(t*16.0)*exp(-3.0*t)-.18*leave
	var width = h.font.get_string_size(HORDE_LINE,HORIZONTAL_ALIGNMENT_LEFT,-1,106).x
	var size = minf(1.0,(u.canvas.x-76)/(width+64))*pop
	var center = u.canvas/2-Vector2(0,65*leave)
	h.draw_set_transform(u.origin+center*u.scale,-.068,Vector2.ONE*u.scale*size)
	_row(h,"HOLD OFF",91,-20,Color("be5106"),Color("ffb516"),Color("ffe415"),Color("fff9a6"))
	_row(h,HORDE_LINE,106,71,Color("075809"),Color("72cc03"),LIME,Color("f7ffbc"))
	var baseline = Vector2(-width/2,71)
	# Anchor each drop to a solid stroke, even when the system font changes.
	for mark in [[0,.5,34],[2,.73,22],[5,.49,47],[8,.29,30],[9,.61,20]]:
		var prefix = HORDE_LINE.left(mark[0])
		var advance = h.font.get_string_size(prefix,HORIZONTAL_ALIGNMENT_LEFT,-1,106).x
		var letter = h.font.get_string_size(HORDE_LINE[mark[0]],HORIZONTAL_ALIGNMENT_LEFT,-1,106).x
		_drip(h,baseline+Vector2(advance+mark[1]*letter,-6),mark[2]+5*sin(4*t+mark[0]))
	for side in [-1,1]:
		var at = Vector2(side*width*.405,-53)
		var pulse = 21+4*sin(6*t+side)
		h.star(at,pulse+8,INK)
		h.star(at,pulse,Color("ffcf15"))
		h.star(at,pulse*.57,Color("fffed4"))
		h.draw_circle(at+Vector2(side*23,-28),8,INK)
		h.draw_circle(at+Vector2(side*23,-28),5,LIME)
	h.draw_set_transform(u.origin,0,Vector2.ONE*u.scale)

func _row(h,caption,px,y,depth,edge,face,shine):
	var x = -h.font.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x/2
	for layer in [[15,21,INK],[0,21,INK],[13,7,depth],[6,7,edge],[-1,6,shine],[2,5,face]]:
		h.draw_string_outline(h.font,Vector2(x,y+layer[0]),caption,HORIZONTAL_ALIGNMENT_LEFT,-1,px,layer[1],layer[2])
		h.label(caption,Vector2(0,y+layer[0]-(h.font.get_ascent(px)-h.font.get_descent(px))/2),px,layer[2],0)

func _drip(h,base,length):
	var tip = base+Vector2(0,length)
	h.draw_line(base+Vector2(0,18),tip,INK,23,true)
	h.draw_circle(tip,14,INK,true,-1,true)
	h.draw_line(base+Vector2(0,8),tip,Color("62af03"),15,true)
	h.draw_circle(tip,10,Color("62af03"),true,-1,true)
	var lip = PackedVector2Array([base+Vector2(-14,4),base+Vector2(14,4),base+Vector2(6,12),base+Vector2(-6,12)])
	h.draw_colored_polygon(lip,LIME)
	h.draw_line(base,tip,LIME,11,true)
	h.draw_line(base+Vector2(-2,9),tip-Vector2(2,7),Color("eaff70"),3,true)
	h.draw_circle(tip-Vector2(1,1),8,LIME,true,-1,true)
	h.draw_circle(tip-Vector2(4,3),3,Color("ffffd2"),true,-1,true)
