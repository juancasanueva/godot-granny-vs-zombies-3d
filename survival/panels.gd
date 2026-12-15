extends RefCounted

const BROADCAST = [
	"Attention all remaining survivors.",
	"This is the final evacuation notice.",
	"Rescue helicopters will be operating from",
	"Ravenwood General Hospital.",
	"Establish radio contact to request extraction.",
	"Stay indoors whenever possible.",
	"Do not travel alone."
]

func sky(u):
	var h = u.h
	for i in 72:
		var y = h.size.y*i/72.0
		h.draw_rect(Rect2(0,y,h.size.x,h.size.y/72.0+1),Color("0a122d").lerp(Color("408994"),minf(1,i/55.0)))
	var span = h.size.x/u.scale
	var moon = Vector2(u.canvas.x*.5,171) if u.tall else Vector2(u.canvas.x*.744,u.canvas.y*.307)
	h.draw_set_transform(u.origin+u.scale*moon,0,Vector2.ONE*u.scale)
	for i in range(10,0,-1):
		h.draw_circle(Vector2.ZERO,123+i*i*2.7,Color("85ffe309"))
	h.draw_circle(Vector2.ZERO,123,Color("ffdaa2"))
	h.draw_circle(Vector2(-4,-5),116,Color("fff1be"))
	for dot in [Vector3(-61,-36,25),Vector3(-39,-58,11),Vector3(49,62,27),Vector3(11,84,12)]:
		h.draw_circle(Vector2(dot.x,dot.y),dot.z,Color("ffcc8f80"))
	for i in 14:
		var y = 10.0*i-47
		var x = 70.0+i*19+sin(h.time*.32+i)*21
		if i%2: x = -x
		h.pill(Rect2(x-120,y,200+46*sin(i),3+i%3*3),Color("47657955"),5)
	var base = 205 if u.tall else 363
	var depth = h.size.y/u.scale+400
	for layer in [0,1,2]:
		var color = [Color("315372"),Color("203655"),Color("101a35")][layer]
		for i in range(-ceili(span/60)-4,ceili(span/60)+4):
			var x = i*62+layer*21
			var y = base+layer*76-absf(sin(i*35.4+layer*2))*124
			h.draw_rect(Rect2(x,y,64,depth),color)
			h.draw_rect(Rect2(x+8,y-10,23,11),color)
			if i%3 == 0:
				h.draw_rect(Rect2(x+23,y-44,2,43),color)
				h.draw_circle(Vector2(x+24,y-45),2,u.RED)
			for j in 9:
				if (i*3+j*5+layer)%4 == 0:
					h.draw_rect(Rect2(x+10+15*(j%3),y+11+floorf(j/3.0)*19,8,11),Color("ffd3829a"))
	_airlift(h,base)
	h.draw_set_transform(Vector2.ZERO)
	h.draw_texture_rect(h.shade,Rect2(Vector2.ZERO,h.size),false)
	for i in 150:
		var d = h.rain[i]
		var y = fposmod(d.y*h.size.y+h.time*(270+d.z*340),h.size.y)
		var p = Vector2(fposmod(d.x*h.size.x-y*.28,h.size.x),y)
		h.draw_line(p,p+Vector2(-6,21)*d.z,Color("ceeaff44"),1.4)
	if u.tall:
		h.draw_rect(Rect2(0,u.origin.y+u.scale*382,h.size.x,h.size.y),Color("09132bd9"))
	else:
		h.draw_rect(Rect2(0,0,u.origin.x+u.canvas.x*.495*u.scale,h.size.y),Color("09132bcc"))

func _airlift(h,base):
	var dark = Color("10192f")
	var at = Vector2(-4,6*sin(h.time*1.6))
	var focus = Vector2(-63+34*sin(h.time*.8),base)
	h.draw_colored_polygon(PackedVector2Array([at+Vector2(-66,19),focus+Vector2(-85,0),
		focus+Vector2(70,0),at+Vector2(-54,19)]),Color("fff9b45c"))
	h.draw_rect(Rect2(-175,base,227,320),dark)
	h.draw_rect(Rect2(-182,base-5,241,10),Color("43647b"))
	for side in [-165,40]:
		h.draw_circle(Vector2(side,base-9),5,Color("ff7167"))
	h.draw_rect(Rect2(-81,base+42,42,13),Color("ff7764"))
	h.draw_rect(Rect2(-67,base+28,13,42),Color("ff7764"))
	for i in 10:
		h.draw_rect(Rect2(-155+i*19,base+89,12,16),Color("6bb6bf"))
	var body = PackedVector2Array()
	for d in [Vector2(-74,7),Vector2(-60,-11),Vector2(-38,-22),Vector2(4,-22),
			Vector2(31,-7),Vector2(108,-19),Vector2(115,-41),Vector2(122,-41),
			Vector2(123,-9),Vector2(32,5),Vector2(2,22),Vector2(-59,22),Vector2(-74,15)]:
		body.append(at+d)
	h.draw_colored_polygon(body,dark)
	h.draw_colored_polygon(PackedVector2Array([at+Vector2(-62,2),at+Vector2(-40,-16),
		at+Vector2(-32,-16),at+Vector2(-34,1)]),Color("e2be83"))
	for i in 2:
		h.draw_rect(Rect2(at+Vector2(-26+19*i,-14),Vector2(14,14)),Color("aa916a"))
		h.draw_line(at+Vector2(-40+i*41,18),at+Vector2(-38+i*41,32),dark,5)
	h.draw_line(at+Vector2(-55,32),at+Vector2(23,32),dark,4)
	h.draw_line(at+Vector2(-17,-34),at+Vector2(-17,-20),dark,7)
	var blade = 104+11*sin(h.time*30)
	h.draw_line(at+Vector2(-17-blade,-33),at+Vector2(-17+blade,-33),dark,5,true)
	var tail = at+Vector2(116,-13)
	h.draw_arc(tail,15,0,TAU,36,dark,3,true)
	var wing = Vector2(14,0).rotated(h.time*20)
	h.draw_line(tail-wing,tail+wing,dark,4,true)
	h.draw_circle(at+Vector2(119,-42),4,Color("ff6557"))
	h.draw_circle(at+Vector2(-60,19),5,Color("ffeea3"))

func draw(u,r):
	if r.panel == "menu" and not u.profile:
		_menu(u,r)
		return
	var box = Rect2(u.canvas/2-Vector2(336,306),Vector2(672,612))
	u.card(box)
	var top = box.position+Vector2(336,0)
	match r.panel:
		"menu": _profile(u,r,top)
		"replace":
			u.text("Replace your saved run?",top+Vector2(0,155),34,u.AMBER,620,true)
			u.text("Starting over will erase the suspended journey.",top+Vector2(0,235),21)
			u.text("This cannot be undone.",top+Vector2(0,276),21,u.RED)
			u.button("replace","Replace and start",Rect2(top+Vector2(-233,358),Vector2(466,65)),u.RED)
			u.button("menu","Keep my save",Rect2(top+Vector2(-233,441),Vector2(466,65)))
		"briefing":
			u.text("EMERGENCY BROADCAST",top+Vector2(0,57),32,u.AMBER,606,true)
			for i in BROADCAST.size():
				u.text(BROADCAST[i],top+Vector2(0,126+i*39),23,u.WHITE,604)
			u.text("The power cuts out. You’re on your own.",top+Vector2(0,421),21,u.SKY)
			u.text("No weapons. Sneak, break sight and hide.",top+Vector2(0,459),21,u.TEAL)
			u.button("continue",u.shortcut("Enter","Wake up"),Rect2(top+Vector2(-216,510),Vector2(432,70)),u.AMBER,23)
		"pause": _pause(u,r,top)
		"results","lost": _report(u,r,top)

func _menu(u,r):
	var at = Vector2(u.canvas.x/2,u.canvas.y-646) if u.tall else Vector2(u.canvas.x*.25,u.canvas.y/2-320)
	var h = u.h
	u.text("R A V E N W O O D     /     0 2 : 1 3   A M",at+Vector2(0,35),16,u.TEAL,500)
	for side in [-1,1]:
		var line = at+Vector2(210*side,36)
		h.draw_line(line-Vector2(32,0),line+Vector2(32,0),u.TEAL,2)
	u.text("SURVIVAL",at+Vector2(1,125),100,Color("c14a42"),532,true)
	u.text("SURVIVAL",at+Vector2(0,117),100,u.WHITE,532,true)
	u.text("THE LAST EVACUATION",at+Vector2(0,196),30,u.AMBER,515,true)
	u.text("One last helicopter. Make the call. Get out alive.",at+Vector2(0,251),18,u.COOL,540)
	if r.has_save:
		u.button("resume",u.shortcut("Enter","Resume journey"),Rect2(at+Vector2(-255,292),Vector2(510,61)),u.TEAL,21)
	else:
		u.text("NEW JOURNEY",at+Vector2(0,327),18,u.TEAL)
	u.button("normal",u.shortcut("N","Normal"),Rect2(at+Vector2(-255,372),Vector2(246,73)),u.AMBER,23)
	u.button("hard",u.shortcut("H","Hardcore"),Rect2(at+Vector2(9,372),Vector2(246,73)),u.RED,23)
	u.text("Refuge checkpoints",at+Vector2(-132,467),17,u.WHITE)
	u.text("Less loot  •  One life",at+Vector2(132,467),17,u.WHITE)
	u.button("title",u.shortcut("Esc","Title"),Rect2(at+Vector2(-255,530),Vector2(149,58)))
	u.button("profile","Field journal",Rect2(at+Vector2(-95,530),Vector2(190,58)))
	u.button("mute",u.shortcut(u.keys.label("mute"),"Sound" if r.game.muted else "Mute"),Rect2(at+Vector2(106,530),Vector2(149,58)))

func _profile(u,r,p):
	var info = r.journal.profile
	u.text("FIELD JOURNAL",p+Vector2(0,61),37,u.AMBER,580,true)
	var best = u.clock(info.best) if info.best else "—"
	u.text("%d escapes    /    Best: %s    /    Furthest: %d m" % [info.extractions,best,info.longest],p+Vector2(0,130),20,u.WHITE,605)
	u.text("BADGES",p+Vector2(0,198),19,u.TEAL)
	u.text("   •   ".join(info.badges.keys()) if info.badges else "Escape Ravenwood to earn your first badge.",p+Vector2(0,240),19,u.WHITE,605)
	u.text("ZOMBIEPEDIA    %d / 6" % info.kinds.size(),p+Vector2(0,307),19,u.TEAL)
	u.text("   •   ".join(info.kinds.keys()) if info.kinds else "No sightings yet.",p+Vector2(0,352),19,u.WHITE,605)
	u.button("outfit","Outfit: "+info.outfit+"   >",Rect2(p+Vector2(-200,406),Vector2(400,60)))
	u.button("profile","Back",Rect2(p+Vector2(-200,504),Vector2(400,62)),u.AMBER)

func _pause(u,r,p):
	u.text("PAUSED",p+Vector2(0,54),37,u.AMBER,550,true)
	u.text(("Hardcore  •  One life" if r.s.hard else "Normal  •  Refuge checkpoints")+"   /   "+u.clock(r.s.time),p+Vector2(0,110),20,u.TEAL)
	var guide = [
		"Move with the left stick. Hold Run to sprint.",
		"Sneak through cones. Tap Use to open amber doors.",
		"Drag a bottle or stone from Distract. Release to throw.",
		"Bind two supplies in your bag. Quick use won’t pause time."
	] if u.touch else [
		"Move with %s or arrows. Hold Shift to run." % "".join([u.keys.label("forward"),u.keys.label("left"),u.keys.label("back"),u.keys.label("right")]),
		"C   Sneak     /     %s   Use or open amber doors     /     F   Light" % u.keys.label("interact"),
		"Q   Distract     /     Click   Throw     /     Right-click   Cancel",
		"B   Bag     /     Tab   Map     /     R   Transmit     /     Wheel   Zoom"
	]
	guide.append("North is up-right on screen. Break sight before hiding.")
	for i in guide.size():
		u.text(guide[i],p+Vector2(0,177+40*i),19,u.WHITE,605)
	u.text("Save & quit creates a single-use resume.",p+Vector2(0,403),18,u.COOL)
	u.button("continue",u.shortcut("Esc","Continue"),Rect2(p+Vector2(-281,464),Vector2(271,70)),u.AMBER)
	u.button("save","Save & quit",Rect2(p+Vector2(10,464),Vector2(271,70)),u.TEAL)

func rank(s):
	var points = 4*int(s.won)+2*int(s.contact)+s.avoided+s.rooms.size()+s.shelters.size()+s.stories.size()-s.detected
	if points >= 12 and s.won: return "S"
	if points >= 8: return "A"
	if points >= 4: return "B"
	return "C"

func _report(u,r,p):
	var s = r.s
	var win = r.panel == "results"
	u.text("EXTRACTED" if win else "LOST IN THE STORM",p+Vector2(0,57),37,u.TEAL if win else u.RED,600,true)
	u.text("SURVIVAL RANK    "+rank(s),p+Vector2(0,127),29,u.AMBER,560,true)
	var stats = [
		"Survived    "+u.clock(s.time),"Distance    %d m" % s.distance,
		"Zombies avoided    %d" % s.avoided,"Detections    %d" % s.detected,
		"Buildings explored    %d" % s.rooms.size(),"Supplies    %d" % s.collected,
		"Safe houses    %d" % s.shelters.size(),"Stories    %d / 6" % s.stories.size()
	]
	for i in stats.size():
		var at = p+Vector2(-152+304*(i%2),209+58*floori(i/2.0))
		u.h.pill(Rect2(at-Vector2(146,24),Vector2(292,48)),u.TILE,10)
		u.text(stats[i],at,19,u.WHITE,271)
	u.text(("Hardcore" if s.hard else "Normal")+"   /   Seed "+str(s.run_seed),p+Vector2(0,454),18,u.COOL)
	var replay = "New Hardcore run" if s.hard else "Retry checkpoint"
	u.button("menu" if win else "retry","Play again" if win else replay,Rect2(p+Vector2(-293,510),Vector2(354,68)),u.AMBER,21)
	u.button("title","Title",Rect2(p+Vector2(78,510),Vector2(215,68)))
