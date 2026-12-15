extends SceneTree

var failed := false

func _initialize():
	call_deferred("run")

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func click(view, point, button = MOUSE_BUTTON_LEFT):
	var event = InputEventMouseButton.new()
	event.position = point
	event.button_index = button
	event.pressed = true
	view.push_input(event,true)
	event.pressed = false
	view.push_input(event,true)

func key(view, code):
	var event = InputEventKey.new()
	event.keycode = code
	event.pressed = true
	view.push_input(event,true)

func run():
	var view = SubViewport.new()
	root.add_child(view)
	var game = load("res://street.tscn").instantiate()
	view.add_child(game)
	game.set_physics_process(false)
	game.armory.save_path = ""
	var hud = game.hud
	if not hud.has_method("book_button"):
		push_error("The title needs a Zombiepedia button")
		quit(1)
		return
	var book = hud.book
	var cash = game.armory.cash
	for dims in [Vector2i(1280,720),Vector2i(1024,720),Vector2i(1261,1386),Vector2i(836,1386)]:
		view.size = dims
		await process_frame
		check(not hud.book_button().intersects(hud.about_button()),"Both title buttons stay distinct")
		click(view,hud.book_button().get_center())
		check(book.is_open and game.mode == "title","Open the guide without leaving the title")
		check(book.ENTRIES.size() == game.art.CAST.size()-1,"Include every enemy")
		var arrivals = {
			14: ["Clown",2], 15: ["Screamer",3], 16: ["Burrower",3],
			17: ["Medic",4], 18: ["Mime",4], 19: ["The Ringmaster",9], 20: ["The Conductor",10],
			21: ["Firefighter",3], 22: ["Spider Zombie",2], 23: ["Magician",4],
			24: ["Thief",3], 25: ["Necromancer",4],
			26: ["Surfer",1], 27: ["Lifeguard",2], 28: ["The Captain",11],
			29: ["Security Guard",1], 30: ["Shopaholic",2], 31: ["Mascot",12],
		}
		var advice = {
			21: ["explosions","75%","direct"],
			22: ["crawls","fast","low"],
			23: ["teleports","short","purple"],
			24: ["$25","runs","10 seconds"],
			25: ["nearby","fallen","once"],
			26: ["board","sideways"], 27: ["whistle","faster"], 28: ["ring","surf"],
			29: ["whistle","faster"], 30: ["bags","sideways"], 31: ["pink","stomp"],
		}
		var seen = []
		for i in book.ENTRIES.size():
			var tile = book.tile(i)
			for j in i:
				check(not tile.grow(4).intersects(book.tile(j).grow(4)),"Portrait highlights stay separate")
			var bounds = Rect2(book.origin+tile.position*book.zoom,tile.size*book.zoom)
			check(Rect2(Vector2.ZERO,hud.size).encloses(bounds.grow(4*book.zoom)),"Entire portrait fits")
			var screen = book.origin+tile.get_center()*book.zoom
			check(Rect2(Vector2.ZERO,hud.size).has_point(screen),"Portrait fits in the viewport")
			click(view,screen)
			var entry = book.ENTRIES[i]
			check(book.index == i and book.model.get_meta("kind") == entry.kind,"Match portrait, model and entry")
			check(entry.kind > 0 and entry.kind not in seen and entry.behavior and entry.tip,"Each enemy gets distinct advice")
			check((i >= book.FIRST_BOSS) == (entry.kind in game.BOSSES),"Only bosses go under the boss heading")
			if advice.has(entry.kind):
				var copy = (entry.behavior+" "+entry.tip).to_lower()
				for cue in advice[entry.kind]:
					check(cue in copy,"%s profile explains %s" % [entry.title,cue])
				check(book.wrap_lines(entry.behavior,635).size() <= 2 and book.wrap_lines(entry.tip,512).size() <= 2,
					"Keep %s text inside the card" % entry.title)
			if entry.kind in game.BOSSES:
				var district = game.BOSSES.find(entry.kind)
				check(entry.wave == game.WAVE_SETS[district].size(),"Show the final wave for %s" % entry.title)
			if arrivals.has(entry.kind):
				check([entry.title,entry.wave] == arrivals[entry.kind],"Match first encounter for %s" % entry.title)
				arrivals.erase(entry.kind)
			if i > 0:
				check(entry.wave >= book.ENTRIES[i-1].wave,"Browse by wave, ending with the bosses")
			seen.append(entry.kind)
			book.animate(hud,0.12)
		for missing in arrivals.values():
			check(false,"Missing profile for %s" % missing[0])
		var ringmaster = book.ENTRIES[-4]
		check(ringmaster.kind == 19 and "Clowns" in ringmaster.behavior and "charge" in ringmaster.behavior
			and "sideways" in ringmaster.tip,"Explain the Ringmaster's summons, charge and dodge")
		var last = book.ENTRIES[-3]
		check(last.kind == 20 and last.kind == game.BOSSES[5] and
			game.District.LEVELS[5].title == "Central Station","Keep the station boss")
		check(book.ENTRIES[-2].kind == 28 and game.BOSSES[6] == 28,"Keep the Captain")
		check(book.ENTRIES.back().kind == 31 and game.BOSSES.back() == 31,"End with the Mascot")
		check("passengers" in last.behavior and "charge" in last.behavior and "trains" in last.behavior
			and "sideways" in last.tip,"Explain the Conductor's calls, charge and dodge")
		key(view,KEY_RIGHT)
		check(book.index == 0,"Next wraps to the first zombie")
		click(view,hud.size/2,MOUSE_BUTTON_WHEEL_UP)
		check(book.index == book.ENTRIES.size()-1,"Scroll back to the last boss")
		click(view,book.origin+book.arrow(1).get_center()*book.zoom)
		check(book.index == 0,"Click next")
		var before = book.yaw
		var press = InputEventMouseButton.new()
		press.position = book.origin+book.frame().get_center()*book.zoom
		press.button_index = MOUSE_BUTTON_LEFT
		press.pressed = true
		view.push_input(press,true)
		var motion = InputEventMouseMotion.new()
		motion.relative = Vector2(90,0)
		motion.position = press.position+motion.relative
		view.push_input(motion,true)
		press.pressed = false
		view.push_input(press,true)
		check(book.yaw != before and not book.dragging,"Drag turns the model and release ends the turn")
		for code in [KEY_ENTER,KEY_SPACE,KEY_I]:
			key(view,code)
		check(book.is_open and not hud.about_open and game.mode == "title","Guide blocks Play and About")
		key(view,KEY_ESCAPE)
		check(not book.is_open and not book.stage,"Escape releases the preview")
		key(view,KEY_I)
		key(view,KEY_Z)
		check(hud.about_open and not book.is_open,"About blocks the guide")
		key(view,KEY_ESCAPE)
		key(view,KEY_Z)
		check(book.is_open,"Z opens the guide")
		click(view,book.origin+book.back().get_center()*book.zoom)
		check(not book.is_open,"Back closes the guide")
		await process_frame
	check(game.armory.cash == cash and game.enemies.is_empty(),"Reading the guide does not start combat or change cash")
	key(view,KEY_ENTER)
	check(game.mode == "depot","Enter still starts after browsing")
	quit(int(failed))
