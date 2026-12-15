extends RefCounted

const ART = preload("res://art/survival_items.svg")
const CELLS = [
	"Flashlight","Water bottle","Apple","Bottle","Map",
	"Sandwich","Canned food","Chocolate","Juice","Soda",
	"Bandage","First aid kit","Medicine","Stone","Alarm clock",
	"Radio","Portable radio","Battery","Radio battery","Shop key",
	"Lockpick","Granny's Handbag","School Backpack","Hiking Backpack","Expedition Backpack",
]

func icon_region(item):
	var index = CELLS.find(item)
	if index<0:
		return Rect2()
	var size = ART.get_size()/5
	return Rect2(Vector2(index%5,floori(index/5.0))*size,size)

func _picture(u,item,center,width):
	var source = icon_region(item)
	if source.has_area():
		var size = Vector2.ONE*width
		u.h.draw_texture_rect_region(ART,Rect2(center-size/2,size),source)

func draw(u,r):
	var s = r.s
	var search = r.panel == "search"
	var box = Rect2(u.canvas/2-Vector2(338,307),Vector2(676,614))
	u.card(box)
	var p = box.position+Vector2(20,18)
	var title = s.bag_name
	if search:
		title = r.town.sites[r.source].title if r.source in r.town.sites else "On the ground"
	elif u.storage:
		title = "Refuge storage"
	_picture(u,s.bag_name,p+Vector2(29,20),58)
	u.text(title,p+Vector2(261,20),27,u.WHITE,394,true)
	u.h.pill(Rect2(p+Vector2(466,0),Vector2(170,38)),u.INK,14)
	u.text("%d / %d slots" % [s.bag.size(),s.slots],p+Vector2(551,19),19,u.AMBER,145)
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
		_picture(u,name,at+Vector2(39,38),68)
		u.text(name,at+Vector2(202,24),20,u.WHITE,247,true)
		var effect = r.kit.EFFECTS.get(name,"")
		if name in r.kit.PROTECTED:
			effect += "  •  Protected"
		u.text(effect,at+Vector2(202,52),16,u.COOL,247)
		if name in r.kit.RESTORES:
			u.button("consume:"+str(i),_verb(r,name),Rect2(at+Vector2(337,7),Vector2(139,63)))
		u.button("take:"+str(i),"Take",Rect2(at+Vector2(485,7),Vector2(141,63)),u.TEAL)

func _bag(u,r,p):
	var s = r.s
	var stock = s.stash if u.storage else s.bag
	var items = stock.keys()
	var first = _pager(u,p,items.size(),9)
	var title = "PAUSED   •   Health %d     Food %d     Water %d" % [ceili(s.health),ceili(s.hunger),ceili(s.thirst)]
	u.text(title,p+Vector2(220,70),16,u.COOL,432)
	if s.refuge != "":
		u.button("storage","To bag" if u.storage else "To storage",Rect2(p+Vector2(466,47),Vector2(170,47)),u.SKY,17)
	var page = items.slice(first,first+9)
	if u.selected not in page:
		u.selected = page.front() if page else ""
	var slots = 9 if u.storage else mini(9,s.slots-first)
	var height = 88 if slots>6 else 136
	for i in slots:
		var at = p+Vector2(i%3*126,104+floori(i/3.0)*(height+8))
		var box = Rect2(at,Vector2(118,height))
		if i<page.size():
			_slot(u,box,page[i],stock[page[i]])
		else:
			u.card(box,u.INK,u.TILE)
	_details(u,r,p+Vector2(384,104))
	_equipment(u,s,p)
	if not s.contact:
		u.button("transmit",u.shortcut("R","Transmit"),Rect2(p+Vector2(440,441),Vector2(196,57)),u.TEAL)
	else:
		u.text("Radio contact",p+Vector2(538,469),17,u.TEAL)

func _slot(u,box,item,count):
	var active = u.selected==item
	u.button("pick:"+item,"",box,u.TEAL if active else u.TILE)
	if active:
		u.h.pill(box.grow(-4),Color("194559"),10)
	var center = box.get_center()-Vector2(6,7)
	var width = minf(88,box.size.y-32)
	u.h.pill(Rect2(center+Vector2(-width*.33,width*.35),Vector2(width*.66,7)),Color("080e2466"),4)
	_picture(u,item,center,width)
	var badge = box.position+Vector2(95,18)
	u.h.pill(Rect2(badge-Vector2(17,11),Vector2(34,22)),u.INK,9)
	u.text("×%d" % count,badge,14,u.AMBER,30)
	u.text(item,box.get_center()+Vector2(0,box.size.y/2-18),16,u.TEAL if active else u.WHITE,105)

func _details(u,r,p):
	var item = u.selected
	var store = not u.storage and r.s.refuge!=""
	var box = Rect2(p,Vector2(252,280))
	u.h.pill(box,u.INK,14)
	if not item:
		_picture(u,r.s.bag_name,p+Vector2(126,107),128)
		u.text("Nothing stored" if u.storage else "Your bag is empty",p+Vector2(126,202),20,u.COOL,230)
		return
	var y = 33 if store else 55
	_picture(u,item,p+Vector2(126,y),y*2)
	u.text(item,p+Vector2(126,y*2+10),21,u.WHITE,228,true)
	u.text(r.kit.EFFECTS.get(item,""),p+Vector2(126,y*2+38),16,u.AMBER,232)
	if u.storage:
		u.button("withdraw:"+item,"Withdraw",Rect2(p+Vector2(10,203),Vector2(232,64)),u.TEAL)
		return
	var at = p+Vector2(10,123 if store else 169)
	var size = Vector2(112,44 if store else 47)
	u.button("item:"+item,_verb(r,item),Rect2(at,size),u.TEAL,17)
	u.button("drop:"+item,"Drop",Rect2(at+Vector2(120,0),size),u.TILE,17)
	for i in 2:
		var bound = r.s.quick[i]==item
		u.button("quick%d:%s" % [i+1,item],("Bound " if bound else "Bind ")+str(i+1),
			Rect2(at+Vector2(120*i,size.y+7),size),u.SKY if bound else u.TILE,17)
	if store:
		u.button("store:"+item,"Store",Rect2(p+Vector2(10,225),Vector2(232,44)),u.SKY,17)

func _equipment(u,s,p):
	for i in 2:
		var at = p+Vector2(323*i,394)
		u.h.pill(Rect2(at,Vector2(313,42)),u.INK,12)
		u.text("Quick "+str(i+1),at+Vector2(50,21),16,u.COOL)
		if s.quick[i]:
			_picture(u,s.quick[i],at+Vector2(120,21),40)
		u.text(s.quick[i] if s.quick[i] else "Empty",at+Vector2(217,21),16,u.WHITE if s.quick[i] else u.COOL,148)
	u.text("Protected",p+Vector2(51,470),16,u.COOL)
	var gear = s.gear.keys()
	if not gear:
		u.text("None",p+Vector2(165,470),16,u.COOL)
	for i in gear.size():
		var at = p+Vector2(122+i%2*157,(454 if gear.size()>2 else 470)+floori(i/2.0)*32)
		_picture(u,gear[i],at,34)
		u.text(gear[i],at+Vector2(80,0),15,u.WHITE,118)
