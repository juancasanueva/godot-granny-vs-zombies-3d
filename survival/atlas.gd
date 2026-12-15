extends RefCounted

func draw(u,r):
	var s = r.s
	var size = Vector2(684,946) if u.tall else Vector2(984,618)
	var panel = Rect2((u.canvas-size)/2,size)
	u.card(panel)
	var corner = panel.position+Vector2(24,25)
	var map = corner+Vector2(105,0) if u.tall else corner
	var m = 568.0/r.town.bounds.size.y
	var zero = map-r.town.bounds.position*m
	var step = r.town.bounds.size.x*m/3
	var labels = []
	for name in r.town.zones:
		var at = zero+r.town.zones[name]*m
		var cell = Rect2(at-Vector2.ONE*step/2,Vector2.ONE*step)
		var visited = s.seen.has(name)
		var known = visited or name in ["Hospital","Industrial area","Police station"] or s.gear.has("Map")
		u.h.draw_rect(cell.grow(-1),Color("2d4d60") if visited else Color("1b2b42"))
		if visited:
			u.h.draw_rect(cell.grow(-10),Color("638095"),false,5)
		else:
			for i in range(1,9):
				var t = step*i/9
				u.h.draw_line(cell.position+Vector2(t,0),cell.position+Vector2(0,t),u.TILE,2)
				u.h.draw_line(cell.end-Vector2(t,0),cell.end-Vector2(0,t),u.TILE,2)
		labels.append([name if known else "?",at+Vector2(0,-step*.35),u.WHITE if visited else u.COOL])
	for id in s.rooms:
		if id in r.town.rooms:
			var room = r.town.rooms[id]
			u.h.draw_rect(Rect2(zero+room.position*m,room.size*m),u.SKY,false,2)
	for label in labels:
		u.text(label[0],label[1],16,label[2],step-10)
	for id in ["tower","police","beacon"]:
		if s.contact and id != "beacon":
			continue
		var at = zero+r.town.sites[id].p*m
		var color = u.AMBER if id == "beacon" else u.SKY
		u.h.draw_circle(at,15,color)
		u.text({"tower":"T","police":"P","beacon":"H"}[id],at,18,u.INK,0,true)
	for id in s.shelters:
		var at = zero+r.town.sites[id].p*m
		u.h.draw_circle(at,11,u.TEAL)
		u.text("+",at,18,u.INK)
	var player = zero+s.pos*m
	u.h.draw_circle(player,13,u.INK)
	var arrow = PackedVector2Array()
	for angle in [0,2.4,-2.4]:
		arrow.append(player+s.face.rotated(angle)*(17 if angle == 0 else 10))
	u.h.draw_colored_polygon(arrow,u.TEAL)
	var info = corner+(Vector2(318,602) if u.tall else Vector2(695,36))
	var w = 614 if u.tall else 446
	var gap = 28 if u.tall else 53
	u.text("RAVENWOOD   /   N ↑",info,30,u.WHITE,w,true)
	var count = "%s    •    %d / 12 visited    •    %d stories" % [r.town.zone(s.pos),s.seen.size(),s.stories.size()]
	u.text(count,info+Vector2(0,gap),18,u.COOL,w)
	u.text(r.objective(),info+Vector2(0,gap*2),21,u.TEAL,w,true)
	var guide = [
		"P   /   Use the police station radio.",
		"T   /   Power the generator, then use the tower.",
		"Or find a portable radio and its battery.",
		"H   /   Signal from the hospital roof. Board alive.",
		"Triangle: you     + Refuge     Stripes: unexplored",
		"North is up-right on screen. Amber doors open with "+u.shortcut(u.keys.label("interact"),"Use")+"."
	]
	for i in guide.size():
		var tint = u.SKY if i < 3 else (u.AMBER if i == 3 else u.COOL)
		u.text(guide[i],info+Vector2(0,gap*(i+3)),18,tint,w)
	u.button("continue",u.shortcut("Tab","Close map"),Rect2(info.x-138,panel.end.y-76,276,54),u.AMBER)
