extends RefCounted

func draw(u,r):
	var s = r.s
	var search = r.panel == "search"
	var box = Rect2(u.canvas/2-Vector2(338,307),Vector2(676,614))
	u.card(box)
	var p = box.position+Vector2(20,18)
	var cx = p.x+318
	var title = s.bag_name
	if search:
		title = r.town.sites[r.source].title if r.source in r.town.sites else "On the ground"
	elif u.storage:
		title = "Refuge storage"
	u.text(title,Vector2(cx-85,p.y+18),27,u.WHITE,446,true)
	u.text("%d / %d slots" % [s.bag.size(),s.slots],Vector2(cx+236,p.y+18),19,u.AMBER,153)
	if search:
		_search(u,r,p)
	else:
		_bag(u,r,p)
	u.button("continue",u.shortcut("Esc","Close"),Rect2(p+Vector2(465,519),Vector2(171,59)),u.AMBER)

func _pager(u,p,total,per):
	var pages = maxi(1,ceili(float(total)/per))
	u.page = clampi(u.page,0,pages-1)
	if u.page > 0:
		u.button("prev","<   Prev",Rect2(p+Vector2(0,519),Vector2(130,59)))
	if u.page+1 < pages:
		u.button("next","Next   >",Rect2(p+Vector2(253,519),Vector2(130,59)))
	if pages > 1:
		u.text("%d / %d" % [u.page+1,pages],p+Vector2(191,548),18,u.COOL)
	return u.page*per

func _verb(r,item):
	if item in ["Bottle","Stone"]: return "Aim"
	if item == "Alarm clock": return "Set"
	if item == "Radio": return "Play"
	if item == "Flashlight": return "Toggle"
	if item in r.kit.RESTORES:
		match r.kit.RESTORES[item][0]:
			"thirst": return "Drink"
			"hunger": return "Eat"
			"charge": return "Charge"
	return "Use"

func _search(u,r,p):
	var s = r.s
	var items = s.drops[r.source].items if r.source in s.drops else s.loot.get(r.source,[])
	u.text("LIVE  •  Time keeps moving. Use supplies here if your bag is full.",p+Vector2(318,60),17,u.RED,632)
	var first = _pager(u,p,items.size(),5)
	for i in range(first,mini(first+5,items.size())):
		var name = items[i]
		var at = p+Vector2(0,87+(i-first)*85)
		u.h.pill(Rect2(at,Vector2(636,77)),u.TILE,12)
		u.text(name,at+Vector2(169,24),21,u.WHITE,319,true)
		var effect = r.kit.EFFECTS.get(name,"")
		if name in r.kit.PROTECTED:
			effect += "  •  Protected"
		u.text(effect,at+Vector2(169,52),16,u.COOL,319)
		if name in r.kit.RESTORES:
			u.button("consume:"+str(i),_verb(r,name),Rect2(at+Vector2(337,7),Vector2(139,63)))
		u.button("take:"+str(i),"Take",Rect2(at+Vector2(485,7),Vector2(141,63)),u.TEAL)

func _bag(u,r,p):
	var s = r.s
	var stock = s.stash if u.storage else s.bag
	var items = stock.keys()
	var first = _pager(u,p,items.size(),9)
	var title = "PAUSED   •   Health %d     Food %d     Water %d" % [ceili(s.health),ceili(s.hunger),ceili(s.thirst)]
	u.text(title,p+Vector2(220,65),16,u.COOL,432)
	if s.refuge != "":
		u.button("storage","To bag" if u.storage else "To storage",Rect2(p+Vector2(466,40),Vector2(170,51)),u.SKY,17)
	if not items:
		u.text("Nothing stored" if u.storage else "Your handbag is empty",p+Vector2(318,184),23,u.COOL)
		u.text("Search a container to collect supplies.",p+Vector2(318,224),18,u.WHITE)
	elif u.selected not in items.slice(first,first+9):
		u.selected = items[first]
	for i in range(first,mini(first+9,items.size())):
		var name = items[i]
		var pos = p+Vector2((i-first)%3*215,100+floori((i-first)/3.0)*62)
		u.button("pick:"+name,"%s  ×%d" % [name,stock[name]],Rect2(pos,Vector2(206,55)),u.TEAL if name == u.selected else u.TILE,17)
	var item = u.selected
	if item in stock:
		u.text(item+"   /   "+r.kit.EFFECTS.get(item,""),p+Vector2(318,308),20,u.AMBER,614)
		var actions = {"withdraw":"Withdraw"} if u.storage else {
			"item":_verb(r,item),"drop":"Drop","quick1":"Bind 1","quick2":"Bind 2"}
		if not u.storage and s.refuge != "":
			actions.store = "Store"
		var w = 644.0/actions.size()
		var x = p.x
		for action in actions:
			u.button(action+":"+item,actions[action],Rect2(x,p.y+333,w-8,56),u.SKY if x == p.x else u.TILE,18)
			x += w
	var slots = [s.quick[0] if s.quick[0] else "Empty",s.quick[1] if s.quick[1] else "Empty"]
	u.text("Quick 1: %s    /    Quick 2: %s" % slots,p+Vector2(318,416),17,u.COOL,628)
	var equipment = "  •  ".join(s.gear.keys()) if s.gear else "None"
	u.text("Protected:  "+equipment,p+Vector2(214,469),16,u.WHITE,414)
	if not s.contact:
		u.button("transmit",u.shortcut("R","Transmit"),Rect2(p+Vector2(440,441),Vector2(196,57)),u.TEAL)
	else:
		u.text("Radio contact",p+Vector2(538,469),17,u.TEAL)
