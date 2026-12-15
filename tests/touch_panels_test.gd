extends SceneTree

# Run with -- --touch-preview to exercise the touch route.
var view := SubViewport.new()
var game
var failed := false

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func finger(at, down):
	var event := InputEventScreenTouch.new()
	event.position = at
	event.pressed = down
	view.push_input(event,true)

func tap(at):
	finger(at,true)
	finger(at,false)

func _initialize():
	call_deferred("run")

func run():
	view.size = Vector2i(1280,720)
	root.add_child(view)
	game = load("res://street.tscn").instantiate()
	view.add_child(game)
	game.set_physics_process(false)
	game.armory.save_path = ""
	var h = game.hud
	if not OS.get_cmdline_user_args().has("--touch-preview"):
		await process_frame
		check(h.career_back().size.y == 44 and h.book.arrow(1).size == Vector2(46,52),"Desktop header and arrows")
		check(game.companions.swatch(h,0).size == Vector2(36,36),"Desktop swatches")
		quit(int(failed))
		return
	for dims in [Vector2i(1560,720),Vector2i(1280,960)]:
		view.size = dims
		await process_frame
		game.title()
		game.touch.sync(game)
		check_insets(h)
		tap(h.about_button().get_center())
		check(h.about_open and h.about_link(h.centered(h.MIT_LINK).get_center()+Vector2.DOWN*24) == "https://opensource.org/license/mit","About license touch target")
		h.set("ios",true)
		var more = h.centered(h.REPO_LINK).get_center()
		var store = "https://apps.apple.com/developer/juan-casanueva/id427769040"
		check(h.about_link(more) == store and h.about_link(more+Vector2.DOWN*24) == store,
			"More Games links to the developer’s App Store page")
		check(h.about_link(h.centered(h.MIT_LINK).get_center()).is_empty(),"No iOS license target")
		check(h.about_link(more+Vector2.RIGHT*240).is_empty(),"No leftover GitHub hit area")
		tap(h.centered(h.ABOUT_BACK).get_center())
		check(not h.about_open and game.mode == "title","Back closes iOS About")
		h.set("ios",false)
		tap(h.career_button().get_center())
		tap(h.career_view.tab(h.size,2).get_center()+Vector2.DOWN*25)
		check(h.career_open and h.career_view.page == 2,"Tap the lower edge of the Zombies tab")
		var survival_tab = h.career_view.tab(h.size,3,true)
		check(not survival_tab.intersects(h.career_back()),"Survival and Back have separate touch targets")
		tap(survival_tab.get_center()+Vector2.DOWN*25)
		check(h.career_open and h.career_view.page == 3,"Tap the lower edge of the Survival tab")
		check(h.career_back().size.y >= 52,"Career Back is finger sized")
		tap(h.career_back().get_center())
		check(not h.career_open and h.career_view.page == 0,"Back resets Career")
		guide(h)
		tap(h.play_center())
		await process_frame
		companions(h)
		kiosks(h)
		if failed:
			break
	print("Touch panels: ","FAILED" if failed else "passed")
	quit(int(failed))

func check_insets(h):
	# Preview has no notch or home indicator. Check the same logical bounds with both.
	game.touch.safe = Rect2(Vector2(96,0),h.size-Vector2(96,38))
	var book = h.book
	book.layout(h)
	var last = book.tile(book.ENTRIES.size()-1).grow(4)
	check(h.safe.encloses(Rect2(book.origin+last.position*book.zoom,last.size*book.zoom)),"Last boss clears the bottom inset")
	check(h.safe.encloses(h.career_back()),"Career Back fits the safe area")
	var menu = game.companions
	check(h.safe.encloses(menu.card(h,1)) and h.safe.encloses(menu.confirm(h)),"Companion cards and actions clear insets")
	check(h.safe.encloses(game.stations.confirm_rect(h).grow(4)),"Kiosk footer clears the bottom inset")
	game.touch.sync(game)

func guide(h):
	var book = h.book
	tap(h.book_button().get_center())
	check(book.is_open and book.back().size.y >= 56,"Guide Back is finger sized")
	tap(book.origin+book.tile(0).get_center()*book.zoom)
	for side in [-1,1]:
		var arrow = book.arrow(side)
		tap(book.origin+(arrow.get_center()+Vector2.RIGHT*29)*book.zoom)
		check(book.index == (book.ENTRIES.size()-1 if side < 0 else 0),"Arrow edge browses instead of turning")
	var center = book.origin+book.frame().get_center()*book.zoom
	var yaw = book.yaw
	finger(center,true)
	var drag := InputEventScreenDrag.new()
	drag.relative = Vector2.RIGHT*80
	drag.position = center+drag.relative
	view.push_input(drag,true)
	finger(drag.position,false)
	check(book.yaw != yaw and not book.dragging,"Model still turns and releases")
	tap(book.origin+book.back().get_center()*book.zoom)
	check(not book.is_open and game.mode == "title","Guide Back returns to title")

func companions(h):
	var menu = game.companions
	var roster = game.armory.companions
	tap(h.companions_button().get_center())
	tap(menu.card(h,2).get_center())
	for i in roster.TINTS.size():
		var box = menu.swatch(h,i)
		check(box.size.x >= 44 and not box.intersects(menu.upgrade(h)),"Swatches leave room for Upgrade")
		tap(box.get_center()+Vector2.DOWN*21)
		check(roster.colors[2] == i,"Select color %d at its lower edge" % i)
	check(menu.back(h).size.y >= 52,"Companions Back is finger sized")
	tap(menu.confirm(h).get_center())
	check(not menu.is_open and roster.active == 2,"Equip companion")
	tap(h.companions_button().get_center())
	tap(menu.confirm(h).get_center())
	check(not menu.is_open and roster.active == 0,"Go solo")
	tap(h.companions_button().get_center())
	tap(menu.back(h).get_center()+Vector2.DOWN*25)
	check(not menu.is_open and roster.active == 0,"Back cancels browsing")

func kiosks(h):
	var hub = game.stations
	for i in hub.NAMES.size():
		tap(hub._tag(h,i).get_center())
		check(hub.current == i,"Open %s" % hub.NAMES[i])
		if hub.current != i:
			return
		tap(hub.row_rect(h,1).get_center())
		check(hub.cursor == 1,"Tap a row to browse")
		var back = hub._back(h)
		var confirm = hub.confirm_rect(h)
		check(back.size.y >= 56 and confirm.size.y >= 56 and not back.intersects(confirm),"Separate, finger-sized kiosk actions")
		if i == hub.BOARD:
			var extra = hub.extra_rect(h)
			check(back.size.x >= 100 and not confirm.intersects(extra),"Mission footer fits three actions")
			for pair in [[back,"BACK"],[confirm,"PRIMARY"],[extra,"+ SECOND"]]:
				var width = h.heavy.get_string_size(pair[1],HORIZONTAL_ALIGNMENT_LEFT,-1,22).x
				check(width+12 <= pair[0].size.x,"Mission button fits: "+pair[1])
		tap(back.get_center())
		check(hub.current == -1 and game.mode == "depot","Back closes kiosk without confirming")
