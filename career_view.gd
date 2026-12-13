extends RefCounted

const PANEL = Vector2(1112,630)
const BACK = Rect2(940,21,145,44)
const CARD = Color("352944")
const DIM = Color("c2b6d2")

func zoom(size):
	return minf(1.0,minf((size.x-36)/PANEL.x,(size.y-36)/PANEL.y))

func back(size):
	var k = zoom(size)
	return Rect2((size-PANEL*k)/2 + BACK.position*k,BACK.size*k)

func _bar(h, rect, ratio, color):
	h.pill(rect,h.INK,5)
	if ratio > 0:
		h.pill(Rect2(rect.position,Vector2(rect.size.x*minf(1,ratio),rect.size.y)),color,5)

func _stars(h, center, count):
	for i in 3:
		h.star(center+Vector2((i-1)*29,0),14,h.GOLD if i<count else Color("665574"),5)

func button(h):
	var c = h.game.career
	var box = h.career_button()
	var at = box.get_center()
	var tint = h.GOLD if box.has_point(h.get_local_mouse_position()) else h.BLUE
	h.pill(box.grow(3),h.INK,20)
	h.pill(box,Color("282038"),17)
	h.pill(Rect2(at-Vector2(109,14),Vector2(28,28)),tint,8)
	h.label("C",at-Vector2(95,0),17,h.INK,0,h.heavy)
	h.label("CAREER",at-Vector2(32,0),20,tint,0)
	h.label("LV %d" % c.level(),at+Vector2(67,0),17,h.GOLD,0,h.heavy)

func depot(h):
	var c = h.game.career
	h.pill(Rect2(24,85,290,38),Color("19142aeb"),13)
	h.label("LV %d" % c.level(),Vector2(67,104),17,h.GOLD,0,h.heavy)
	var xp = c.stats.xp % c.LEVEL_XP
	_bar(h,Rect2(105,100,80,9),float(xp)/c.LEVEL_XP,h.BLUE)
	if not h.game.endless.active:
		_stars(h,Vector2(254,104),c.stars[h.game.level])
	else:
		h.label("%d XP" % xp,Vector2(249,104),16,h.BLUE,0)

func toast(h):
	var c = h.game.career
	if c.notices.is_empty():
		return
	var at = Vector2(h.size.x-148,135-12*smoothstep(0,0.3,c.notice_time))
	h.pill(Rect2(at-Vector2(130,30),Vector2(260,60)),Color("19142af1"),17)
	var notice = c.notices[0]
	h.star(at-Vector2(103,0),18,h.GOLD,5)
	h.label(notice.heading,at+Vector2(15,-12),14,h.GOLD,0,h.heavy)
	h.label(notice.text,at+Vector2(15,10),17,h.PAPER,0)

func summary(h):
	var c = h.game.career
	var at = h.size/2-Vector2(0,204)
	var message = "LV %d    •    +%d XP" % [c.level(),c.run_xp]
	if c.run_cash:
		message += "    •    +$%d" % c.run_cash
	h.pill(Rect2(at-Vector2(226,22),Vector2(452,44)),h.INK,16)
	h.label(message,at-Vector2(48 if c.run_stars else 0,0),19,h.BLUE,0,h.heavy)
	if c.run_stars:
		_stars(h,at+Vector2(165,0),c.run_stars)
	if c.save_error:
		h.label("Career progress not saved",at-Vector2(0,41),18,h.RED)
	elif not c.run_badges.is_empty():
		h.label("Unlocked: " + "   •   ".join(c.run_badges.slice(-2)),at-Vector2(0,41),18,h.GOLD)

func draw(h):
	var c = h.game.career
	var k = zoom(h.size)
	h.draw_rect(Rect2(Vector2.ZERO,h.size),Color("c4100b21"))
	h.draw_set_transform((h.size-PANEL*k)/2,0,Vector2.ONE*k)
	var panel = Rect2(Vector2.ZERO,PANEL)
	h.pill(panel.grow(7),h.INK,33)
	h.pill(panel.grow(3),Color("876392"),30)
	h.pill(panel,Color("241d34"),28)
	h.label("GRANNY'S CAREER",Vector2(210,44),33,h.GOLD,0,h.heavy)
	h.label("ACHIEVEMENTS",Vector2(577,44),25,h.PAPER,0,h.heavy)
	h.pill(Rect2(707,25,100,38),h.INK,15)
	h.label("%d / %d" % [c.earned(),c.BADGES.size()],Vector2(757,44),19,h.LIME,0,h.heavy)
	h.pill(BACK,h.GOLD if back(h.size).has_point(h.get_local_mouse_position()) else h.BLUE,13)
	h.label("BACK   ESC",BACK.get_center(),18,h.INK,0,h.heavy)
	h.pill(Rect2(24,89,390,110),CARD,18)
	h.label("LEVEL %d" % c.level(),Vector2(109,120),23,h.GOLD,0,h.heavy)
	var xp = c.stats.xp % c.LEVEL_XP
	h.label("%d / %d XP" % [xp,c.LEVEL_XP],Vector2(313,120),18,h.BLUE,0)
	_bar(h,Rect2(46,143,346,12),float(xp)/c.LEVEL_XP,h.BLUE)
	h.label("Next level  +$%d" % c.LEVEL_CASH,Vector2(219,176),16,h.PAPER,0)
	h.label("LIFETIME",Vector2(102,226),20,h.MINT,0,h.heavy)
	h.label("%d XP" % c.stats.xp,Vector2(341,226),16,DIM,0)
	var stats = [["Zombies",c.stats.kills],["Bosses",c.stats.bosses],["Missions",c.stats.missions],
		["Waves",c.stats.waves],["Wins",c.stats.wins],["Endless best",c.stats.endless]]
	for i in stats.size():
		var at = Vector2(86+133*(i%3),281+78*floori(i/3.0))
		h.pill(Rect2(at-Vector2(62,34),Vector2(124,68)),CARD,13)
		h.label(str(stats[i][1]),at-Vector2(0,10),22,h.PAPER,0,h.heavy)
		h.label(stats[i][0],at+Vector2(0,15),14,DIM,0)
	h.label("DISTRICT STARS",Vector2(136,423),20,h.MINT,0,h.heavy)
	for i in c.stars.size():
		var at = Vector2(119,449+i*23)
		h.label(h.game.District.LEVELS[i].title,at,17,h.PAPER,0)
		_stars(h,at+Vector2(205,0),c.stars[i])
	h.label("Win   •   Mission done   •   50%+ HP",Vector2(219,590),16,h.GOLD,0)
	for i in c.BADGES.size():
		var at = Vector2(436+331*(i%2),89+132*floori(i/2.0))
		_badge(h,c.BADGES[i],at)
	if c.save_error:
		h.label("Career progress not saved",Vector2(760,615),15,h.RED,0)
	h.draw_set_transform(Vector2.ZERO)

func _badge(h, badge, at):
	var count = mini(h.game.career.value(badge),badge.goal)
	var done = count == badge.goal
	var tint = h.GOLD if done else Color("847599")
	var box = Rect2(at,Vector2(318,118))
	h.pill(box,Color("563b47") if done else CARD,17)
	if done:
		h.pill(box.grow(-3),Color("463049"),14)
	var pin = at+Vector2(40,37)
	for side in [-1,1]:
		h.draw_line(pin,pin+Vector2(11*side,28),h.RED if done else h.INK,11)
	h.draw_circle(pin,23,h.INK)
	h.draw_circle(pin,20,tint)
	var enamel = Color("974848") if done else CARD
	h.draw_circle(pin,16,enamel)
	var ink = h.PAPER if done else tint
	match badge.stat:
		"bosses":
			h.skull(pin-Vector2(0,2),ink)
		"missions":
			h.draw_line(pin-Vector2(10,0),pin+Vector2(10,0),ink,6)
			h.draw_line(pin-Vector2(0,10),pin+Vector2(0,10),ink,6)
		"endless":
			h.draw_circle(pin,11,ink)
			h.draw_circle(pin+Vector2(5,-4),9,enamel)
		"wins":
			h.draw_rect(Rect2(pin-Vector2(8,2),Vector2(16,11)),ink)
			h.draw_colored_polygon(PackedVector2Array([pin+Vector2(-12,0),pin+Vector2(0,-11),pin+Vector2(12,0)]),ink)
			h.draw_rect(Rect2(pin+Vector2(-3,2),Vector2(6,7)),enamel)
		"waves":
			for y in [-5,3]:
				h.draw_polyline(PackedVector2Array([pin+Vector2(-9,y),pin+Vector2(0,y+5),pin+Vector2(9,y)]),ink,4,true)
		_:
			h.star(pin,14,ink,5 if badge.stat == "stars" else (6 if badge.goal == 500 else 4))
	h.label(badge.title,at+Vector2(188,28),19,h.GOLD if done else h.PAPER,0,h.heavy)
	h.label(badge.hint,at+Vector2(188,54),14,DIM,0)
	_bar(h,Rect2(at+Vector2(19,87),Vector2(181,9)),float(count)/badge.goal,h.LIME if done else h.BLUE)
	h.label("EARNED" if done else "%d / %d" % [count,badge.goal],at+Vector2(260,91),15,h.LIME if done else DIM,0)
