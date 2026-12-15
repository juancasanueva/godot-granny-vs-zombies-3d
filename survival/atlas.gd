extends RefCounted

var _story_ids = preload("res://survival/actions.gd").STORIES.keys()

func draw(u,r):
	var size = Vector2(684,1012) if u.tall else Vector2(1128,670)
	var panel = Rect2((u.canvas-size)/2,size)
	u.card(panel)
	var height = 572.0 if u.tall else 620.0
	var scale = height/r.town.bounds.size.y
	var map_size = r.town.bounds.size*scale
	var map = panel.position+(Vector2((size.x-map_size.x)/2,16) if u.tall else Vector2(25,25))
	_map(u,r,map-r.town.bounds.position*scale,scale,Rect2(map,map_size))
	var left = panel.position+Vector2(20,0) if u.tall else panel.position+Vector2(516,0)
	var width = panel.end.x-left.x-20
	var info = left+Vector2(width/2,0)
	var count = "%s    •    %d / 12 visited" % [r.town.zone(r.s.pos),r.s.seen.size()]
	if u.tall:
		u.text("RAVENWOOD   /   N ↑",left+Vector2(138,612),23,u.WHITE,276,true)
		u.text(count,left+Vector2(470,612),18,u.COOL,346)
	else:
		u.text("RAVENWOOD   /   N ↑",info+Vector2(0,44),30,u.WHITE,width,true)
		u.text(count,info+Vector2(0,82),19,u.COOL,width)
	u.text(r.objective(),info+Vector2(0,644 if u.tall else 122),21,u.TEAL,width,true)
	_checklist(u,r,left+Vector2(0,677 if u.tall else 180),width)
	var guide = [
		"P  Police radio    •    T  Start the generator, then use the tower",
		"Or transmit with a portable radio and its battery.",
		"H  Signal from the hospital roof. Board alive.",
		"Triangle: you     + Refuge     Stripes: unexplored",
		"North is up-right on screen. Amber doors open with "+u.shortcut(u.keys.label("interact"),"Use")+"."
	]
	var guide_top = 835 if u.tall else 415
	for i in guide.size():
		var tint = u.SKY if i < 2 else (u.AMBER if i == 2 else u.COOL)
		u.text(guide[i],info+Vector2(0,guide_top+i*(24 if u.tall else 34)),17 if u.tall else 18,tint,width)
	u.button("continue",u.shortcut("Tab","Close map"),Rect2(info.x-138,panel.end.y-68,276,54),u.AMBER)

func _checklist(u,r,left,width):
	var count = "SIDE STORIES   %d / %d" % [r.s.stories.size(),_story_ids.size()]
	var half = width/2
	u.text(count,left+Vector2(half*.43,0),21,u.AMBER,half*.86,true)
	u.text("Escape with 3 for the Good neighbor badge",left+Vector2(half*1.43,0),16,u.COOL,half*1.14)
	var step = 42 if u.tall else 60
	for i in _story_ids.size():
		var id = _story_ids[i]
		var done = id in r.s.stories
		var point = left+Vector2(i%2*(half+5),step*(1+floori(i/2.0)))
		var box = Rect2(point-Vector2(0,step/2-3),Vector2(half-5,step-6))
		u.h.pill(box,Color("1a4447") if done else u.TILE,10)
		_badge(u,point+Vector2(23,0),str(i+1),u.TEAL if done else u.AMBER)
		var title = r.town.sites[id].title
		var w = minf(box.size.x-82,u.h.font.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x)
		u.text(title,point+Vector2(47+w/2,0),19,u.TEAL if done else u.WHITE,w)
		var status = Vector2(box.end.x-22,point.y)
		if done:
			u.text("✓",status,22,u.TEAL)
		else:
			u.h.draw_circle(status,9,u.EDGE,false,2,true)

func _badge(u,point,caption,color):
	u.h.draw_circle(point,16,u.INK)
	u.h.draw_circle(point,14,color)
	u.text(caption,point,17,u.INK,0,true)

func _map(u,r,zero,m,bounds):
	var s = r.s
	var step = r.town.bounds.size.x*m/3
	var player = zero+s.pos*m
	var pins = {}
	for id in ["tower","police","beacon"]+s.shelters.keys()+_story_ids:
		if s.contact and id in ["tower","police"]:
			continue
		pins[id] = zero+r.town.sites[id].p*m
	for id in pins:
		var site = pins[id]
		if site.distance_to(player)<34:
			pins[id] = _offset_pin(site,player,pins.values(),bounds)
	var labels = []
	var markers = pins.values()+[player]
	for name in r.town.zones:
		var at = zero+r.town.zones[name]*m
		var cell = Rect2(at-Vector2.ONE*step/2,Vector2.ONE*step)
		var visited = s.seen.has(name)
		var known = visited or name in ["Hospital","Industrial area","Police station"] or s.gear.has("Map")
		u.h.draw_rect(cell.grow(-1),Color("2d4d60") if visited else Color("1b2b42"))
		if visited:
			u.h.draw_rect(cell.grow(-3),Color("638095"),false,3)
		else:
			for i in range(1,9):
				var t = step*i/9
				u.h.draw_line(cell.position+Vector2(t,0),cell.position+Vector2(0,t),u.TILE,2)
				u.h.draw_line(cell.end-Vector2(t,0),cell.end-Vector2(0,t),u.TILE,2)
		labels.append([name if known else "?",_label_box(cell,markers),u.WHITE if visited else u.COOL])
	for id in s.rooms:
		if id in r.town.rooms:
			var room = r.town.rooms[id]
			u.h.draw_rect(Rect2(zero+room.position*m,room.size*m),u.SKY,false,2)
	for label in labels:
		u.text(label[0],label[1].get_center(),16,label[2],label[1].size.x)
	for id in pins:
		var at = pins[id]
		var target = zero+r.town.sites[id].p*m
		if at != target:
			u.h.draw_line(target,at,u.WHITE,3,true)
		if id in _story_ids:
			_badge(u,at,str(_story_ids.find(id)+1),u.TEAL if id in s.stories else u.AMBER)
		elif id in s.shelters:
			u.h.draw_circle(at,11,u.TEAL)
			u.text("+",at,18,u.INK)
		else:
			_badge(u,at,{"tower":"T","police":"P","beacon":"H"}[id],u.AMBER if id=="beacon" else u.SKY)
	u.h.draw_circle(player,13,u.INK)
	var arrow = PackedVector2Array()
	for angle in [0,2.4,-2.4]:
		arrow.append(player+s.face.rotated(angle)*(17 if angle == 0 else 10))
	u.h.draw_colored_polygon(arrow,u.TEAL)

# Keep the player at the true position. Slide only the obscured pin to the
# closest clear spot on the ring around the player, with a line back to its site.
func _offset_pin(site,player,points,bounds):
	var best = site
	var distance = INF
	for i in 12:
		var p = player+Vector2.UP.rotated(i*TAU/12)*36
		if not bounds.grow(-16).has_point(p) or p.distance_to(site)>=distance:
			continue
		if points.any(func(other): return other!=site and p.distance_to(other)<34):
			continue
		best = p
		distance = p.distance_to(site)
	return best

# Prefer the top of each district. If a marker blocks a line, use the
# widest remaining space rather than drawing the name through a pin.
func _label_box(cell,markers):
	var center = cell.get_center()
	var best = Rect2()
	for y in [cell.position.y+15,cell.end.y-15,center.y,center.y-28,center.y+28]:
		var left = cell.position.x+6
		var right = cell.end.x-6
		for p in markers:
			if absf(p.y-y)<28:
				if p.x<center.x:
					left = maxf(left,p.x+19)
				else:
					right = minf(right,p.x-19)
		if right-left>best.size.x:
			best = Rect2(left,y-12,right-left,24)
			if best.size.x>=cell.size.x-12:
				break
	return best
