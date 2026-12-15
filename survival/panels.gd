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

func draw(u,r):
	if r.panel == "menu":
		_menu(u,r)
		return
	if r.panel=="wardrobe":
		_wardrobe(u,r)
		return
	var box = Rect2(u.canvas/2-Vector2(336,306),Vector2(672,612))
	u.card(box)
	var top = box.position+Vector2(336,0)
	match r.panel:
		"profile": _profile(u,r,top)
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
			u.text("Stay hidden until you reach the rooftop supplies.",top+Vector2(0,459),21,u.TEAL)
			u.button("continue",u.shortcut("Enter","Wake up"),Rect2(top+Vector2(-216,510),Vector2(432,70)),u.AMBER,23)
		"results","lost": _report(u,r,top)

const STATIONS = {
	"normal":["N","Normal","Refuge checkpoints"],
	"hard":["H","Hardcore","Less loot • One life"],
	"profile":["J","Field journal","Records & sightings"],
	"wardrobe":["V","Wardrobe","Change outfit"],
	"resume":["R","Resume","Saved journey"],
}

func _menu(u,r):
	var center = u.canvas.x/2
	var focus = r.home.nearby(r.game.hero)
	u.button("title",u.shortcut("Esc","Title"),Rect2(18,18,139,56))
	u.button("mute",u.shortcut(u.keys.label("mute"),"Sound" if r.game.muted else "Mute"),Rect2(u.canvas.x-157,18,139,56))
	u.h.pill(Rect2(center-180,12,360,76),u.DEEP,20)
	u.text("SURVIVAL",Vector2(center,36),35,u.AMBER,330,true)
	u.text("GRANNY'S HOUSE   /   02:13 AM",Vector2(center,69),15,u.TEAL,330)
	for id in r.home.stations:
		var data = STATIONS[id]
		var point = r.home.stations[id]+Vector3.UP*4.12
		var at = (r.game.camera.unproject_position(point)-u.origin)/u.scale
		var width = minf(u.canvas.x*.145,180)
		at.x = clampf(at.x,width/2+6,u.canvas.x-width/2-6)
		at.y = maxf(at.y,122)
		var tint = {"normal":u.TEAL,"hard":u.RED,"resume":u.AMBER}.get(id,u.SKY)
		var box = Rect2(at-Vector2(width/2,26),Vector2(width,52))
		if focus==id:
			u.h.pill(box.grow(5),u.WHITE,16)
		u.button(id,u.shortcut(data[0],data[1]),box,tint,21)
		# The furniture itself is clickable too, not just its sign.
		var pad = (r.game.camera.unproject_position(r.home.stations[id])-u.origin)/u.scale
		u.rects[id].size.y = maxf(box.size.y,pad.y-box.position.y)*u.scale
	var bottom = u.canvas.y-18
	if u.touch:
		u.joystick(bottom)
	if focus:
		u.strip(STATIONS[focus][2],Vector2(center,bottom-104),300,u.WHITE)
		u.button("station",u.shortcut(u.keys.label("interact"),STATIONS[focus][1]),Rect2(center-138,bottom-72,276,68),u.AMBER,23)
	elif u.touch:
		u.strip("Walk up or tap a sign",Vector2(center,bottom-38),260,u.WHITE)
	else:
		var hint = "Mouse to turn    •    Walk up and press "+u.keys.label("interact")+"    /    Click a sign"
		var hovered = u._hit(u.h.get_local_mouse_position())
		if STATIONS.has(hovered):
			hint = STATIONS[hovered][1]+"   /   "+STATIONS[hovered][2]
		u.strip(hint,Vector2(center,bottom-20),690,u.WHITE)

func _wardrobe(u,r):
	var center = u.canvas.x/2
	var info = r.journal.profile
	u.h.pill(Rect2(center-221,20,442,90),u.DEEP,18)
	u.text("WARDROBE",Vector2(center,49),32,u.AMBER,400,true)
	u.text("Wearing: "+info.outfit,Vector2(center,86),20,u.TEAL,411)
	var y = u.canvas.y-96
	if info.outfits.size()>1:
		u.button("outfit",u.shortcut("←  →","Change outfit"),Rect2(center-148,y-75,296,62),u.TEAL)
	else:
		u.strip("Escape Ravenwood to unlock Rescue red",Vector2(center,y-38),540,u.WHITE)
	u.button("menu",u.shortcut("Esc","Back to house"),Rect2(center-148,y,296,62),u.AMBER)

func _profile(u,r,p):
	var info = r.journal.profile
	u.text("FIELD JOURNAL",p+Vector2(0,61),37,u.AMBER,580,true)
	var best = u.clock(info.best) if info.best else "—"
	u.text("%d escapes    /    Best: %s    /    Furthest: %d m" % [info.extractions,best,info.longest],p+Vector2(0,130),20,u.WHITE,605)
	u.text("BADGES",p+Vector2(0,198),19,u.TEAL)
	u.text("   •   ".join(info.badges.keys()) if info.badges else "Escape Ravenwood to earn your first badge.",p+Vector2(0,240),19,u.WHITE,605)
	u.text("ZOMBIEPEDIA    %d / 6" % info.kinds.size(),p+Vector2(0,307),19,u.TEAL)
	u.text("   •   ".join(info.kinds.keys()) if info.kinds else "No sightings yet.",p+Vector2(0,352),19,u.WHITE,605)
	u.button("wardrobe","Wardrobe: "+info.outfit+"   >",Rect2(p+Vector2(-200,406),Vector2(400,60)))
	u.button("menu","Back to house",Rect2(p+Vector2(-200,504),Vector2(400,62)),u.AMBER)

func pause(u,r):
	var h = u.h
	var center = h.size/2
	var mode = "Hardcore" if r.s.hard else "Normal"
	var summary = "Ravenwood     •     %s     •     %s" % [mode,u.clock(r.s.time)]
	h.label("PAUSED",center-Vector2(0,118),74,h.LIME,9,h.heavy)
	h.label(summary,center-Vector2(0,36),27)
	h.label(r.objective(),center,18,h.MINT)
	h.action("RESUME")
	h.chip(h.back_to_title_button(),"SAVE & QUIT",h.BLUE)
	var rule = "One life" if r.s.hard else "Refuge checkpoints"
	h.label(rule+"    •    Each save can be resumed once",center+Vector2(0,210),18,h.GOLD)
	if r.message_left > 0:
		h.label(r.message,center-Vector2(0,210),19,h.GOLD)
	_pause_guide(u,r.s.has("siege"))

func _pause_guide(u,siege):
	var h = u.h
	var bottom = h.size/2+Vector2(0,u.canvas.y/2)
	if u.touch:
		h.label("Move with the left stick. Hold Run to sprint.",bottom-Vector2(0,99),18)
		h.label("Tap Use at amber doors. Break sight before hiding.",bottom-Vector2(0,68),18)
		var tip = "Right stick to aim and fire. Hold AUTO to track zombies." if siege else "Drag from Distract and release to throw."
		h.label(tip,bottom-Vector2(0,37),18)
		return
	var move = []
	for id in ["forward","left","back","right"]:
		move.append(u.keys.label(id))
	var items = [[" / ".join(move),"Move"],["Shift","Run"],["C","Sneak"],
		[u.keys.label("interact"),"Use"],["B","Bag"],["Tab","Map"],["Q","Distract"],
		["Esc / "+u.keys.label("pause"),"Resume"],[u.keys.label("mute"),"Sound"]]
	var x = 24.0
	var spans = []
	for pair in items:
		var key = h.font.get_string_size(pair[0],HORIZONTAL_ALIGNMENT_LEFT,-1,16).x+18
		var caption = h.font.get_string_size(pair[1],HORIZONTAL_ALIGNMENT_LEFT,-1,18).x
		spans.append(Vector2(key,caption))
		x += key+caption+26
	var width = x+8
	var fit = minf(1.0,(u.canvas.x-52)/width)
	var scale = u.scale*fit
	var at = u.safe.get_center()+Vector2(-width*scale/2,u.safe.size.y/2-47*u.scale)
	h.draw_set_transform(at,0,Vector2.ONE*scale)
	h.pill(Rect2(0,-26,width,52),Color("120e24dc"),21)
	x = 24
	for i in items.size():
		var span = spans[i]
		h.pill(Rect2(x,-15,span.x,30),h.PAPER,7)
		h.label(items[i][0],Vector2(x+span.x/2,0),16,h.INK,0)
		x += span.x+9
		h.label(items[i][1],Vector2(x+span.y/2,0),18,h.PAPER,0)
		x += span.y+17
	var guide = "Mouse  Turn    •    Wheel  Zoom    •    Click  Throw    •    Right-click  Cancel    •    F  Light    •    R  Transmit"
	if siege:
		guide = "Mouse  Aim    •    Hold "+u.keys.label("attack")+"  Fire    •    Hold "+u.keys.label("auto")+"  Auto-fire    •    Select a slot to switch"
	h.label(guide,Vector2(width/2,-49),17)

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
	if s.has("siege"):
		u.text("Zombies killed    %d" % s.siege.kills,p+Vector2(0,164),21,u.TEAL,560,true)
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
