extends Control

const TITLE_LOGO = preload("res://art/title.webp")
const INK = Color("1b112b")
const PAPER = Color("fff3d4")
const GOLD = Color("ffce46")
const LIME = Color("beef55")
const MINT = Color("49f4cc")
const RED = Color("ff4b57")

var game
var safe: Rect2:
	get: return game.touch.safe if game.touch else Rect2(Vector2.ZERO,size)
var time := 0.0
var last_mode := ""
var mode_started := 0.0
const BACKDROP_FADE := 0.15
var font := SystemFont.new()
var heavy := FontVariation.new()
var shade := GradientTexture2D.new()
var button := Rect2()
const NORMAL_RAIN = 250
const HEAVY_RAIN = 730
var rain := []
var streak := GradientTexture2D.new()
var focus := 0.0
var icons := {}
var icon_models := {}
const UPGRADE = Rect2(-345,222,350,48)
const EXIT = Rect2(-544,216,170,54)
const CHOOSE = Rect2(205,116,330,62)
const REFILL = Rect2(205,54,330,48)
const BLUE = Color("7fe3ff")
const REPO = "github.com/juancasanueva/godot-granny-vs-zombies-3d"
const REPO_LINK = Rect2(-271,88,542,58)
const MIT_LINK = Rect2(46,30,162,42)
const MORE_GAMES_LINK = Rect2(-130,88,260,58)
const APP_STORE_URL = "https://apps.apple.com/developer/juan-casanueva/id427769040"
const ABOUT_BACK = Rect2(-130,181,260,56)
var ios := OS.has_feature("ios")
var about_open := false
var career_open := false
var career_view = preload("res://career_view.gd").new()
var book = preload("res://zombiepedia.gd").new()
var menu = preload("res://settings_menu.gd").new()
var link_error := false

func prepare_icons():
	if DisplayServer.get_name() == "headless" or not icons.is_empty():
		return
	var grip = game.hero.get_node("Body/Chest/Grip")
	for i in game.art.PROPS.size():
		var prop = grip.get_node(NodePath(game.art.PROPS[i]))
		var view := SubViewport.new()
		view.size = Vector2i(320,320)
		view.transparent_bg = true
		view.own_world_3d = true
		view.msaa_3d = Viewport.MSAA_4X
		add_child(view)
		var cam := Camera3D.new()
		view.add_child(cam)
		cam.projection = Camera3D.PROJECTION_ORTHOGONAL
		var melee = game.armory.GEAR[i+1].has("reach")
		cam.size = 1.85 if melee else 1.57
		cam.position = Vector3(3.2,0.98,1.44)
		cam.look_at(Vector3(0,0.038,0.57 if melee else 0.36))
		for side in [1,-1]:
			var sun := DirectionalLight3D.new()
			sun.rotation_degrees = Vector3(-38,55*side,0)
			sun.light_energy = 2.45 if side == 1 else 0.65
			view.add_child(sun)
		var model := MeshInstance3D.new()
		model.mesh = prop.mesh
		model.material_override = prop.material_override
		model.material_overlay = prop.material_overlay
		view.add_child(model)
		icon_models[i+1] = model
		view.render_target_update_mode = SubViewport.UPDATE_ONCE
		icons[i+1] = view.get_texture()

func refresh_finish(id, finish):
	if icon_models.has(id):
		var model = icon_models[id]
		model.material_overlay = finish
		model.get_viewport().render_target_update_mode = SubViewport.UPDATE_ONCE

func icon(id, at, width, angle := 0.24):
	if icons.has(id):
		draw_set_transform(at,angle)
		draw_texture_rect(icons[id],Rect2(-width/2,-width/2,width,width),false)
		draw_set_transform(Vector2.ZERO)

func _ready():
	font.font_names = PackedStringArray(["Noto Sans", "Arial Black", "DejaVu Sans"])
	font.font_weight = 1000
	heavy.base_font = font
	heavy.variation_embolden = 1.15
	var gradient := Gradient.new()
	gradient.colors = PackedColorArray([Color("00000000"),Color("06032409"),Color("07041d91")])
	gradient.offsets = PackedFloat32Array([0.0,0.49,1.0])
	shade.gradient = gradient
	shade.fill = GradientTexture2D.FILL_RADIAL
	shade.fill_from = Vector2(0.5,0.48)
	shade.fill_to = Vector2(1.14,0.48)
	shade.width = 512
	shade.height = 512
	# Stretch one soft highlight along the direction of fall for each drop.
	streak.gradient = Gradient.new()
	streak.gradient.colors = PackedColorArray([Color.WHITE,Color(1,1,1,0.69),Color(1,1,1,0)])
	streak.gradient.offsets = PackedFloat32Array([0.,0.46,1.])
	streak.fill = GradientTexture2D.FILL_RADIAL
	streak.fill_from = Vector2(0.5,0.5)
	streak.fill_to = Vector2(1.,0.5)
	streak.width = 16
	streak.height = 64
	var rng := RandomNumberGenerator.new()
	rng.seed = 983
	for i in HEAVY_RAIN:
		rain.append(Vector3(rng.randf(),rng.randf(),rng.randf()))
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _process(dt):
	time += dt
	if menu.data.confirming:
		menu.data.step(game,dt)
	if book.is_open:
		book.animate(self,dt)
	focus = move_toward(focus,1 if over_button() else 0,dt*7)
	queue_redraw()

func over_button():
	return button.has_point(get_local_mouse_position())

func pill(rect, color, radius):
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(radius)
	draw_style_box(style,rect)

func label(text, pos, px, tint := PAPER, border := 4, face = font):
	var measure = face.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,px)
	var base = (pos+Vector2(-measure.x/2, (face.get_ascent(px)-face.get_descent(px))/2)).round()
	if border:
		draw_string_outline(face,base+Vector2(0,2),text,HORIZONTAL_ALIGNMENT_LEFT,-1,px,border+2,INK)
		draw_string_outline(face,base,text,HORIZONTAL_ALIGNMENT_LEFT,-1,px,border,INK)
	draw_string(face,base,text,HORIZONTAL_ALIGNMENT_LEFT,-1,px,tint)

func star(at, radius, color, points := 4):
	var poly := PackedVector2Array()
	for i in points*2:
		poly.append(at+Vector2.UP.rotated(i*PI/points)*radius*(1.0 if i%2 == 0 else 0.39))
	draw_colored_polygon(poly,color)

func rain_count():
	return NORMAL_RAIN + roundi((HEAVY_RAIN-NORMAL_RAIN)*game.weather.intensity)

func weather():
	var intensity = game.weather.intensity
	var k = clampf(size.y/720.,0.75,2.0)
	var padding = Vector2(20,42)*k
	var span = size+2.*padding
	# Integrate the wind so each streak points along its own path.
	var angle = -atan(0.27+0.055*sin(time*1.35))
	var drift = 0.27*time-0.055/1.35*cos(time*1.35)
	var sheltered = game.mode in ["play","pause"] and game.district and (game.district.mall != null or game.district.interiors.indoor)
	for i in (0 if sheltered else rain_count()):
		var drop = rain[i]
		# Near drops fall faster and catch more light than the fine background rain.
		var depth = drop.z*drop.z
		var speed = (465.+depth*710.)*k
		var p = Vector2(fposmod(drop.x*span.x+drift*speed,span.x),
				fposmod(drop.y*span.y+time*speed,span.y))-padding
		var extent = Vector2(2.1+depth*2.15,(20.+depth*51.)*(1.0+0.32*intensity))*k
		draw_set_transform(p,angle)
		var opacity = (0.16+0.29*depth)*(1.0+0.18*intensity+0.5*game.weather.flash)
		draw_texture_rect(streak,Rect2(-extent*0.5,extent),false,Color(0.77,0.89,1.,opacity))
	draw_set_transform(Vector2.ZERO)
	draw_texture_rect(shade,Rect2(Vector2.ZERO,size),false)

func skull(at, tint):
	draw_circle(at,10.6,INK)
	draw_rect(Rect2(at+Vector2(-7,1),Vector2(14,12)),INK)
	draw_circle(at,9,tint)
	draw_rect(Rect2(at+Vector2(-5.5,2),Vector2(11,9)),tint)
	for s in [-1,1]:
		draw_circle(at+Vector2(s*3.67,1),2.85,INK)
		draw_line(at+Vector2(s*2,8),at+Vector2(s*2,12),INK,1.2)
	draw_circle(at+Vector2(0,5),1.22,INK)

func logo(center: Vector2, height: float):
	var extent := TITLE_LOGO.get_size() * (height / TITLE_LOGO.get_height())
	draw_texture_rect(TITLE_LOGO,Rect2((center-extent/2).round(),extent),false)

func action_rect():
	var at = play_center() if game.mode == "title" else size/2+Vector2(0,64)
	return Rect2(at-Vector2(149,36),Vector2(298,72))

func action(text, show_arrow := true):
	button = action_rect()
	var at = button.get_center()
	var rect = button.grow(3*focus)
	pill(rect.grow(5),INK,24)
	pill(Rect2(rect.position+Vector2(0,5),rect.size),Color("b45621"),19)
	pill(rect,GOLD.lerp(PAPER,focus*0.38),18)
	pill(Rect2(rect.position+Vector2(6,4),Vector2(rect.size.x-12,7)),Color("ffea89"),6)
	if show_arrow:
		var tri = PackedVector2Array([at+Vector2(106,-11),at+Vector2(106,12),at+Vector2(123,1)])
		draw_colored_polygon(tri,INK)
	label(text,at-Vector2(10,0) if show_arrow else at,30,INK,0,heavy)

func play_center():
	if size.y > 982:
		return Vector2(size.x/2,size.y*0.758)
	return size/2 + Vector2(-314,124)

func endless_button():
	return Rect2(play_center()+Vector2(-149,54),Vector2(142,56))

func survival_button():
	return Rect2(play_center()+Vector2(7,54),Vector2(142,56))

func back_to_title_button():
	return Rect2(size/2+Vector2(-149,118),Vector2(298,56))

func controls():
	if game.touch:
		return
	var binds = game.settings.bindings
	var movement = []
	for id in ["forward","left","back","right"]:
		movement.append(binds.label(id))
	var items = [[" / ".join(movement),"Move"],[binds.label("attack"),"Attack"],
		[binds.label("auto"),"Auto-attack"],[binds.label("interact"),"Interact / burst"],
		["Wheel","Zoom"],["Esc","Pause"],[binds.label("mute"),"Sound"]]
	var width = 32.0
	for item in items:
		width += font.get_string_size(item[0],HORIZONTAL_ALIGNMENT_LEFT,-1,16).x+44
		width += font.get_string_size(item[1],HORIZONTAL_ALIGNMENT_LEFT,-1,18).x
	var k = minf(1.0,(size.x-52)/width)
	draw_set_transform(Vector2((size.x-width*k)/2,size.y-47),0,Vector2.ONE*k)
	pill(Rect2(0,-26,width,52),Color("120e24dc"),21)
	var x = 24
	for item in items:
		var w = font.get_string_size(item[0],HORIZONTAL_ALIGNMENT_LEFT,-1,16).x+18
		pill(Rect2(x,-15,w,30),PAPER,7)
		label(item[0],Vector2(x+w/2,0),16,INK,0)
		x += w+9
		w = font.get_string_size(item[1],HORIZONTAL_ALIGNMENT_LEFT,-1,18).x
		label(item[1],Vector2(x+w/2,0),18,PAPER,0)
		x += w+17
	draw_set_transform(Vector2.ZERO)

func boss_bar(boss):
	var joe = boss.kind == game.BIG_JOE
	var ringmaster = boss.kind == game.RINGMASTER
	var conductor = boss.kind == game.CONDUCTOR
	var undertaker = boss.kind == game.UNDERTAKER
	var foreman = boss.kind == game.FOREMAN
	var title = "BIG JOE" if joe else "THE GARDENER"
	var warning = "SIDESTEP!" if joe else "ROOTS RISING!"
	if undertaker:
		title = "THE UNDERTAKER"
		warning = "LEAVE THE CIRCLES!"
	elif foreman:
		title = "THE FOREMAN"
		warning = "DODGE THE CRACKS!"
	elif ringmaster:
		title = "THE RINGMASTER"
		warning = "SIDESTEP!" if boss.dash > 0 else "SEND IN THE CLOWNS!"
	elif boss.kind == game.MASCOT:
		title = "MASCOT"
		warning = "DODGE THE STOMP!"
	elif boss.kind == game.CAPTAIN:
		title = "THE CAPTAIN"
		warning = "LEAVE THE RING!"
	elif conductor:
		title = "THE CONDUCTOR"
		warning = "SIDESTEP!" if boss.dash > 0 else "ALL ABOARD!"
	var scale_factor = minf(1.0,size.x/1060.0)
	var top = 29 if size.x >= 970 else 103
	draw_set_transform(Vector2(size.x/2,top),0,Vector2.ONE*scale_factor)
	pill(Rect2(-185,-17,370,74),Color("1b112bee"),23)
	label(title,Vector2(12,5),25,GOLD,3,heavy)
	var ratio = float(boss.hp)/game.LIFE[boss.kind]
	pill(Rect2(-146,24,315,20),INK,10)
	pill(Rect2(-143,27,309*ratio,14),LIME if ratio>0.5 else RED,7)
	var center = Vector2(-165,17)
	if not joe:
		draw_line(Vector2(11,25),Vector2(11,43),INK,4)
	if boss.kind == game.MASCOT:
		for side in [-1,1]:
			var ear = center+Vector2(7*side,-12)
			draw_line(ear,ear+Vector2(6*side,-15),GOLD,10,true)
		draw_circle(center,22,Color("ff7c54"))
	elif boss.kind == game.CAPTAIN:
		for i in 8:
			draw_arc(center,20,i*PI/4,(i+1)*PI/4,8,PAPER if i%2 else RED,8,true)
	elif conductor:
		draw_circle(center,23,MINT)
		for i in 12:
			var radial = Vector2.RIGHT.rotated(i*TAU/12)
			draw_line(center+radial*17,center+radial*22,INK,2)
	elif ringmaster:
		for i in 12:
			var radial = Vector2.RIGHT.rotated(i*TAU/12)
			draw_circle(center+radial*19,5,GOLD if i%2 else Color("ff3979"))
	elif foreman:
		draw_circle(center,23,Color("ff661e"))
		for i in 8:
			var radial = Vector2.RIGHT.rotated(i*TAU/8)
			draw_line(center+radial*16,center+radial.rotated(0.17)*23,GOLD,6)
	elif undertaker:
		draw_circle(center,23,Color("be59f2"))
		draw_arc(center,20,0,TAU,32,Color("7dffec"),3,true)
	elif not joe:
		for i in 10:
			draw_circle(center+Vector2.RIGHT.rotated(i*TAU/10)*18,8,GOLD)
	else:
		draw_circle(center,23,RED)
		for i in 16:
			var radial = Vector2.RIGHT.rotated(i*TAU/16)
			draw_line(center+radial*18,center+radial*23,PAPER if i%2 else INK,6)
	draw_circle(center,16,INK)
	skull(center,PAPER)
	if boss.windup > 0:
		label(warning,Vector2(0,78),22,GOLD,5,heavy)
	elif boss.kind in game.CHARGERS and boss.recovery > 0:
		label("STUNNED!",Vector2(0,78),22,LIME,5,heavy)
	draw_set_transform(Vector2.ZERO)

# Leave the status transform active for Play's score directly below the heart.
func health_bar(current, maximum, origin, zoom := 1.0):
	draw_set_transform(origin+Vector2(5,2)*zoom,0,Vector2.ONE*0.79*zoom)
	var left = Vector2(54,48)
	pill(Rect2(41,30,277,37),INK,4)
	pill(Rect2(68,35,241,26),Color("62221e"),3)
	if current > 0:
		var w = 241.0*current/maximum
		pill(Rect2(68,35,w,26),Color("6ab534") if current>30 else RED,3)
		if w > 1:
			pill(Rect2(69,36,w-1,8),Color("75ffffa5"),2)
	for i in range(1,5):
		draw_line(Vector2(68+48*i,35),Vector2(68+48*i,61),Color("751f1c32"),2)
	var heart := PackedVector2Array()
	for i in 64:
		var a = TAU*i/64
		heart.append(left+Vector2(pow(sin(a),3)*26,-(13*cos(a)-5*cos(2*a)-2*cos(3*a)-cos(4*a))*1.74))
	draw_colored_polygon(heart,RED)
	heart.append(heart[0])
	draw_polyline(heart,INK,5,true)
	draw_circle(left+Vector2(-12,-9),4,Color("ffbbaf"))

func status():
	health_bar(game.health,game.max_health,safe.position)
	star(Vector2(54,100),17,INK,5)
	star(Vector2(54,100),13,GOLD,5)
	label("%06d" % game.score,Vector2(137,99),29,GOLD)
	draw_set_transform(Vector2.ZERO)
	var right = Vector2(safe.end.x,safe.position.y)
	if game.touch and game.mode == "play":
		right.x = game.touch.rects.pause.position.x
	if game.endless.active:
		var at = right+Vector2(-119,51)
		pill(Rect2(at-Vector2(102,36),Vector2(204,72)),Color("19142add"),18)
		var interval = game.endless.BOSS_INTERVAL
		var next = game.wave + posmod(-game.wave,interval)
		label("ENDLESS   •   %d" % game.wave,at-Vector2(0,14),21,BLUE,0,heavy)
		var boss_now = game.wave == next
		label("BOSS WAVE" if boss_now else "Boss on wave %d" % next,at+Vector2(0,14),17,GOLD if boss_now else PAPER,0)
	else:
		var total = game.WAVES.size()
		var half_width = (total-1)*12.5
		var at = right+Vector2(-34-half_width,33)
		for i in total:
			skull(at+Vector2(half_width-i*25,0),PAPER if i<game.wave else Color("837a88"))
		label("WAVE  %d / %d" % [game.wave,total],at+Vector2(0,30),18,PAPER,3)
	if not game.touch:
		draw_map()
	if game.mode == "play":
		draw_set_transform(safe.position)
		draw_mission()
		draw_set_transform(Vector2.ZERO)
	for enemy in game.enemies:
		if enemy.kind in game.BOSSES:
			boss_bar(enemy)
			break
	var nearby = game.loot.nearby_crate(game.hero.position,true)
	var target = game.district.interiors.nearby(game.hero.position) if not nearby else {}
	if game.touch:
		label("$%d" % game.armory.cash,safe.position+Vector2(100,109),21,LIME)
		if game.mode == "play":
			game.touch.draw_play(self,game.touch.can_use(game,nearby,target))
	else:
		desktop_controls(nearby,target)
	status_feedback(nearby,target)

# The Survival HUD draws in a scaled safe area. icon() uses viewport coordinates
# and resets the canvas transform, so restore it before drawing the ammo labels.
func _slot_icon(id,at,width,angle,origin,zoom):
	# Keep native widths integral: icon() halves them for the texture origin.
	if zoom!=1.0:
		width *= zoom
	icon(id,origin+at*zoom,width,angle)
	draw_set_transform(origin,0,Vector2.ONE*zoom)

func touch_slot(box,id,count,selected,origin:=Vector2.ZERO,zoom:=1.0):
	pill(box,GOLD if selected else Color("615974"),18)
	pill(box.grow(-5),INK,15)
	_slot_icon(id,box.get_center()-Vector2(0,12),box.size.x*.83,.24,origin,zoom)
	label(str(count),box.get_center()+Vector2(0,26),21,PAPER if count else RED,2,heavy)

func desktop_loadout(active,slots,selected,ammo,capacity,origin:=Vector2.ZERO,zoom:=1.0,hits=null):
	var shop = game.armory
	var id = slots[selected]
	var count = ammo[selected]
	var color = RED if count == 0 else (GOLD if count <= shop.PACK[id]/2 else BLUE)
	draw_circle(active,50,Color("cd13101f"))
	draw_arc(active,47,0,TAU,64,Color("535268"),4,true)
	if count > 0:
		draw_arc(active,47,-PI/2,-PI/2+TAU*count/capacity,64,color,4,true)
	_slot_icon(id,active-Vector2(0,9),115,.38,origin,zoom)
	var unit = "FUEL" if shop.GEAR[id].has("reach") else "AMMO"
	pill(Rect2(active+Vector2(-55,18),Vector2(110,31)),INK,10)
	label("%d %s" % [count,unit] if count else "EMPTY",active+Vector2(0,33),17,color,0,heavy)
	var binds = game.settings.bindings
	var key = "slot%d" % (selected+1)
	label("%s   %s" % [binds.label(key),shop.GEAR[id].title],active+Vector2(0,62),16)
	if hits!=null:
		hits[key] = Rect2(origin+(active-Vector2(60,64))*zoom,Vector2(120,139)*zoom)
	var side_slot = 0
	for i in slots.size():
		if i == selected:
			continue
		key = "slot%d" % (i+1)
		var point = active - Vector2(104+76*side_slot,0)
		side_slot += 1
		draw_circle(point,29,Color("cd13101f"))
		_slot_icon(slots[i],point,70,.24,origin,zoom)
		label(binds.label(key),point+Vector2(-23,-21),15)
		label(str(ammo[i]),point+Vector2(0,25),16,BLUE if ammo[i] else RED)
		if hits!=null:
			hits[key] = Rect2(origin+(point-Vector2(36,36))*zoom,Vector2(72,72)*zoom)

func desktop_controls(nearby,target):
	var shop = game.armory
	var binds = game.settings.bindings
	desktop_loadout(size-Vector2(144,83),shop.slots,shop.active,shop.slots.map(shop.ammo_left),shop.capacity(shop.current()))
	label("$%d" % shop.cash,Vector2(100,109),21,LIME)
	var pos = size-Vector2(59,139)
	draw_set_transform(pos,0,Vector2.ONE*0.78)
	pos = Vector2.ZERO
	draw_circle(pos,49,Color("cd13101f"))
	draw_arc(pos,42,-PI/2,-PI/2+TAU*(1-game.jam/game.jam_delay),58,GOLD,4,true)
	star(pos,32,Color("cb3548"),9)
	pill(Rect2(pos-Vector2(14,15),Vector2(28,33)),PAPER,6)
	pill(Rect2(pos-Vector2(16,21),Vector2(32,9)),GOLD,3)
	pill(Rect2(pos-Vector2(12,6),Vector2(24,18)),RED,5)
	star(pos+Vector2(0,3),7,PAPER)
	if game.jam>0:
		draw_circle(pos,36,Color("ba161125"))
		label(str(ceili(game.jam)),pos,30)
	label(binds.label("burst" if nearby or target else "interact"),pos+Vector2(0,48),21)
	draw_set_transform(Vector2.ZERO)

func status_feedback(nearby,target):
	if game.mode == "play":
		crate_feedback(nearby)
		if target and not target.title.is_empty() and game.health>0:
			var anchor = game.camera.unproject_position(game.hero.position+Vector3.UP*2.85)
			interact_prompt(anchor-Vector2(0,18),target.title,MINT)
	if game.remaining == game.wave_size() and game.delay > 0:
		var boss_wave = game.endless.active and game.endless.boss_wave(game.wave)
		label(("BOSS WAVE  %d" if boss_wave else "WAVE  %d") % game.wave,Vector2(size.x/2,122),41,GOLD,7,heavy)
		var theme = game.theme()
		if theme:
			label(theme.title,Vector2(size.x/2,162),28,PAPER,6,heavy)
	if game.shield>0.72:
		draw_rect(Rect2(Vector2.ZERO,size),Color(1,0.1,0.12,(game.shield-0.72)*0.65))
	if game.muted:
		label("MUTED",safe.position+Vector2(226,100) if game.touch else Vector2(103,size.y-206),17)
	if game.mode == "play" and not game.touch:
		var pointer = get_local_mouse_position()
		if game.settings.values.reticle:
			draw_arc(pointer,20,0,TAU,48,INK,8,true)
			draw_arc(pointer,20,0,TAU,48,LIME,4,true)
			draw_circle(pointer,6,INK)
		draw_circle(pointer,3,PAPER)
		for i in 4:
			var d = Vector2.RIGHT.rotated(i*PI/2)
			draw_line(pointer+d*6,pointer+d*13,INK,5,true)
			draw_line(pointer+d*6,pointer+d*13,PAPER,2.4,true)

func crate_feedback(nearby):
	for crate in game.loot.crates:
		if crate.opened and crate.age > 0.5:
			continue
		var anchor = crate.node.position+Vector3.UP*1.35
		if game.camera.is_position_behind(anchor):
			continue
		var at = game.camera.unproject_position(anchor)
		# Near the camera plane, even a tiny off-screen star can lose precision.
		if not Rect2(Vector2.ZERO,size).grow(128).has_point(at):
			continue
		if crate.opened:
			var t = crate.age*2
			for i in 9:
				var ray = Vector2.RIGHT.rotated(i*TAU/9)
				star(at+ray*(17+58*t)-Vector2(0,t*44),maxf(0.5,8*(1-t)),GOLD)
		elif crate == nearby:
			var center = at-Vector2(0,45+sin(crate.age*4)*3)
			var above = game.camera.unproject_position(game.hero.position+Vector3.UP*2.9)
			center.y = minf(center.y,above.y-18)
			interact_prompt(center,"OPEN CRATE",GOLD)
		else:
			star(at+Vector2(0,4*sin(crate.age*4)),8+2*sin(crate.age*6),GOLD)
			star(at+Vector2(10,-6),3,PAPER)

func interact_prompt(center,title,tint):
	var key = "" if game.touch or title=="EMPTY" else game.settings.bindings.label("interact")
	var w = heavy.get_string_size(key,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x+20 if key else 0
	var width = heavy.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x+44+w
	center.x = clampf(center.x,width/2+6,size.x-width/2-6)
	center.y = maxf(center.y,32)
	var panel = Rect2(center-Vector2(width/2,25),Vector2(width,50))
	pill(panel,tint,14)
	pill(panel.grow(-3),INK,12)
	if key:
		var chip = Rect2(panel.position+Vector2(12,10),Vector2(w,30))
		pill(chip,tint,7)
		label(key,chip.get_center(),19,INK,0,heavy)
	label(title,center+Vector2(w/2,0),17,PAPER,0,heavy)
	draw_colored_polygon(PackedVector2Array([center+Vector2(-9,24),center+Vector2(9,24),center+Vector2(0,34)]),tint)

func finish_rect():
	return Rect2(Vector2(size.x/2-232,36),Vector2(464,64))

func pickup_feedback():
	var caption = game.mix.station_caption() if game.district.railway else ""
	if caption.is_empty():
		caption = game.mix.caption
	if game.settings.values.captions and not caption.is_empty():
		var at = Vector2(size.x/2,size.y-54)
		if game.touch:
			at.y = game.touch.rects.slot1.position.y-35
		var width = font.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,22).x+52
		pill(Rect2(at-Vector2(width/2,23),Vector2(width,46)),Color("19142ae6"),20)
		label(caption,at,22,PAPER,0)
	var notes = game.loot.receipts
	var above = game.camera.unproject_position(game.hero.position+Vector3.UP*2.9)
	for i in mini(3,notes.size()):
		var note = notes[notes.size()-1-i]
		var at = above - Vector2(0, i*27 + note.age*45)
		var fade = 1.0-smoothstep(0.55,0.85,note.age)
		label(note.text,at,23,Color(note.color,fade),3,heavy)
	if game.collection_time > 0:
		var at = finish_rect().get_center()
		pill(finish_rect(),Color("19142add"),19)
		var prompt = "Finish objectives" if game.mission.ongoing() else "Collect cash"
		label("%s   •   %ds" % [prompt,ceili(game.collection_time)],at-Vector2(0,11),22,LIME,0,heavy)
		label("Tap to finish" if game.touch else "Enter to finish",at+Vector2(0,14),16,PAPER,0)

func knockout():
	var elapsed = game.down_time - game.art.LAND_TIME
	if elapsed < 0:
		return
	var head = game.hero.get_node("Body/Chest/Head")
	var center = game.camera.unproject_position(head.global_position+Vector3.UP*1.17)
	var fade = smoothstep(0,0.12,elapsed) * (1-smoothstep(0.61,0.88,elapsed))
	if fade < 0.1:
		return
	for i in 3:
		var angle = elapsed*6 + TAU*i/3
		var point = center + Vector2(cos(angle)*52,sin(angle)*14)
		var radius = (13+3*sin(angle))*fade
		star(point,radius*1.35,INK,5)
		star(point,radius,GOLD,5)

func book_button():
	return Rect2(Vector2(safe.end.x-416,safe.position.y+26),Vector2(226,48))

func career_button():
	return Rect2(safe.position+Vector2(30,26),Vector2(242,48))

func settings_button():
	var at = size/2+Vector2(-107,192) if game.mode == "pause" else safe.position+Vector2(286,26)
	return Rect2(at,Vector2(214,48))

func draw_settings_button():
	var rect = settings_button()
	var at = rect.get_center()
	var tint = PAPER if rect.has_point(get_local_mouse_position()) else GOLD
	pill(rect.grow(3),INK,20)
	pill(rect,Color("282038"),17)
	menu.gear(self,at-Vector2(80,0),15,tint)
	label("SETTINGS",at-Vector2(9,0),20,tint,0)
	if game.touch:
		return
	pill(Rect2(at+Vector2(58,-14),Vector2(36,28)),tint,8)
	label("F1",at+Vector2(76,0),16,INK,0)

func career_back():
	return career_view.back(self)

func draw_book_button():
	var rect = book_button()
	var at = rect.get_center()
	var tint = GOLD if rect.has_point(get_local_mouse_position()) else LIME
	pill(rect.grow(3),INK,20)
	pill(rect,Color("282038"),17)
	skull(at+Vector2(-87,0),tint)
	label("ZOMBIEPEDIA",at+Vector2(14,0),20,tint,0)

func about_button():
	return Rect2(Vector2(safe.end.x-176,safe.position.y+26),Vector2(146,48))

func license_rect():
	var rect = centered(MIT_LINK)
	return rect.grow_individual(0,6,0,6) if game.touch else rect

func about_link(point):
	if ios:
		return APP_STORE_URL if centered(MORE_GAMES_LINK).has_point(point) else ""
	if centered(REPO_LINK).has_point(point):
		return "https://"+REPO
	if license_rect().has_point(point):
		return "https://opensource.org/license/mit"
	return ""

func about_input(code, click, point):
	if not about_open:
		about_open = code == KEY_I or (click and about_button().has_point(point))
		link_error = false
		return about_open
	# Consume title input while the panel covers Play.
	if code in [KEY_ESCAPE,KEY_I,KEY_ENTER,KEY_KP_ENTER] or (click and centered(ABOUT_BACK).has_point(point)):
		about_open = false
	elif click:
		var url = about_link(point)
		if not url.is_empty():
			link_error = OS.shell_open(url) != OK
	return true

func draw_about_button():
	var rect = about_button()
	var at = rect.get_center()
	var tint = GOLD if rect.has_point(get_local_mouse_position()) else PAPER
	pill(rect.grow(3),INK,20)
	pill(rect,Color("282038"),17)
	draw_circle(at+Vector2(-45,0),14,tint)
	label("i",at+Vector2(-45,-1),21,INK,0,heavy)
	label("ABOUT",at+Vector2(15,0),20,tint,0)

func link_arrow(at, tint):
	draw_line(at+Vector2(-6,6),at+Vector2(6,-6),tint,3,true)
	draw_polyline(PackedVector2Array([at+Vector2(-5,-6),at+Vector2(6,-6),at+Vector2(6,5)]),tint,3,true)

func draw_about():
	var c = size/2
	var mouse = get_local_mouse_position()
	draw_rect(Rect2(Vector2.ZERO,size),Color("ad100b21"))
	var panel = centered(Rect2(-305,-273,610,546))
	pill(panel.grow(8),INK,37)
	pill(panel.grow(3),Color("795475"),32)
	pill(panel,Color("241d34"),29)
	logo(c+Vector2(0,-184),148)
	pill(centered(Rect2(-54,-101,108,32)),INK,15)
	label("v"+ProjectSettings.get_setting("application/config/version"),c+Vector2(0,-85),18,LIME,0)
	label("CREATED BY",c+Vector2(0,-35),15,GOLD,0)
	label("Juan Casanueva",c,32,PAPER,2,heavy)
	if ios:
		label("Made with Godot Engine",c+Vector2(0,51),17,PAPER,0)
		var more = centered(MORE_GAMES_LINK)
		var tint = GOLD if more.has_point(mouse) else BLUE
		pill(more,INK,16)
		label("More Games",more.get_center()-Vector2(13,0),22,tint,0,heavy)
		link_arrow(more.get_center()+Vector2(87,0),tint)
	else:
		label("Made with Godot Engine",c+Vector2(-96 if game.touch else -84,51),17,PAPER,0)
		if game.touch:
			pill(license_rect(),INK,16)
		else:
			label("•",c+Vector2(38,51),17,GOLD,0)
		var license_tint = GOLD if license_rect().has_point(mouse) else BLUE
		label("MIT License",c+Vector2(114,51),17,license_tint,0)
		link_arrow(c+Vector2(184,51),license_tint)
		var repo = centered(REPO_LINK)
		var tint = GOLD if repo.has_point(mouse) else BLUE
		pill(repo,INK,16)
		label(REPO,repo.get_center()-Vector2(12,0),16,tint,0)
		link_arrow(repo.get_center()+Vector2(245,0),tint)
	if link_error:
		label("Could not open the browser.",c+Vector2(0,163),15,RED,0)
	var back = centered(ABOUT_BACK)
	pill(back.grow(4),INK,19)
	pill(Rect2(back.position+Vector2(0,4),back.size),Color("b45621"),16)
	pill(back,PAPER if back.has_point(mouse) else GOLD,16)
	label("BACK",back.get_center()-Vector2(0 if game.touch else 15,0),23,INK,0,heavy)
	if not game.touch:
		label("ESC",back.get_center()+Vector2(89,0),14,INK,0)

func _draw():
	if not game:
		return
	if game.mode != last_mode:
		last_mode = game.mode
		mode_started = time
	if game.touch:
		game.touch.sync(game)
	if game.survival:
		var journey = game.survival
		if journey.town and not journey.town.inside(journey.s.pos):
			weather()
		journey.ui.draw(self,journey)
		return
	weather()
	if menu.is_open:
		menu.draw(self)
		return
	var center = size/2
	if game.mode == "title":
		if career_open:
			career_view.draw(self)
			return
		if book.is_open:
			book.draw(self)
			return
		if about_open:
			draw_about()
			return
		draw_book_button()
		draw_about_button()
		draw_settings_button()
		if game.touch:
			chip(career_button(),"CAREER   •   LV %d" % game.career.level(),BLUE)
		else:
			career_view.button(self)
		var play = play_center()
		if size.y > 982:
			# Keep the centered logo below the menu row and above the characters.
			var top = settings_button().end.y + 20
			var height := minf(320,roundf(size.y*0.21))
			logo(Vector2(play.x,top+height/2),height)
		else:
			logo(Vector2(play.x,center.y-89),300)
		action("PLAY",false)
		chip(endless_button(),"ENDLESS",BLUE)
		chip(survival_button(),"SURVIVAL",MINT)
		controls()
		return
	if game.mode in ["depot","shop","perks"]:
		if game.companions.is_open:
			game.companions.draw(self)
		elif game.stations.current >= 0:
			game.stations.draw_menu(self)
		elif game.mode == "perks":
			draw_perks()
		elif game.mode == "shop":
			draw_shop()
		else:
			draw_depot()
			if game.touch:
				game.touch.draw_depot(self)
		if game.armory.save_error or game.stations.wardrobe.save_error:
			label("Could not save • progress is temporary",Vector2(center.x,24),17,RED)
		return
	if game.mode == "play" and game.health <= 0:
		knockout()
		return
	if game.mode in ["pause","won","lost"]:
		# The HUD clock keeps running while gameplay is paused.
		var fade = minf((time-mode_started)/BACKDROP_FADE,1.0)
		draw_rect(Rect2(Vector2.ZERO,size),Color(0,0,0,0.6*fade))
	status()
	if game.mode == "play":
		draw_set_transform(safe.position)
		game.stations.draw_timer(self)
		draw_set_transform(Vector2.ZERO)
		pickup_feedback()
		if game.touch:
			draw_set_transform(Vector2(game.touch.rects.pause.position.x-size.x,safe.position.y))
		career_view.toast(self)
		draw_set_transform(Vector2.ZERO)
		return
	var final = game.level == game.District.LEVELS.size()-1
	var text = {"pause":"PAUSED","lost":"GAME OVER","won":"TOWN SAVED!" if final else "DISTRICT SAVED!"}[game.mode]
	label(text,center-Vector2(0,118),74,RED if game.mode == "lost" else LIME,9,heavy)
	career_view.summary(self)
	var district = game.District.LEVELS[game.level].title
	if game.endless.active:
		label("%s    •    Endless wave %d    •    %d points" % [district,game.wave,game.score],center-Vector2(0,40),25)
		var record = "Best: %d points" % game.endless.previous_score
		if game.score > game.endless.previous_score:
			record = "NEW HIGH SCORE!"
		if game.endless.save_error:
			record = "Could not save your record"
		label(record,center,20,GOLD,4,heavy)
	else:
		label("%s      •      Wave %d   /   %d      •      %d points" % [district,game.wave,game.WAVES.size(),game.score],center-Vector2(0,36),27)
		var summaries = []
		for m in game.mission.contracts():
			if m.points.is_empty():
				continue
			var result = "Incomplete" if game.mode != "pause" else "In progress"
			if m.completed:
				result = "+$%d" % (m.reward() + (m.daily.BONUS if m.daily_paid else 0))
			elif not m.active:
				result = "Time up"
			summaries.append("%s: %s" % [m.TITLES[m.choice],result])
		label("     •     ".join(summaries),center,18,MINT)
	action("RESUME" if game.mode == "pause" else "TO DEPOT")
	chip(back_to_title_button(),"BACK TO TITLE",BLUE)
	if game.mode == "pause":
		draw_settings_button()
	if not game.endless.active:
		controls()

func station_tag_rect(top):
	var center = game.camera.unproject_position(top)-Vector2(0,19)
	if game.touch:
		var floor_y = safe.end.y-26
		if game.touch.rects.has("stick"):
			floor_y = game.touch.rects.stick.position.y-30
		center = center.clamp(safe.position+Vector2(78,100),Vector2(safe.end.x-78,floor_y))
		return Rect2(center-Vector2(78,24),Vector2(156,48))
	return Rect2(center-Vector2(78,17),Vector2(156,34))

func station_tag(rect, shortcut, title, tint, highlighted):
	var wide = shortcut.length() > 1
	var key_width = 62 if wide else 28
	var key = Rect2(rect.position+Vector2(5,4),Vector2(key_width,26))
	pill(rect.grow(2),INK,12)
	pill(rect,tint if highlighted else Color("211931ed"),11)
	pill(key,tint,8)
	label(shortcut,key.get_center(),13 if wide else 16,INK,0,heavy)
	label(title.to_upper(),rect.get_center()+Vector2(key_width/2,0),15,INK if highlighted else tint,0,heavy)

func shop_button():
	return station_tag_rect(game.depot.position+game.depot.WEAPONS+Vector3.UP*3.72)

func perks_button():
	return station_tag_rect(game.depot.position+game.depot.PERKS+Vector3.UP*3.72)

func board_button():
	return station_tag_rect(game.depot.position+game.depot.HELIPAD+Vector3.UP*2.9)

func booth_hit(point, at):
	var front = game.depot.position + at + Vector3.BACK*0.28
	var hit = Plane(Vector3.BACK,front.z).intersects_ray(
		game.camera.project_ray_origin(point),game.camera.project_ray_normal(point))
	return hit != null and absf(hit.x-front.x) <= 2.24 and hit.y >= 0 and hit.y <= 3.9

func shop_hit(point):
	return shop_button().has_point(point) or booth_hit(point,game.depot.WEAPONS)

func perks_hit(point):
	return perks_button().has_point(point) or booth_hit(point,game.depot.PERKS)

func board_hit(point):
	if board_button().has_point(point):
		return true
	var pad = game.depot.position + game.depot.BOARDING
	var hit = Plane(Vector3.UP,pad.y).intersects_ray(
		game.camera.project_ray_origin(point),game.camera.project_ray_normal(point))
	return hit != null and pad.distance_to(hit) <= 1.55

func chip(rect, text, tint, enabled := true):
	var hover = rect.has_point(get_local_mouse_position()) and enabled
	var area = rect.grow(2 if hover else 0)
	pill(area.grow(4),INK,18)
	pill(Rect2(area.position+Vector2(0,4),area.size),tint.darkened(0.52),15)
	pill(area,tint.lerp(PAPER,0.22 if hover else 0.0),14)
	pill(Rect2(area.position+Vector2(7,4),Vector2(area.size.x-14,4)),Color(1,1,1,0.38),3)
	label(text,area.get_center(),22,INK,0,heavy)

func depot_back():
	return Rect2(Vector2(safe.end.x-169,safe.position.y+27),Vector2(145,44))

func depot_panel(side):
	if game.touch:
		var width = minf(372,safe.size.x*0.26)
		var at = safe.get_center().x+side*(width/2+8)
		return Rect2(at-width/2,safe.end.y-94,width,68)
	var center = Vector2(size.x/2+side*196,size.y-60)
	return Rect2(center-Vector2(186,34),Vector2(372,68))

func level_arrow(side):
	var panel = depot_panel(-1)
	var center = panel.get_center()+Vector2(side*(panel.size.x/2-31),0)
	return Rect2(center-Vector2(23,21),Vector2(46,42))

func mission_button():
	return depot_panel(1)

func draw_mission():
	var y = 132
	for m in game.mission.contracts():
		if m.active or m.notice > 0:
			_mission_card(m,y,MINT if m == game.mission else GOLD)
			y += 84

func _mission_card(m,y,tint):
	var center = Vector2(151,y+37)
	pill(Rect2(18,y,266,74),Color("19142aea"),15)
	if not m.active:
		label(m.TITLES[m.choice].to_upper(),center-Vector2(0,14),18,LIME if m.completed else RED,0,heavy)
		var total = m.reward() + (m.daily.BONUS if m.daily_paid else 0)
		label("+$%d   •   %s" % [total,m.BONUSES[m.choice]] if m.completed else "Time up",center+Vector2(0,13),16,PAPER,0)
		return
	var delta = m.points[m.index] - game.hero.position
	var bearing = Vector2(delta.x,delta.z).rotated(game.STREET_YAW)
	var compass = center-Vector2(103,9)
	draw_circle(compass,18,INK)
	if bearing.length() <= m.RADII[m.choice]:
		star(compass,11,tint,4)
	else:
		var d = bearing.normalized()
		var wing = d.orthogonal()*8
		draw_colored_polygon(PackedVector2Array([compass+d*13,compass-d*8+wing,compass-d*8-wing]),tint)
	label("%dm" % ceili(bearing.length()),compass+Vector2(0,25),13,PAPER,0)
	label(m.TITLES[m.choice].to_upper(),center+Vector2(20,-15),18,tint,0,heavy)
	label(m.detail(game),center+Vector2(20,9),15,PAPER,0)
	if m.progress > 0:
		pill(Rect2(73,y+62,192,5),INK,2)
		pill(Rect2(73,y+62,192*m.progress/m.HOLD[m.choice],5),tint,2)

func draw_map():
	var map = game.district
	var origin = Vector2(102,size.y-112)
	var scale_factor = 77.0/(map.extent.length()+5)
	pill(Rect2(origin-Vector2(89,80),Vector2(178,171)),Color("19142ac9"),22)
	draw_set_transform(origin,game.STREET_YAW,Vector2.ONE*scale_factor)
	const COLORS = {"park":"496c45","grave":"644c76","lot":"495c73","market":"297976","shops":"924572",
		"site":"926639","fuel":"435788","midway":"a1634a","haunted":"5b417e","sideshow":"257570",
		"circus":"ac4163","wheel":"a47b3c","dodgems":"434f8a","platform":"356776",
		"hotel":"bd7862","restaurant":"a85461","beach":"c99d5f",
		"parking":"444771","storefront":"8b447f","food":"c16a59","arcade":"3d8ba6"}
	for block in map.blocks:
		draw_rect(Rect2(block.rect.position-map.center,block.rect.size),Color(COLORS[block.kind]))
	var loop = PackedVector2Array()
	for p in map.outline():
		loop.append(p-map.center)
	for pass_index in 2:
		var width = [9.6,5.6][pass_index]
		var tint = [Color("787689"),Color("393547")][pass_index]
		draw_polyline(loop,tint,width,true)
		for x in map.avenues:
			draw_line(Vector2(x,-map.extent.y),Vector2(x,map.extent.y),tint,width,true)
		if map.index:
			draw_line(Vector2(-map.extent.x,0),Vector2(map.extent.x,0),tint,width,true)
	for room in map.interiors.rooms:
		var footprint = Rect2(room.floor_area.position-map.center,room.floor_area.size)
		draw_rect(footprint,INK)
		draw_rect(footprint.grow(-0.65),Color("477e81"))
		draw_line(room.at-map.center-Vector2(1.5,0),room.at-map.center+Vector2(1.5,0),MINT,1.9)
	if map.beach:
		var shore = map.beach
		for channel in shore.channels:
			var area = Rect2(channel.position-map.center,channel.size)
			draw_rect(area,BLUE if shore.high else GOLD if shore.warning else Color("e4c384"))
	if map.railway:
		var rail = map.railway
		for i in rail.LINES.size():
			var point = rail.LINES[i]-map.center
			var color = GOLD if rail.line == i and rail.warning > 0 else PAPER
			draw_line(Vector2(-map.extent.x,point.y),Vector2(map.extent.x,point.y),color,1.4,true)
			draw_line(point-Vector2(0,5),point+Vector2(0,5),MINT,3,true)
		if rail.train.visible:
			var p = rail.train.position
			if absf(p.x) < map.extent.x:
				draw_circle(Vector2(p.x,p.z)-map.center,4,GOLD)
	for crate in game.loot.crates:
		if not crate.opened:
			var at = crate.node.position
			star(Vector2(at.x,at.z)-map.center,4.0/scale_factor,GOLD,5)
	for enemy in game.enemies:
		var pos = enemy.node.position
		if enemy.kind in game.BOSSES:
			star(Vector2(pos.x,pos.z)-map.center,7/scale_factor,GOLD,6)
			continue
		if enemy.kind == game.GOLDEN:
			star(Vector2(pos.x,pos.z)-map.center,5.5/scale_factor,GOLD,5)
			continue
		draw_circle(Vector2(pos.x,pos.z)-map.center,2.1/scale_factor,RED)
	for m in game.mission.contracts():
		if not m.active:
			continue
		var target = m.marker.position
		var point = Vector2(target.x,target.z)-map.center
		draw_circle(point,8/scale_factor,INK)
		draw_arc(point,6/scale_factor,0,TAU,24,MINT if m == game.mission else GOLD,3/scale_factor,true)
	var player = Vector2(game.hero.position.x,game.hero.position.z)-map.center
	draw_circle(player,5.6/scale_factor,INK)
	draw_circle(player,4.4/scale_factor,BLUE)
	draw_line(player,player+Vector2(game.aim.x,game.aim.z)*9/scale_factor,PAPER,2/scale_factor,true)
	draw_set_transform(Vector2.ZERO)
	if map.beach and (map.beach.warning or map.beach.high):
		var at = origin-Vector2(0,91)
		pill(Rect2(at-Vector2(78,13),Vector2(156,26)),INK,10)
		label("TIDE RISING!" if map.beach.warning else "HIGH TIDE",at,16,GOLD if map.beach.warning else BLUE,0,heavy)
	var nameplate = game.District.LEVELS[game.level].title.to_upper()
	label("%02d   %s" % [game.level+1,nameplate],origin+Vector2(0,75),12 if nameplate.length() > 14 else 15,PAPER,2)

func companions_button():
	var area = game.companions.button(self)
	area.position += Vector2(safe.end.x-size.x,safe.position.y)
	return area

func draw_depot():
	var center = size/2
	var shop = game.armory
	draw_set_transform(safe.position)
	pill(Rect2(24,22,166,54),Color("19142ad9"),17)
	star(Vector2(51,49),16,GOLD,5)
	label("$%d" % shop.cash,Vector2(120,49),25,LIME,0,heavy)
	var item = shop.GEAR[shop.current()]
	pill(Rect2(202,22,240,54),Color("19142acc"),15)
	draw_set_transform(Vector2.ZERO)
	var back = depot_back()
	pill(back,GOLD if back.has_point(get_local_mouse_position()) else BLUE,13)
	label("BACK" if game.touch else "BACK ESC",back.get_center(),18,INK,0,heavy)
	icon(shop.current(),safe.position+Vector2(240,48),86)
	draw_set_transform(safe.position)
	label(item.title,Vector2(344,38),17)
	var count = shop.ammo_left(shop.current())
	label("%s  %d / %d" % ["FUEL" if item.has("reach") else "AMMO",count,shop.capacity(shop.current())],Vector2(344,60),15,BLUE if count else RED,0)
	career_view.depot(self)
	draw_set_transform(Vector2.ZERO)
	if game.boarding < 3:
		var countdown = game.camera.unproject_position(game.hero.position+Vector3.UP*3.65)
		label(str(ceili(game.boarding)),countdown,72,BLUE,7,heavy)
		label("Step off the ring to cancel",Vector2(center.x,safe.end.y-62),25)
		return

	if game.touch:
		chip(companions_button(),"COMPANIONS",MINT)
	else:
		game.companions.draw_button(self)
	var selector = depot_panel(-1)
	var spec = game.District.LEVELS[game.level]
	var accent = [LIME,GOLD,RED,Color("ff87da"),MINT,BLUE,Color("ffb07a"),Color("f68bff")][game.level]
	var at = selector.get_center()
	pill(selector,INK,14)
	pill(selector.grow(-2),Color("19142a"),12)
	var prefix = "ENDLESS" if game.endless.active else "LEVEL  %02d" % (game.level+1)
	label("%s   /   %s" % [prefix,spec.rating],at-Vector2(0,13),15,accent,0,heavy)
	label(spec.title.to_upper(),at+Vector2(0,10),17 if spec.title.length() > 14 else 22,PAPER,0,heavy)
	for side in [-1,1]:
		var arrow = level_arrow(side)
		pill(arrow,accent if arrow.has_point(get_local_mouse_position()) else BLUE,12)
		var caption = "< Q" if side<0 else "R >"
		if game.touch:
			caption = "<" if side<0 else ">"
		label(caption,arrow.get_center(),17,INK,0,heavy)

	var rect = mission_button()
	var pos = rect.get_center()
	var hover = not game.endless.active and rect.has_point(get_local_mouse_position())
	pill(rect,MINT if hover else INK,14)
	pill(rect.grow(-2),Color("19142a"),12)
	if game.endless.active:
		var record = "Boss every 5 waves"
		if game.endless.best_wave(game.level) > 0:
			record = "Best: %d pts   •   Wave %d" % [game.endless.best_score(game.level),game.endless.best_wave(game.level)]
		if game.endless.save_error:
			record = "Records are temporary"
		label(record,pos,17,BLUE,0)
	else:
		var m = game.mission
		if not game.touch:
			var key = Rect2(rect.position+Vector2(14,9),Vector2(46,23))
			pill(key,MINT,7)
			label("TAB",key.get_center(),13,INK,0,heavy)
		label(m.TITLES[m.choice].to_upper(),pos+Vector2(0,-14),17,MINT,0,heavy)
		label("+$%d" % m.reward() if m.choice != m.OFF else "OFF",pos+Vector2(rect.size.x/2-45,-14),16,GOLD,0)
		if m.extra != m.OFF:
			label("2   •   %s   +$%d" % [m.TITLES[m.extra],m.PAY[m.extra]],pos+Vector2(0,13),16,GOLD,0)
		else:
			label(m.HINTS[m.choice],pos+Vector2(0,13),16,PAPER,0)
	if not game.touch:
		game.stations.draw_tags(self)

func item_rect(id):
	var gear = game.mode == "shop"
	var columns = game.armory.GEAR_COLUMNS if gear else 3
	var cell = Vector2((id-1)%columns,floori((id-1)/float(columns)))
	var spacing = Vector2(234,127 if gear else 191)
	return Rect2(size/2+Vector2(-545,-190)+cell*spacing,Vector2(220,114 if gear else 177))

func slot_center(slot):
	return size/2+Vector2(80+slot*112,246)

func centered(rect):
	return Rect2(rect.position+size/2,rect.size)

func shop_action(point):
	if centered(EXIT).has_point(point):
		return "exit"
	if centered(CHOOSE).has_point(point):
		return "choose"
	if game.mode == "shop":
		if centered(REFILL).has_point(point):
			return "refill"
		if game.selection in game.armory.owned and centered(UPGRADE).has_point(point):
			return "upgrade"
		for i in 4:
			if point.distance_to(slot_center(i)) < 40:
				return "slot%d" % i
	var count = game.armory.PERKS.size() if game.mode == "perks" else game.armory.GEAR.size()
	for id in range(1,count+1):
		if item_rect(id).has_point(point):
			return "item%d" % id
	return ""

func padlock(at):
	draw_arc(at-Vector2(0,3),6,PI,TAU,16,GOLD,3.5,true)
	pill(Rect2(at-Vector2(9,4),Vector2(18,14)),GOLD,3)
	draw_circle(at+Vector2(0,2),2.6,INK)
	draw_line(at+Vector2(0,3),at+Vector2(0,7),INK,2)

func draw_card(id):
	var shop = game.armory
	var item = shop.GEAR[id]
	var card = item_rect(id)
	var pos = card.get_center()
	var selected = id == game.selection
	var hover = card.has_point(get_local_mouse_position())
	var accent = Color(item.tint)
	var edge = GOLD if selected else (PAPER if hover else Color("514f62"))
	pill(card.grow(3 if selected else 1),edge,17)
	pill(card,Color("141422").lerp(accent,0.21 if selected else 0.085),15)
	var equipped = shop.slots.find(id)
	if equipped >= 0:
		draw_circle(pos+Vector2(-90,-37),13,LIME)
		label(str(equipped+1),pos+Vector2(-90,-37),16,INK,0)
	elif id not in shop.owned:
		padlock(pos+Vector2(-90,-37))
	if selected:
		star(pos+Vector2(89,-36),10+sin(time*4)*2,GOLD)
	icon(id,pos+Vector2(-53,7),121,0.28)
	var tier = shop.tier(id)
	if tier:
		var finish = Color(shop.FINISHES[tier-1].tint)
		for i in tier:
			star(pos+Vector2(-66+i*16,-37),8,finish,5)
	var words = item.title.split(" ")
	for i in words.size():
		label(words[i],pos+Vector2(49,-11+(i-(words.size()-1)*0.5)*20),16,GOLD if selected else PAPER,2,heavy)
	if id in shop.owned:
		label("Equipped" if equipped >= 0 else "Owned",pos+Vector2(49,25),15,LIME,0)
	else:
		label("$%d" % item.cost,pos+Vector2(49,25),18,GOLD,0)

func shop_frame(title, color):
	var shop = game.armory
	var center = size/2
	draw_rect(Rect2(Vector2.ZERO,size),Color("09071880"))
	var body = centered(Rect2(-568,-222,1136,528))
	var frame := StyleBoxFlat.new()
	frame.bg_color = Color("252635e6")
	frame.border_color = Color("fff3d4de")
	frame.set_border_width_all(3)
	frame.set_corner_radius_all(31)
	frame.shadow_color = Color("11091edd")
	frame.shadow_size = 8
	draw_style_box(frame,body)
	label(title,center+Vector2(0,-272),57,color,8,heavy)
	star(center+Vector2(-177,-274),16,PAPER)
	star(center+Vector2(177,-274),16,PAPER)
	label("$%d" % shop.cash,center+Vector2(-479,-268),33,LIME,5,heavy)
	if not game.touch:
		label("Arrows   Browse     Enter   Select",center+Vector2(402,-266),17)

func draw_upgrade(shop, id):
	var tier = shop.tier(id)
	var full = tier == shop.FINISHES.size()
	var finish = shop.FINISHES[tier-1 if full else tier]
	var at = centered(UPGRADE).get_center()
	var tint = Color(finish.tint)
	var price = finish.cost
	var key = "" if game.touch else "U    "
	var text = key + "UPGRADE    $%d" % price
	if full:
		text = "MAX UPGRADE"
	elif price > shop.cash:
		text = key + "NEED $%d MORE" % (price-shop.cash)
		tint = Color("df8f94")
	var bonus = tier if full else tier+1
	var stats = "%s   •   +%d%% speed   •   +%d capacity" % [finish.title,bonus*shop.SPEED_STEP,bonus*shop.PACK[id]]
	label(stats,at-Vector2(0,44),16,Color(finish.tint),2)
	chip(centered(UPGRADE),text,tint,not full and price <= shop.cash)
	var replacing = shop.slots.size() == 4 and id not in shop.slots
	var hint = "Tap to switch slots" if game.touch else "1 – 4   Switch slots"
	if replacing:
		hint = "Equip replaces slot %d" % (shop.active+1)
	label(hint,at+Vector2(0,43),15,PAPER,0)

func draw_shop():
	shop_frame("ARMORY",GOLD)
	var shop = game.armory
	var id = game.selection
	var item = shop.GEAR[id]
	var center = size/2
	for gear in shop.GEAR:
		draw_card(gear)
	var panel = centered(Rect2(189,-200,362,391))
	var pos = panel.get_center()
	pill(panel,Color("151527"),20)
	label(item.title,pos+Vector2(0,-163),30,PAPER,2,heavy)
	icon(id,pos+Vector2(0,-99+sin(time*2.6)*3),195,0.16)
	label(item.effect.to_upper(),pos+Vector2(0,-41),19,Color(item.tint),2,heavy)
	label(item.detail,pos+Vector2(0,-16),16,PAPER,0)
	var interval = shop.interval(id)
	var rate = "%.1f shots / sec" % (1.0/interval)
	if id == 3:
		rate = "%.1f volleys / sec" % (1.0/interval)
	elif item.has("reach"):
		rate = "%.1f hits / sec" % (1.0/interval)
	elif id in [shop.MELON,shop.FIZZ]:
		rate = "%.2fs cooldown" % interval
	if shop.tier(id):
		var finish = shop.FINISHES[shop.tier(id)-1]
		label(finish.title.to_upper(),pos+Vector2(-124,-108),15,Color(finish.tint),2,heavy)
	label(rate,pos+Vector2(0,7),16,PAPER,0)
	var unit = "FUEL" if item.has("reach") else "AMMO"
	if id in shop.owned:
		var amount = shop.refill_size(id)
		var price = shop.refill_cost(id)
		var count = shop.ammo_left(id)
		label("%s   %d / %d" % [unit,count,shop.capacity(id)],pos+Vector2(0,36),18,BLUE if count else RED,0,heavy)
		var key = "" if game.touch else "R    "
		var refill = key + "+%d %s    $%d" % [amount,unit,price]
		if amount == 0:
			refill = unit+" FULL"
		elif price > shop.cash:
			refill = key + "NEED $%d MORE" % (price-shop.cash)
		chip(centered(REFILL),refill,BLUE if price <= shop.cash else Color("df8f94"),amount > 0 and price <= shop.cash)
	else:
		label("Includes %d %s" % [shop.starter_ammo(id),unit.to_lower()],pos+Vector2(0,67),19,BLUE,0,heavy)
	var text = "EQUIP"
	var tint = LIME
	if id == shop.current():
		text = "IN HAND"
		tint = BLUE
	elif id not in shop.owned:
		if item.cost <= shop.cash:
			text = "BUY + EQUIP   $%d" % item.cost
			tint = GOLD
		else:
			text = "NEED   $%d MORE" % (item.cost-shop.cash)
			tint = Color("df8f94")
	elif id in shop.slots:
		text = "USE SLOT   %d" % (shop.slots.find(id)+1)
	chip(centered(CHOOSE),text,tint,id != shop.current() and (id in shop.owned or item.cost <= shop.cash))
	chip(centered(EXIT),"EXIT" if game.touch else "ESC   EXIT",LIME)
	if id in shop.owned:
		draw_upgrade(shop,id)
	else:
		var full = shop.slots.size() == 4
		label("REPLACE SLOT %d" % (shop.active+1) if full else "LOADOUT",center+Vector2(-169,229),21,GOLD,2,heavy)
		label("Tap to switch slots" if game.touch else "1 – 4   Switch slots",center+Vector2(-169,260),17,PAPER,0)
	for i in 4:
		var at = slot_center(i)
		var active = i == shop.active
		draw_circle(at,41,GOLD if active else Color("686779"))
		draw_circle(at,37,Color("121423"))
		if i < shop.slots.size():
			icon(shop.slots[i],at,96)
		draw_circle(at+Vector2(-31,24),14,GOLD if active else PAPER)
		label(str(i+1),at+Vector2(-31,24),17,INK,0)

func perk_badge(id, at, tint, zoom):
	draw_set_transform(at,-0.09,Vector2.ONE*zoom)
	draw_circle(Vector2.ZERO,49,INK)
	draw_circle(Vector2.ZERO,45,tint.darkened(0.52))
	draw_arc(Vector2.ZERO,43,0,TAU,56,tint,3,true)
	draw_arc(Vector2.ZERO,38,PI*1.12,PI*1.61,18,Color(1,1,1,0.28),3,true)
	match id:
		"heart":
			for s in [-1,1]:
				draw_circle(Vector2(12*s,-9),15,tint)
			draw_colored_polygon(PackedVector2Array([Vector2(-26,-3),Vector2(26,-3),Vector2(0,27)]),tint)
			draw_circle(Vector2(-14,-14),5,PAPER)
		"shoes":
			for i in 3:
				draw_line(Vector2(-34+i*4,-18+i*9),Vector2(-10,-18+i*9),PAPER,4,true)
			pill(Rect2(-13,-23,24,35),tint,5)
			pill(Rect2(-13,0,41,20),tint,9)
			pill(Rect2(-14,14,43,7),PAPER,3)
			for i in 2:
				draw_line(Vector2(1,-11+i*7),Vector2(12,-10+i*7),INK,3,true)
		"regen":
			pill(Rect2(-9,-25,18,50),tint,4)
			pill(Rect2(-25,-9,50,18),tint,4)
			star(Vector2(19,-20),11,PAPER)
			star(Vector2(-20,17),7,PAPER)
		"cash":
			draw_circle(Vector2.ZERO,29,Color("d17a1d"))
			draw_circle(Vector2(0,-3),28,tint)
			draw_arc(Vector2(0,-3),23,0,TAU,48,Color("ee9219"),3,true)
			label("$",Vector2(0,-4),33,INK,0,heavy)
		"jam":
			pill(Rect2(-19,-18,38,46),tint,9)
			pill(Rect2(-21,-25,42,10),GOLD,4)
			pill(Rect2(-19,-8,38,24),PAPER,3)
			star(Vector2(0,4),12,RED,6)
		"magnet":
			draw_arc(Vector2(0,5),18,0,PI,32,tint,14,true)
			for side in [-1,1]:
				pill(Rect2(18*side-7,-19,14,25),tint,2)
				pill(Rect2(18*side-7,-25,14,11),PAPER,2)
			star(Vector2(0,-10),10,GOLD)
	draw_set_transform(Vector2.ZERO)

func perk_stat(id, rank):
	var item = game.armory.PERKS[id]
	var value = game.armory.perk_value(id,rank)
	return ("+" if value > 0 and not item.has("base") else "") + str(value) + item.unit

func draw_perks():
	var shop = game.armory
	var accent = Color("d3a6ff")
	shop_frame("PERKS",accent)
	var total = 0
	var ids = shop.PERKS.keys()
	for i in ids.size():
		var key = ids[i]
		var perk = shop.PERKS[key]
		var level = shop.rank(key)
		total += level
		var tint = Color(perk.tint)
		var card = item_rect(i+1)
		var pos = card.get_center()
		var picked = game.selection == i+1
		var edge = BLUE if picked else (PAPER if card.has_point(get_local_mouse_position()) else Color("514f62"))
		pill(card.grow(3 if picked else 1),edge,17)
		pill(card,Color("141422").lerp(tint,0.2 if picked else 0.06),15)
		perk_badge(key,pos-Vector2(0,24),tint,1.0)
		label(perk.title,pos+Vector2(0,40),20,PAPER,2,heavy)
		for j in shop.PRICES.size():
			pill(Rect2(pos+Vector2((j-1)*41-18,62),Vector2(36,9)),tint if level>j else Color("514e68"),4)
	var id = ids[game.selection-1]
	var item = shop.PERKS[id]
	var rank = shop.rank(id)
	var limit = shop.PRICES.size()
	var panel = centered(Rect2(189,-200,362,391))
	var mid = panel.get_center()
	pill(panel,Color("151527"),20)
	label(item.title,mid+Vector2(0,-163),30,PAPER,2,heavy)
	perk_badge(id,mid+Vector2(0,-75+sin(time*2.6)*3),Color(item.tint),1.28)
	label("RANK  %d / %d" % [rank,limit],mid+Vector2(0,12),20,accent,0,heavy)
	label(item.detail,mid+Vector2(0,48),19,PAPER,0)
	var stats = perk_stat(id,rank)
	var text = "MAX RANK"
	var enabled = false
	if rank < limit:
		stats += "    →    " + perk_stat(id,rank+1)
		var cost = shop.PRICES[rank]
		enabled = shop.cash >= cost
		text = "NEXT RANK   $%d" % cost if enabled else "NEED   $%d MORE" % (cost-shop.cash)
	label(stats,mid+Vector2(0,83),23,Color(item.tint),0,heavy)
	chip(centered(CHOOSE),text,GOLD if enabled else (LIME if rank == limit else Color("df8f94")),enabled)
	chip(centered(EXIT),"EXIT" if game.touch else "ESC   EXIT",LIME)
	label("Permanent upgrades   •   Always active",size/2+Vector2(2,242),20,PAPER,0)
	label("%d / %d ranks" % [total,limit*ids.size()],size/2+Vector2(400,242),21,accent,0,heavy)
