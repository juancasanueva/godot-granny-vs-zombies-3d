extends RefCounted

const PANEL = Vector2(1112,630)
const BACK = Rect2(940,21,145,44)
const CARD = Color("352944")
const DIM = Color("c2b6d2")
const TABS = ["OVERVIEW","RECORDS","ZOMBIES","SURVIVAL"]
const Journal = preload("res://survival/journal.gd")
const Patrol = preload("res://survival/patrol.gd")
const SURVIVAL_BADGES = [
	["Last flight","Escape Ravenwood"],
	["Ghost","Escape without being detected"],
	["No second chances","Escape on Hardcore"],
	["Good neighbor","Complete three side stories and escape"],
]
var page := 0
var survival_profile := {}

func zoom(size):
	return minf(1.0,minf((size.x-36)/PANEL.x,(size.y-36)/PANEL.y))

func _header(box, touch):
	return box.grow_individual(0,7,0,7) if touch else box

func _screen(size, box):
	var k = zoom(size)
	return Rect2((size-PANEL*k)/2 + box.position*k,box.size*k)

func back(h):
	var box = _screen(h.safe.size,_header(BACK,h.game.touch))
	box.position += h.safe.position
	return box

func _tab(i):
	return Rect2(324+152*i,21,142,44)

func tab(size, i, touch = null):
	return _screen(size,_header(_tab(i),touch))

func handle(h, event, code, click):
	if code in [KEY_RIGHT,KEY_D,KEY_TAB]:
		select(h,page+1)
	elif code in [KEY_LEFT,KEY_A]:
		select(h,page-1)
	elif click:
		for i in TABS.size():
			if tab(h.safe.size,i,h.game.touch).has_point(event.position-h.safe.position):
				select(h,i)
				break

func select(h, index):
	page = wrapi(index,0,TABS.size())
	if page == 3:
		# A journey is released on return to the title. Read its profile once per visit.
		survival_profile = Journal.new().profile
	if page == 1:
		h.prepare_icons()
	if page == 2:
		if not h.book.atlas and DisplayServer.get_name() != "headless":
			h.book.make_portraits(h)
	else:
		h.book.clear_portraits()

func _bar(h, rect, ratio, color):
	h.pill(rect,h.INK,5)
	if ratio > 0:
		h.pill(Rect2(rect.position,Vector2(rect.size.x*minf(1,ratio),rect.size.y)),color,5)

func _stars(h, center, count, radius = 14):
	for i in 3:
		h.star(center+Vector2((i-1)*29,0),radius,h.GOLD if i<count else Color("665574"),5)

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
	var k = zoom(h.safe.size)
	h.draw_rect(Rect2(Vector2.ZERO,h.size),Color("c4100b21"))
	h.draw_set_transform(h.safe.position+(h.safe.size-PANEL*k)/2,0,Vector2.ONE*k)
	var panel = Rect2(Vector2.ZERO,PANEL)
	h.pill(panel.grow(7),h.INK,33)
	h.pill(panel.grow(3),Color("876392"),30)
	h.pill(panel,Color("241d34"),28)
	h.label("GRANNY'S CAREER",Vector2(171,44),27,h.GOLD,0,h.heavy)
	for i in TABS.size():
		var box = _header(_tab(i),h.game.touch)
		var hot = tab(h.safe.size,i,h.game.touch).has_point(h.get_local_mouse_position()-h.safe.position)
		h.pill(box,h.LIME if i == page else (Color("554068") if hot else CARD),13)
		h.label(TABS[i],box.get_center(),18,h.INK if i == page else h.PAPER,0,h.heavy)
	var exit_box = _header(BACK,h.game.touch)
	h.pill(exit_box,h.GOLD if back(h).has_point(h.get_local_mouse_position()) else h.BLUE,13)
	h.label("BACK" if h.game.touch else "BACK   ESC",exit_box.get_center(),18,h.INK,0,h.heavy)
	if page == 1:
		_records(h,c)
	elif page == 2:
		_zombies(h,c)
	elif page == 3:
		_survival(h)
	else:
		_overview(h,c)
	if c.save_error:
		h.label("Career progress not saved",Vector2(556,614),15,h.RED,0)
	h.draw_set_transform(Vector2.ZERO)

func _overview(h,c):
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
		var at = Vector2(119,445+i*18)
		h.label(h.game.District.LEVELS[i].title,at,16,h.PAPER,0)
		_stars(h,at+Vector2(205,0),c.stars[i],9)
	h.label("Win   •   Mission done   •   50%+ HP",Vector2(219,590),16,h.GOLD,0)
	h.label("ACHIEVEMENTS   %d / %d" % [c.earned(),c.BADGES.size()],Vector2(760,96),18,h.LIME,0,h.heavy)
	for i in c.BADGES.size():
		var at = Vector2(436+331*(i%2),117+123*floori(i/2.0))
		_badge(h,c.BADGES[i],at)

func _badge(h, badge, at):
	var count = mini(h.game.career.value(badge),badge.goal)
	var done = count == badge.goal
	var tint = h.GOLD if done else Color("847599")
	var box = Rect2(at,Vector2(318,111))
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

func duration(seconds: float) -> String:
	@warning_ignore("integer_division")
	var whole = roundi(seconds*1000)/1000
	return "%02d:%02d:%02d" % [whole/3600,whole/60%60,whole%60]

func _fit(h, text, at, width, px, tint):
	var length = h.font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
	h.label(text,at,mini(px,floori(px*width/maxf(length,1))),tint,0)

func _records(h,c):
	var r = c.records
	var endless = h.game.endless
	var metrics = [
		["TOTAL PLAYTIME",duration(r.playtime),h.BLUE],
		["LONGEST SURVIVAL",duration(r.longest),h.MINT],
		["BEST RUN SCORE",str(r.best_score(endless)),h.GOLD],
		["MOST KILLS IN A RUN",str(r.best_kills),h.LIME]
	]
	for i in metrics.size():
		var at = Vector2(152+i*270,136)
		var data = metrics[i]
		h.pill(Rect2(at-Vector2(128,49),Vector2(256,98)),CARD,18)
		h.label(data[0],at-Vector2(0,23),16,DIM,0)
		_fit(h,data[1],at+Vector2(0,12),235,35,data[2])

	h.label("DISTRICT BESTS",Vector2(133,222),21,h.MINT,0,h.heavy)
	for field in [["WAVES CLEARED",320],["SCORE",457],["ENDLESS",600]]:
		h.label(field[0],Vector2(field[1],223),14,DIM,0)
	for i in c.stars.size():
		var y = 261+39*i
		var percent = c.completion(i,h.game.WAVE_SETS[i].size())
		var tint = h.LIME if percent == 100 else h.BLUE
		h.pill(Rect2(24,y-17,661,34),CARD,12)
		_fit(h,h.game.District.LEVELS[i].title,Vector2(131,y),191,17,h.PAPER)
		_bar(h,Rect2(240,y-5,100,10),percent/100.0,tint)
		h.label("%d%%" % percent,Vector2(375,y),17,tint,0)
		_fit(h,str(r.scores.get(i,0)),Vector2(457,y),96,17,h.GOLD)
		var result = "—"
		if endless.best_wave(i) or endless.best_score(i):
			result = "W%d  •  %d" % [endless.best_wave(i),endless.best_score(i)]
		_fit(h,result,Vector2(600,y),152,16,h.PAPER)
	h.label("Campaign progress   •   Endless wave and score",Vector2(355,585),16,DIM,0)
	_equipment(h,r)

func _equipment(h,r):
	var gear = h.game.armory.GEAR
	var top = r.favorite()
	h.pill(Rect2(702,204,386,395),CARD,18)
	h.label("FAVORITE EQUIPMENT",Vector2(895,230),19,h.GOLD,0,h.heavy)
	if top:
		if h.icons.has(top):
			h.draw_texture_rect(h.icons[top],Rect2(721,242,80,80),false)
		_fit(h,gear[top].title,Vector2(927,266),260,24,h.PAPER)
		var uses = r.attacks[top]
		h.label("1 attack" if uses == 1 else "%d attacks" % uses,Vector2(927,295),16,DIM,0)
	else:
		h.label("Use equipment to set a favorite",Vector2(895,274),17,DIM,0)
	var i = 0
	for id in gear:
		var y = 327+i*30
		var tint = h.GOLD if id == top else Color(gear[id].tint)
		var count = r.attacks.get(id,0)
		_fit(h,gear[id].title,Vector2(799,y),166,16,h.PAPER if count else DIM)
		_bar(h,Rect2(896,y-4,106,8),float(count)/maxi(1,r.attacks.get(top,0)),tint)
		_fit(h,str(count),Vector2(1045,y),68,16,tint if count else DIM)
		i += 1

func _zombies(h,c):
	var entries = h.book.ENTRIES
	var total = 0
	for i in entries.size():
		var enemy = entries[i]
		var count = c.records.defeated.get(enemy.kind,0)
		total += count
		var at = Vector2(24+215*(i%5),128+68*floori(i/5.0))
		var tint = Color(enemy.color)
		h.pill(Rect2(at,Vector2(204,63)),CARD,15)
		h.draw_circle(at+Vector2(37,31),28,h.INK)
		h.draw_arc(at+Vector2(37,31),29,0,TAU,40,tint,2.0,true)
		h.book.portrait(h,i,Rect2(at+Vector2(10,4),Vector2(54,54)))
		_fit(h,enemy.title,at+Vector2(134,18),122,16,h.PAPER)
		_fit(h,str(count),at+Vector2(134,44),120,26,tint if count else DIM)
	h.label("DEFEATED BY TYPE",Vector2(154,103),21,h.MINT,0,h.heavy)
	var previous = maxi(0,c.stats.kills-total)
	var caption = "%d lifetime defeats" % c.stats.kills
	if previous:
		caption += "    •    %d before type tracking" % previous
	_fit(h,caption,Vector2(775,103),615,17,h.PAPER)

func _survival(h):
	var info = survival_profile
	var metrics = [
		["SUCCESSFUL ESCAPES",str(info.extractions),h.LIME],
		["FASTEST ESCAPE",duration(info.best) if info.best else "—",h.GOLD],
		["FURTHEST RUN","%d m" % info.longest,h.BLUE],
	]
	for i in metrics.size():
		var at = Vector2(196+360*i,147)
		h.pill(Rect2(at-Vector2(172,59),Vector2(344,118)),CARD,18)
		h.label(metrics[i][0],at-Vector2(0,27),17,DIM,0,h.heavy)
		_fit(h,metrics[i][1],at+Vector2(0,16),308,40,metrics[i][2])

	h.label("SURVIVAL BADGES   %d / %d" % [info.badges.size(),SURVIVAL_BADGES.size()],
		Vector2(286,244),21,h.GOLD,0,h.heavy)
	for i in SURVIVAL_BADGES.size():
		var badge = SURVIVAL_BADGES[i]
		var earned = info.badges.has(badge[0])
		var at = Vector2(24,275+i*82)
		h.pill(Rect2(at,Vector2(524,73)),Color("463049") if earned else CARD,15)
		h.star(at+Vector2(42,36),22,h.GOLD if earned else Color("736183"),5)
		h.label(badge[0],at+Vector2(282,23),20,h.GOLD if earned else h.PAPER,0,h.heavy)
		_fit(h,badge[1],at+Vector2(282,50),420,16,DIM)

	h.label("ZOMBIE SIGHTINGS   %d / %d" % [info.kinds.size(),Patrol.TYPES.size()],
		Vector2(826,244),21,h.MINT,0,h.heavy)
	var i := 0
	for kind in Patrol.TYPES:
		var seen = info.kinds.has(kind)
		var at = Vector2(564,275+i*55)
		h.pill(Rect2(at,Vector2(524,46)),CARD,13)
		h.skull(at+Vector2(36,23),h.MINT if seen else DIM)
		h.label(kind,at+Vector2(195,23),19,h.PAPER,0)
		h.label("SEEN" if seen else "NOT SEEN",at+Vector2(432,23),16,h.MINT if seen else DIM,0,h.heavy)
		i += 1
