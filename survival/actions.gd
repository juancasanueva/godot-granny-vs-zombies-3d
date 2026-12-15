extends RefCounted

const STORIES = {
	"survivor":"Survivor rescued • the side entrance is clear.",
	"cat":"Mittens is safe! She left muddy prints all over your coat.",
	"restore":"Park grid restored • lanterns will stay on.",
	"diary":"Diary: The ambulances took everyone north. Head for the roof.",
	"cache":"Supply cache • collect the provisions at a refuge.",
	"origin":"Lab note: The sickness started in the water below the mill."
}

func objective(r) -> String:
	var s = r.s
	if s.refuge!="":
		return "Safe house  •  Open your bag for storage"
	if s.hidden!="":
		return "Hidden  •  Wait for the search to end"
	if s.countdown==0:
		return "Board the helicopter on the roof"
	if s.countdown>0:
		return "Stay alive  •  Rescue in %ds" % ceili(s.countdown)
	if s.contact:
		return "Signal the roof beacon" if r.town.height(s.pos)>2 else "Reach Ravenwood Hospital  •  North"
	if s.gear.has("Portable radio") and s.gear.has("Radio battery"):
		return "Open your bag to transmit"
	if s.power:
		return "Transmit at the tower console"
	if s.time<20 and r.town.room(s.pos)=="home":
		return "Search the pantry or head outside"
	return "Call rescue  •  Police, tower or portable radio"

func target(r) -> Dictionary:
	var s = r.s
	if s.refuge!="":
		return {id=s.refuge,kind="leave",title="Leave refuge"}
	if s.hidden!="":
		return {id=s.hidden,kind="leave",title="Step out"}
	var best = {}
	var distance := 2.15
	if s.has("siege"):
		if not s.siege.armed and s.pos.distance_to(s.siege.crate)<=1.5:
			return {id="crate",kind="crate",title="Take supplies"}
		var pad = r.town.sites.board.p
		if s.countdown==0 and s.pos.distance_to(pad)<distance and r.town.clear(s.pos,pad):
			return {id="board",kind="board",title="Board"}
	for id in s.drops:
		var drop = s.drops[id]
		var d = s.pos.distance_to(drop.p)
		if d<distance and r.town.clear(s.pos,drop.p):
			distance = d
			best = {id=id,kind="container",title="Recover "+drop.items[0]}
	if best:
		return best
	for id in r.town.sites:
		var site = r.town.sites[id]
		var opening = site.kind in ["door","window"]
		var p = site.center if opening else site.p
		var d = s.pos.distance_to(p)
		if d>=distance or id in s.stories:
			continue
		if opening:
			if d>1.8 or absf(s.pos.x-p.x)>1.24:
				continue
		elif not r.town.clear(s.pos,p):
			continue
		var text = site.title
		match site.kind:
			"container":
				if not s.loot[id]:
					continue
				text = "Search "+text
			"door","window":
				if id in s.broken:
					continue
				text = ["Open ","Close ","Unlock ","Unblock "][s.doors[id]]+site.kind
			"hide": text = "Hide • "+text
			"board": text = "Board" if s.countdown==0 else "Helipad"
			"safe": text = "Enter refuge"
			"light": text = "Switch lights"
		distance = d
		best = {id=id,kind=site.kind,title=text}
	return best

func handle(r,action):
	var s = r.s
	var parts = action.split(":",true,1)
	var arg = parts[1] if parts.size()>1 else ""
	match parts[0]:
		"use": _use(r,r.target())
		"lock","block","break": _door(r,r.target(),action)
		"crouch": s.crouch = not s.crouch
		"light": r.say(r.kit.use_item(s,"Flashlight"))
		"transmit": r.say(r.kit.rescue(s,"portable"))
		"take","consume":
			if r.panel!="search":
				return
			r.say(r.kit.take(s,r.source,int(arg),parts[0]=="consume"))
			if not s.drops.has(r.source) and not s.loot.get(r.source,[]):
				r.show_panel("play")
		"quick1","quick2":
			var slot = int(parts[0].right(1))-1
			if arg!="" and s.bag.has(arg):
				s.quick[slot] = arg
				r.say("Quick slot %d • %s" % [slot+1,arg])
			elif s.quick[slot]!="":
				_item(r,s.quick[slot])
		"drop": r.say(r.kit.drop(s,arg))
		"store","withdraw": r.say(r.kit.stash(s,arg,parts[0]=="withdraw"))
		"item": _item(r,arg)
		"cancel": r.aim_item = ""
		"distract":
			for item in r.kit.DISTRACTIONS:
				if s.bag.has(item):
					_item(r,item)
					return
			r.say("Find a bottle, stone, alarm clock or radio.")

func _item(r,item):
	if not r.s.bag.has(item):
		return
	# Closing the bag releases inputs. A throw started in live play must not.
	if item in r.kit.DISTRACTIONS and r.panel=="bag":
		r.show_panel("play")
	if item in ["Bottle","Stone"]:
		r.aim_item = item
		r.say("Aim and release • cancel to keep it")
	elif item in ["Alarm clock","Radio"]:
		r.say(r.kit.distract(r.s,item,r.s.pos))
	elif item=="Lockpick":
		r.say("Use at a locked door.")
	else:
		r.say(r.kit.use_item(r.s,item))

func landing(r,point: Vector2) -> Vector2:
	var from = r.s.pos
	var end = from+(point-from).limit_length(13.0)
	var hit = r.town.ray(from,end)
	# Land on the near side of a wall rather than attracting a listener behind it.
	if hit!=end:
		hit = hit.move_toward(from,.38)
	return hit

func toss(r,point: Vector2):
	if r.aim_item=="" or r.panel!="play":
		return
	r.say(r.kit.distract(r.s,r.aim_item,landing(r,point)))
	r.game.sound("clang" if r.aim_item=="Bottle" else "bounce")
	r.aim_item = ""

func _door(r,t,action):
	if not t or t.kind not in ["door","window"]:
		return
	var s = r.s
	var id = t.id
	var site = r.town.sites[id]
	var state = s.doors[id]
	var inside = r.town.inside(s.pos)
	var next = 0 if state==1 else 1
	if action=="break" and t.kind=="window":
		s.broken[id] = true
		next = 1
	elif action in ["lock","block"]:
		if not inside or t.kind!="door":
			r.say("Secure doors from inside")
			return
		next = 2 if action=="lock" else 3
	elif state==2 and not inside and not (id.begins_with("shop_") and s.gear.has("Shop key")):
		if not s.bag.has("Lockpick"):
			r.say("Locked • try another door or window")
			return
		r.kit.use_item(s,"Lockpick")
	elif state==3 and not inside:
		r.say("Barricaded from inside")
		return
	if next!=1:
		var area = site.rect.grow(.36)
		if area.has_point(s.pos) or s.enemies.any(func(e):return area.has_point(e.p)):
			r.say("Step clear of the doorway")
			return
	s.doors[id] = next
	r.town.apply(s.doors)
	_noise(s,site.center,20.0 if action=="break" else 5.0,t.kind)
	r.game.sound("clang" if action=="break" else "unbox")
	r.say(["Closed","Open","Locked","Barricaded"][next])

func _use(r,t):
	if not t or r.panel!="play":
		return
	var s = r.s
	match t.kind:
		"crate":
			if r.siege.collect(s):
				r.game.sound("unbox")
		"leave":
			s.refuge = ""
			s.hidden = ""
		"door","window": _door(r,t,"use")
		"container":
			r.source = t.id
			_noise(s,s.pos,3.0,"search")
			r.show_panel("search")
			r.game.sound("unbox")
		"hide":
			s.hidden = t.id
			s.lit = false
			r.say("A witness can still find you")
		"safe":
			if r.patrol.active(s):
				r.say("Lose your pursuers first")
				return
			s.refuge = t.id
			if not s.shelters.has(t.id) and not s.hard and t.id=="safe_%d"%posmod(s.run_seed,4):
				s.stash["Sandwich"] = s.stash.get("Sandwich",0)+1
			s.shelters[t.id] = true
			s.lit = false
			if not s.hard:
				r.checkpoint = s.duplicate(true)
			r.say("Secure refuge" if s.hard else "Checkpoint saved")
		"light":
			s.lights[t.id] = not s.lights.get(t.id,false)
			r.say("Lights on" if s.lights[t.id] else "Lights off")
		"fountain":
			s.thirst = 100.0
			r.game.sound("slurp")
			r.say("Thirst quenched")
		"alarm":
			_car_alarm(r,r.town.sites[t.id].p,"Alarm! Move away")
			r.game.sound("bell")
		"stairs": r.say("Walk north up the stairs")
		"story":
			s.stories[t.id] = true
			r.say(STORIES.get(t.id,t.title))
			if t.id in ["cache","survivor","cat"]:
				s.stash["Water bottle"] = s.stash.get("Water bottle",0)+1
			r.game.sound("ready")
		_:
			r.say(r.kit.rescue(s,t.kind))
			if t.kind=="beacon" and s.countdown>=0 and not s.has("siege"):
				r.start_siege()
			if s.won:
				r.finish(true)
			elif s.contact:
				r.game.sound("ready")

func _noise(s,p,radius,kind):
	if radius>0:
		s.sounds.append({p=p,radius=radius,kind=kind})

func _car_alarm(r,p,message="Car alarm  •  Watch for a crowd"):
	_noise(r.s,p,40.0,"alarm")
	r.say(message)

func walk(r,dt,motion,sprint):
	var s = r.s
	if s.hidden!="" or s.refuge!="":
		motion = Vector2.ZERO
	s.running = sprint and not s.exhausted and not s.crouch and not motion.is_zero_approx()
	var speed = 6.4 if s.running else (2.0 if s.crouch else 4.0)
	var at = r.town.move(s.pos,motion.limit_length()*dt*speed,s)
	if s.has("siege"):
		# The incoming horde owns the stairwell until extraction.
		at.y = minf(at.y,r.town.ROOF.end.y-.05)
	if r.town.car_hit!=null:
		_car_alarm(r,r.town.car_hit)
	var travel = at.distance_to(s.pos)
	s.stride = move_toward(s.stride,1.0 if travel>0 else 0.0,dt*9)
	if travel==0:
		return
	if r.game.touch and not (s.has("siege") and r.ui.fire):
		s.face = s.pos.direction_to(at)
	s.pos = at
	s.distance += travel
	s.step_in -= travel
	if s.step_in<=0:
		s.step_in = 1.15
		var radius = 12.0 if s.running else (1.0 if s.crouch else 4.0)
		var splash = s.running and r.town.in_puddle(at)
		if splash:
			radius += 4.0
		for id in s.broken:
			if r.town.sites[id].center.distance_to(at)<1.6:
				radius += 8.0
		if not r.town.inside(at):
			radius *= lerpf(.90,.45,r.game.weather.intensity)
		if s.thunder<=0:
			_noise(s,at,radius,"splash" if splash else "step")

func environment(r,dt):
	var s = r.s
	var zone = r.town.zone(s.pos)
	if not s.has("siege") and s.time>=s.alarm_at:
		# Congregate existing patrols at a fixed sound source, never at the player.
		s.alarm_at += 74.0+posmod(s.run_seed+int(s.time),37)
		var car = r.town.sites.get("car_"+zone)
		if car and s.refuge=="":
			_car_alarm(r,car.p)
	var light = r.town.room(s.pos)+"_light"
	s.dark = not s.lights.get(light,false) and (r.town.inside(s.pos) or
		(s.outage and zone not in ["Hospital","Police station"] and not ("restore" in s.stories and zone=="Park")))
	if s.countdown>=0:
		s.rotor_in -= dt
		if s.rotor_in<=0:
			s.rotor_in = 7.0
			_noise(s,r.town.sites.board.p,lerpf(16,45,1.0-s.countdown/90.0),"rotor")
