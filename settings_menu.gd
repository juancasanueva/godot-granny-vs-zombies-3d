extends RefCounted

enum { AUDIO, GRAPHICS, CONTROLS, ACCESS, DATA }
const TABS = ["Audio","Graphics","Controls","Accessibility","Game Data"]
const COUNTS = [5,3,14,6]
const CHANNELS = ["Master","Music","Effects","Voices","Ambience"]
const PRESETS = ["LOW","MEDIUM","HIGH"]
const OPTIONS = ["Camera shake","Lightning flashes","Dialogue captions","Ground Indicators",
	"Granny Silhouette","Bold crosshair","Vibration"]
const HELP = ["Camera jolts on hits and blasts",
	"Bright flashes during storms",
	"Show Granny’s one-liners on screen",
	"Show circles under Granny and pickups",
	"Show her in gold behind zombies",
	"Use a larger, high-contrast aiming marker",
	"Feel shots, hits and blasts on iPhone"]
const ACTIONS = ["Forward","Back","Strafe left","Strafe right","Attack","Auto-attack","Interact / burst",
	"Jam Burst","Slot 1","Slot 2","Slot 3","Slot 4","Pause","Mute"]
const TOUCH_GUIDE = [
	["Sticks","Move with the left stick. Drag the right stick to aim and fire."],
	["Auto","Hold Auto to aim and attack while you move."],
	["Use","Stand by a crate or object, then tap Use."],
	["Burst","Tap to send jam in all directions."],
	["Slots","Tap a slot at the bottom to switch gear."],
	["Pause","Tap the two bars at the top right."],
	["Board","Tap Board in the depot to start a run."]
]
const FRAME = Vector2(940,616)
const DONE = Rect2(706,538,198,54)
const RESET = Rect2(36,542,180,46)
const PANEL = Color("251d39")
const ROW = Color("342a4a")
const MUTED = Color("c2b9d7")
const ACCENTS = [Color("ffce46"),Color("7fe3ff"),Color("beef55"),Color("d4a3ff"),Color("ff687b")]

var data = preload("res://game_data.gd").new()
var pages := TABS.size()
var wide_targets := false
var is_open := false
var tab := AUDIO
var selected := 0
var dragging := false
var capture := false
var confirming := false
var message := ""

func origin(size: Vector2):
	return ((size-FRAME)/2).round()

func tab_rect(index):
	var stride = 876.0/pages
	return Rect2(36+index*stride,92,stride-8,50)

func row(page, index):
	match page:
		AUDIO: return Rect2(36,169+69*index,868,58)
		GRAPHICS: return Rect2(36+293*index,184,282,296)
		CONTROLS: return Rect2(36+441*floori(index/7.0),162+50*(index%7),427,44)
	if wide_targets:
		# Two columns give touch twice the height of the desktop rows.
		return Rect2(36+441*(index%2),164+118*floori(index/2.0),427,108)
	var stride = 350.0/COUNTS[ACCESS]
	return Rect2(36,164+stride*index,868,stride-8)

func track(size, index):
	return Rect2(origin(size)+Vector2(280,row(AUDIO,index).get_center().y-14),Vector2(507,28))

func _select(page, options):
	tab = wrapi(page,0,pages)
	selected = options.values.quality if tab == GRAPHICS else 0
	message = ""
	data.message = ""
	dragging = false

func _close(game):
	game.settings.save()
	dragging = false
	is_open = false

func _read_only(game):
	return game.touch and tab in [GRAPHICS,CONTROLS]

func _access_option(game, index):
	# The last row is the mouse crosshair on desktop and vibration on touch.
	return OPTIONS.size()-1 if game.touch and index == COUNTS[ACCESS]-1 else index

func _reset(game):
	var options = game.settings
	if tab == CONTROLS:
		options.bindings.reset()
	else:
		var access = range(COUNTS[ACCESS]).map(func(i): return options.ACCESS[_access_option(game,i)])
		var group = [options.AUDIO,["quality"],[],access][tab]
		for id in group:
			options.values[id] = options.DEFAULTS[id]
		options.apply()
	confirming = false
	_select(tab,options)
	message = "Defaults restored"

func _volume(options, size, point):
	var bar = track(size,selected)
	var ratio = clampf((point.x-bar.position.x)/bar.size.x,0,1)
	options.values[options.AUDIO[selected]] = roundi(100*ratio)
	options.audio.apply(options.values)

func _activate(game):
	var options = game.settings
	match tab:
		GRAPHICS:
			options.values.quality = selected
			options.video.apply(selected,options.values.flashes)
		CONTROLS:
			capture = true
		ACCESS:
			var id = options.ACCESS[_access_option(game,selected)]
			options.values[id] = not options.values[id]
			if id == "vibration":
				game.haptics.pulse("hurt")
			if id == "ground_indicators":
				options.apply_ground_indicators()
			if id == "silhouette":
				options.apply_silhouette()
			if id == "flashes":
				options.video.apply(options.values.quality,options.values.flashes)
			if id == "shake" and not options.values.shake:
				game.camera.h_offset = 0
				game.camera.v_offset = 0

func handle(game,event,code,click):
	var hud = game.hud
	var options = game.settings
	var mouse = event is InputEventMouseButton
	var size = hud.size
	if not is_open:
		if game.mode != "pause" and (game.mode != "title" or hud.book.is_open or hud.about_open or hud.career_open):
			return false
		if code != KEY_F1 and not (click and hud.settings_button().has_point(event.position)):
			return false
		is_open = true
		pages = TABS.size() if game.mode == "title" else DATA
		wide_targets = game.touch != null
		_select(AUDIO,options)
		return true
	# All input is modal, including key releases and clicks over the hidden title buttons.
	if data.confirming:
		data.handle(hud,event,code,click)
		return true
	if capture:
		if code == KEY_ESCAPE:
			capture = false
			message = ""
		elif (event is InputEventKey and event.pressed and not event.echo) or (mouse and event.pressed):
			var action = options.bindings.DEFAULTS.keys()[selected]
			message = options.bindings.assign(action,event)
			capture = not message.is_empty()
		return true
	if confirming:
		if code in [KEY_ENTER,KEY_KP_ENTER] or (click and DONE.has_point(event.position-origin(size))):
			_reset(game)
		elif code == KEY_ESCAPE or click:
			confirming = false
		return true
	if dragging:
		if mouse and not event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			dragging = false
		elif event is InputEventMouseMotion:
			dragging = (event.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0
			if dragging:
				_volume(options,size,event.position)
			return true
	if click:
		_mouse(game,event.position)
	elif code != KEY_NONE and not game.touch:
		_key(game,code,event.shift_pressed)
	return true

func _mouse(game,point):
	var size = game.hud.size
	var local = point-origin(size)
	message = ""
	if DONE.has_point(local):
		_close(game)
		return
	for i in pages:
		if tab_rect(i).has_point(local):
			_select(i,game.settings)
			return
	if tab == DATA:
		if data.RESET.has_point(local):
			data.prompt()
		return
	if _read_only(game):
		return
	if RESET.has_point(local):
		confirming = true
		return
	for i in COUNTS[tab]:
		if not row(tab,i).has_point(local):
			continue
		selected = i
		if tab == AUDIO:
			if track(size,i).grow(12).has_point(point):
				dragging = true
				_volume(game.settings,size,point)
		else:
			_activate(game)
		return

func _key(game,code,shift):
	var options = game.settings
	message = ""
	if code in [KEY_ESCAPE,KEY_F1]:
		_close(game)
	elif code == KEY_TAB:
		_select(tab+(-1 if shift else 1),options)
	elif tab == DATA:
		if code in [KEY_ENTER,KEY_KP_ENTER]:
			data.prompt()
	elif code == KEY_R:
		confirming = true
	elif code in [KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT]:
		var delta = -1 if code in [KEY_UP,KEY_LEFT] else 1
		var across = code in [KEY_LEFT,KEY_RIGHT]
		if tab == GRAPHICS:
			selected = clampi(selected+delta,0,2)
			_activate(game)
		elif tab == AUDIO and across:
			var id = options.AUDIO[selected]
			options.values[id] = clampi(options.values[id]+5*delta,0,100)
			options.audio.apply(options.values)
		elif tab == ACCESS and across:
			if options.values[options.ACCESS[_access_option(game,selected)]] != (delta > 0):
				_activate(game)
		else:
			selected = wrapi(selected+delta*(7 if across else 1),0,COUNTS[tab])
	elif code in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]:
		_activate(game)

func gear(h,at,r,tint):
	for i in 8:
		var d = Vector2.RIGHT.rotated(i*PI/4)
		h.draw_line(at+d*r*0.61,at+d*r,tint,r*0.36,true)
	h.draw_arc(at,r*0.56,0,TAU,36,tint,r*0.42,true)

func _left(h,text,at,px,tint):
	var w = h.font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
	h.label(text,at+Vector2(w/2,0),px,tint,0)

func draw(h):
	var options = h.game.settings
	var start = origin(h.size)
	var mouse = h.get_local_mouse_position()-start
	var tint = ACCENTS[tab]
	h.draw_rect(Rect2(Vector2.ZERO,h.size),Color("0d081bc2"))
	h.draw_set_transform(start)
	var box = Rect2(Vector2.ZERO,FRAME)
	h.pill(Rect2(0,8,FRAME.x,FRAME.y).grow(5),h.INK,34)
	h.pill(box.grow(4),Color("655181"),33)
	h.pill(box,PANEL,30)
	gear(h,Vector2(57,46),21,tint)
	h.label("SETTINGS",Vector2(196,45),38,h.PAPER,3,h.heavy)
	var hint = "Changes save on close" if not options.save_error else "Could not save settings"
	if tab == CONTROLS and not options.save_error:
		hint = "Touch controls" if h.game.touch else "In-run controls   •   Duplicates swap"
	elif tab == DATA:
		hint = "Local progress"
	var hint_width = h.font.get_string_size(hint,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x
	h.label(hint,Vector2(900-hint_width/2,46),18,MUTED if not options.save_error else h.RED,0)
	for i in pages:
		var rect = tab_rect(i)
		h.pill(rect,tint if tab == i else (Color("534165") if rect.has_point(mouse) else h.INK),15)
		h.label(TABS[i],rect.get_center(),22,h.INK if tab == i else h.PAPER,0)
	match tab:
		AUDIO: _audio(h,options,mouse)
		GRAPHICS: _graphics(h,options,mouse)
		CONTROLS: _controls(h,options,mouse)
		ACCESS: _access(h,options,mouse)
		DATA:
			data.draw(h,mouse)
			h.draw_set_transform(Vector2.ZERO)
			return
	h.draw_line(Vector2(36,523),Vector2(904,523),Color("564669"),2)
	var prompt = ["← / →   Volume","← / →   Quality","Enter   Rebind","Enter   Toggle"][tab]
	if not message.is_empty():
		prompt = message
	elif h.game.touch:
		prompt = "Drag a slider to adjust volume" if tab == AUDIO else "Tap a setting to turn it on or off"
		if confirming:
			prompt = "Reset "+TABS[tab]+"?"
	elif capture:
		prompt = "Press a key or mouse button   •   Esc cancels"
	elif confirming:
		prompt = "Reset "+TABS[tab]+"?   Enter to confirm"
	else:
		prompt = "Tab   Switch     •     "+prompt
	if not _read_only(h.game):
		h.label(prompt,Vector2(462,565),17,tint if confirming or capture else MUTED,0)
		h.pill(RESET,ROW.lightened(0.1) if RESET.has_point(mouse) else ROW,14)
		var reset = "Reset tab" if h.game.touch else "R   Reset tab"
		h.label("Cancel" if confirming else reset,RESET.get_center(),18,h.PAPER,0)
	h.pill(DONE, h.PAPER if DONE.has_point(mouse) else h.GOLD,16)
	h.label("RESET" if confirming else ("LISTENING" if capture else "DONE"),DONE.get_center(),23,h.INK,0,h.heavy)
	h.draw_set_transform(Vector2.ZERO)

func _background(h,rect,i,mouse):
	if selected == i:
		h.pill(rect.grow(2),ACCENTS[tab],14)
	h.pill(rect,Color("483a61") if rect.has_point(mouse) or selected == i else ROW,12)

func _audio(h,options,mouse):
	for i in CHANNELS.size():
		var rect = row(AUDIO,i)
		_background(h,rect,i,mouse)
		var y = rect.get_center().y
		var value = options.values[options.AUDIO[i]]
		var tint = h.GOLD if selected == i else h.MINT
		_left(h,CHANNELS[i],Vector2(62,y),22,h.PAPER)
		var bar = track(h.size,i)
		var from = bar.position.x-origin(h.size).x
		var x = from+bar.size.x*value/100.0
		h.pill(Rect2(from,y-6,bar.size.x,12),h.INK,6)
		if value:
			h.pill(Rect2(from,y-6,x-from,12),tint,6)
		h.draw_circle(Vector2(x,y),15,h.INK)
		h.draw_circle(Vector2(x,y),11,h.PAPER)
		h.draw_circle(Vector2(x,y),5,tint)
		h.label("%d%%" % value,Vector2(847,y),21,tint,0)

func _graphics(h,options,mouse):
	if h.game.touch:
		h.pill(Rect2(36,184,868,296),ROW,18)
		h.label("iOS GRAPHICS",Vector2(470,304),30,h.BLUE,0,h.heavy)
		h.label("iPhone and iPad use the Low preset for smoother play.",Vector2(470,358),21,h.PAPER,0)
		return
	for i in PRESETS.size():
		var rect = row(GRAPHICS,i)
		var at = rect.get_center()
		_background(h,rect,i,mouse)
		var tint = h.BLUE if i == options.values.quality else MUTED
		for bar in 3:
			var height = 22+bar*18
			h.pill(Rect2(at.x-41+bar*31,at.y-53-height,21,height),tint if bar <= i else h.INK,5)
		h.label(PRESETS[i],at-Vector2(0,12),30,tint,0,h.heavy)
		h.label(["Fastest","Balanced","Most detail"][i],at+Vector2(0,32),21,h.PAPER,0)
		h.label(["No shadows or glow","Short shadows + glow","Full shadows + glow"][i],at+Vector2(0,76),17,MUTED,0)
		h.label(["No anti-aliasing","2× anti-aliasing","4× AA + ambient shading"][i],at+Vector2(0,100),17,MUTED,0)

func _controls(h,options,mouse):
	if h.game.touch:
		for i in TOUCH_GUIDE.size():
			var line = row(CONTROLS,i)
			line.size.x = 868
			h.pill(line,ROW,12)
			_left(h,TOUCH_GUIDE[i][0],Vector2(60,line.get_center().y),22,h.LIME)
			_left(h,TOUCH_GUIDE[i][1],Vector2(204,line.get_center().y),21,h.PAPER)
		return
	var actions = options.bindings.DEFAULTS.keys()
	for i in actions.size():
		var rect = row(CONTROLS,i)
		var y = rect.get_center().y
		_background(h,rect,i,mouse)
		_left(h,ACTIONS[i],Vector2(rect.position.x+20,y),19,h.PAPER)
		var waiting = capture and selected == i
		var key = "Press key…" if waiting else options.bindings.label(actions[i])
		h.pill(Rect2(rect.end.x-158,y-16,146,32),h.GOLD if waiting else h.INK,9)
		h.label(key,Vector2(rect.end.x-85,y),17,h.INK if waiting else h.LIME,0)

func _access(h,options,mouse):
	for i in COUNTS[ACCESS]:
		var rect = row(ACCESS,i)
		var option = _access_option(h.game,i)
		_background(h,rect,i,mouse)
		var y = rect.get_center().y
		var left = rect.position.x+24
		_left(h,OPTIONS[option],Vector2(left,y-rect.size.y*0.21),22,h.PAPER)
		_left(h,HELP[option],Vector2(left,y+rect.size.y*0.225),17,MUTED)
		var enabled = options.values[options.ACCESS[option]]
		# The switch shares the title's line when the row is only half as wide.
		var at = Vector2(rect.end.x-105,y-rect.size.y*0.21 if wide_targets else y)
		if not wide_targets:
			h.label("ON" if enabled else "OFF",at-Vector2(45,0),18,h.MINT if enabled else MUTED,0)
		h.pill(Rect2(at.x,at.y-17,74,34),h.MINT if enabled else h.INK,17)
		h.draw_circle(at+Vector2(56 if enabled else 18,0),12,h.INK if enabled else MUTED)
