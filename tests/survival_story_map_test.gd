extends SceneTree

const STORIES = preload("res://survival/actions.gd").STORIES

class Run:
	var panel = "map"
	var game = {touch=null,settings={bindings=preload("res://bindings.gd").new()}}
	var town = preload("res://survival/town.gd").new()
	var message_left = 0.0
	var s = {pos=Vector2.ZERO,face=Vector2.UP,contact=false,seen={"Granny's house":true},
		rooms={},shelters={},gear={},stories={}}

	func objective():
		return "Call rescue  •  Police, tower or portable radio"

class Sample:
	extends "res://hud.gd"
	var render: Callable
	var captions = {}

	func label(text,pos,px,tint := PAPER,border := 4,face = font):
		var extent = face.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,px)
		if not captions.has(text):
			captions[text] = []
		captions[text].append(Rect2(pos-extent/2,extent))
		super.label(text,pos,px,tint,border,face)

	func _process(_dt):
		pass

	func _draw():
		render.call(self)

var failed = false
var draws = 0

func check(ok,rule):
	if not ok:
		push_error(rule)
		failed = true

func verify(h,ui,r,safe):
	var before = r.s.duplicate(true)
	h.captions.clear()
	ui.draw(h,r)
	draws += 1
	check(before == r.s,"Opening the map must not change the run")
	check(safe.encloses(ui.rects["continue"]),"Close map within the safe area")
	var labels = h.captions
	check(r.objective() in labels and "H" in labels and "+" in labels,"Keep rescue and refuge guidance")
	check(("?" in labels) == not r.s.gear.has("Map"),"Plot stories without revealing unknown district names")
	check("SIDE STORIES   %d / 6" % r.s.stories.size() in labels,"Progress counts this run's completed stories")
	var checks = labels.get("✓",[])
	check(checks.size()==r.s.stories.size(),"One checkmark per completed story")
	var drawn = []
	for text in labels:
		for rect in labels[text]:
			check(Rect2(Vector2.ZERO,ui.canvas).encloses(rect),"Map caption fits: "+text)
			for other in drawn:
				if rect.intersects(other):
					check(false,"Map caption overlaps: %s %s vs %s" % [text,rect,other])
			drawn.append(rect)
	# Recover the map projection from two independent rescue landmarks.
	var hospital = labels.H[0].get_center()
	var police = labels.P[0].get_center()
	var scale = (police.y-hospital.y)/(r.town.sites.police.p.y-r.town.sites.beacon.p.y)
	var zero = hospital-r.town.sites.beacon.p*scale
	var pins = [hospital,police,labels.T[0].get_center(),zero+r.s.pos*scale]
	for refuge in labels["+"]:
		pins.append(refuge.get_center())
	for i in STORIES.size():
		var id = STORIES.keys()[i]
		var site = r.town.sites[id]
		var numbers = labels.get(str(i+1),[])
		check(site.title in labels and numbers.size()==2,"Matching pin and checklist entry: "+id)
		if numbers.size()!=2 or site.title not in labels:
			continue
		var title = labels[site.title][0]
		var pin = numbers[0].get_center()
		for other in pins:
			check(pin.distance_to(other)>=32,"Story pin clear of other markers: "+id)
		pins.append(pin)
		if r.s.pos == site.p:
			check(pin.distance_to(zero+site.p*scale)<=40,"Pin stays near the player at the encounter")
		else:
			check(pin.is_equal_approx(zero+site.p*scale),"Pin follows this run's site: "+id)
		var row = numbers[1].get_center()
		check(row.y==title.get_center().y and row.x<title.position.x and title.size.y>=18,
			"Readable title beside its number: "+id)
		var checked = checks.any(func(box):
			return box.get_center().y==row.y and box.position.x>title.end.x and box.position.x-row.x<320)
		check(checked == r.s.stories.has(id),"Checkmark on the correct entry: "+id)

func _initialize():
	var ui = preload("res://survival/interface.gd").new()
	var r = Run.new()
	var hud = Sample.new()
	hud.game = r.game
	hud.render = func(h):
		for safe in [Rect2(0,0,1280,720),Rect2(64,20,1332,654),Rect2(16,28,720,1080)]:
			r.game.touch = null if safe.size.x==1280 else {safe=safe}
			h.size = safe.end
			# These three layouts exercise both possible locations of each story.
			for layout in 3:
				r.town.generate(layout)
				var count = 3*layout
				r.s.stories.clear()
				for i in count:
					r.s.stories[STORIES.keys()[5-i]] = true
				r.s.shelters = {safe_0=true,safe_1=true,safe_2=true,safe_3=true}
				r.s.gear = {"Map":true} if count else {}
				r.s.pos = r.town.sites.cat.p if count==3 else Vector2.ZERO
				verify(h,ui,r,safe)
	root.add_child(hud)
	finish.call_deferred()

func finish():
	await process_frame
	await process_frame
	check(draws>=9,"Render each layout and progress state")
	print("Survival story map: ","FAILED" if failed else "OK")
	quit(int(failed))
