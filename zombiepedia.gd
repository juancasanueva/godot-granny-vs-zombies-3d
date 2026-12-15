extends RefCounted

# Ordered by first encounter, with the district bosses at the end.
const ENTRIES = [
	{kind=1, title="Walker", wave=1, color="bdee54",
	 behavior="Shuffles straight for you. A crowd can box you in at a corner.",
	 tip="Walk backward while you fire. Leave a gap to slip through before they surround you."},
	{kind=26, title="Surfer", wave=1, color="38e6ef",
	 behavior="Lines up the board, then glides straight at you.",
	 tip="Wait for the board to point your way, then step sideways."},
	{kind=29, title="Security Guard", wave=1, color="84ceff",
	 behavior="Blows a whistle to make the other zombies near him move faster.",
	 tip="Watch for the uniform. Pick him off before the crowd speeds up."},
	{kind=2, title="Runner", wave=2, color="65edc9",
	 behavior="The orange hat gives it away. It outruns the pack but has less health than a Walker.",
	 tip="Pick off the orange hat first. Keep moving so the pack can’t catch up."},
	{kind=11, title="Zombie Dog", wave=2, color="ffb763",
	 behavior="Zigzags at high speed, then runs straight at you for the last leap.",
	 tip="Back up and aim down the middle. Let the dog finish its zigzag before you fire."},
	{kind=7, title="Spitter", wave=2, color="a8f542",
	 behavior="Stops at a distance and spits slime at the green circle under your feet.",
	 tip="Step outside the circle. The glob can't follow you, and taking out the Spitter cancels it."},
	{kind=9, title="Exploder", wave=2, color="ff8056",
	 behavior="Blows up on defeat. The blast hurts you and nearby zombies, including other Exploders.",
	 tip="Lead it into a crowd, then back away before the final hit. Let the blast do the rest."},
	{kind=14, title="Clown", wave=2, color="ff779e",
	 behavior="Zigzags wildly. When it goes down, two smaller zombies take its place.",
	 tip="Back up before the last hit. The little ones won't split again."},
	{kind=22, title="Spider Zombie", wave=2, color="ff8973",
	 behavior="Crawls low and fast, straight at you. It can hide in a crowd of taller zombies.",
	 tip="Watch the gaps between their feet. Back away before the spider gets close."},
	{kind=27, title="Lifeguard", wave=2, color="ff6957",
	 behavior="A whistle makes nearby zombies move faster for a short time.",
	 tip="Pick off the red visor before the crowd catches up."},
	{kind=30, title="Shopaholic", wave=2, color="ff92bc",
	 behavior="Raises both shopping bags, then rushes straight down the aisle.",
	 tip="Step sideways when the bags go up. Let her fly past."},
	{kind=3, title="Brute", wave=3, color="7fe3ff",
	 behavior="A slow, heavy hitter with a long reach. It has more than twice the health of a Walker.",
	 tip="Clear the fast ones first. Keep circling the Brute and stay out of arm's reach."},
	{kind=8, title="Disco", wave=3, color="ff81c9",
	 behavior="Makes nearby Walkers 40% faster. Pink notes float above everyone dancing to the beat.",
	 tip="Go for the headphones. Once Disco is down, the Walkers lose their speed boost."},
	{kind=10, title="Armored", wave=3, color="8ecfff",
	 behavior="The steel plates cut frontal damage in half. Its sides and back are exposed.",
	 tip="Slip past it as it closes in. Hit the side or back before it turns to face you."},
	{kind=12, title="Golden", wave=3, color="ffd34e",
	 behavior="Runs away instead of attacking. It escapes after 14 seconds and leaves nothing behind.",
	 tip="Follow the gold star on the map. Catch it in time, then collect the guaranteed cash."},
	{kind=15, title="Screamer", wave=3, color="d79bff",
	 behavior="Its shriek sends nearby zombies rushing at you.",
	 tip="Pick it off before the crowd closes in. If you hear a shriek, head for open ground."},
	{kind=16, title="Burrower", wave=3, color="eab178",
	 behavior="Dives underground and tunnels toward you. A warning marks where it will surface.",
	 tip="Step clear of the mark. Turn around and hit it as soon as it pops up."},
	{kind=21, title="Firefighter", wave=3, color="ffc450",
	 behavior="The suit cuts damage from explosions by 75%. Direct hits still do full damage.",
	 tip="Save the blasts for the crowd. Go for direct hits on the Firefighter."},
	{kind=24, title="Thief", wave=3, color="72d8ff",
	 behavior="Steals up to $25 on contact, then turns and runs away.",
	 tip="You have 10 seconds to take down the Thief and get your money back."},
	{kind=17, title="Medic", wave=4, color="6af1bd",
	 behavior="Keeps patching up wounded zombies nearby. It can't heal itself.",
	 tip="Take out the Medic first so the damage you deal to the horde sticks."},
	{kind=18, title="Mime", wave=4, color="98cdff",
	 behavior="Puts up an invisible wall that briefly blocks your path.",
	 tip="Slide along the wall to get around either end, or take down the Mime to clear it."},
	{kind=23, title="Magician", wave=4, color="d194ff",
	 behavior="Teleports a short distance. A purple mark shows where the Magician will appear.",
	 tip="Step away from the purple mark. Be ready for the Magician to pop up there."},
	{kind=25, title="Necromancer", wave=4, color="80ffb9",
	 behavior="Revives nearby ordinary zombies that have just fallen. Each can rise only once.",
	 tip="Take out the Necromancer first, before it can bring back the ones you just beat."},
	{kind=4, title="The Gardener", wave=5, color="c6ef49",
	 behavior="Slams the ground to call two Walkers on arrival and three more at half health.",
	 tip="Use Jam Burst when the Walkers surface. Keep moving and finish off every last one."},
	{kind=5, title="Big Joe", wave=6, color="ff8764",
	 behavior="Marks a straight lane with orange arrows, then drops his shoulder and charges.",
	 tip="Sidestep as soon as the arrows appear. Turn and hit him while he's stunned."},
	{kind=6, title="The Undertaker", wave=7, color="d7a4ff",
	 behavior="His bell calls ghosts from a purple circle. At half health, one circle becomes three.",
	 tip="Run across the row of circles, not along it. Get out before the inner rings reach the rims."},
	{kind=13, title="The Foreman", wave=8, color="ff992c",
	 behavior="His fists split the street along three orange cracks. At half health, he opens five.",
	 tip="Back up to widen the gaps. Step between the orange lanes before his fists land."},
	{kind=19, title="The Ringmaster", wave=9, color="ff7299",
	 behavior="Calls in miniature Clowns, then marks a lane for a straight charge.",
	 tip="Dodge sideways out of the lane. Hit him while he recovers."},
	{kind=20, title="The Conductor", wave=10, color="51fff0",
	 behavior="Summons passengers, charges across the platform and calls in trains.",
	 tip="Dodge sideways. Lead his passengers onto the tracks and let the train clear them out."},
	{kind=28, title="The Captain", wave=11, color="48f5d2",
	 behavior="Marks your position with a turquoise ring. A surge of surf hits a moment later.",
	 tip="Leave the ring as soon as it appears. Keep a dry escape route in sight."},
	{kind=31, title="Mascot", wave=12, color="ff9056",
	 behavior="The mall’s giant rabbit jumps and lands with a stomp inside the pink circle.",
	 tip="Move out of the circle before the ring closes. Don’t back into a shop window."},
]
const PORTRAIT = 136
const FIRST_BOSS = 23
var is_open := false
var index := 0
var origin := Vector2.ZERO
var zoom := 1.0
var tall := false
var touch := false
var stage: SubViewport
var atlas: SubViewport
var model: Node3D
var age := 0.0
var yaw := 0.0
var dragging := false
var body_font := SystemFont.new()

func _init():
	body_font.font_names = PackedStringArray(["Noto Sans","Arial","DejaVu Sans"])
	body_font.font_weight = 650

func layout(hud):
	var area = hud.safe
	touch = hud.game.touch != null
	tall = hud.size.x/hud.size.y < 1.3
	var base = Vector2(800,1160) if tall else Vector2(1280,720)
	zoom = minf(area.size.x/base.x,area.size.y/base.y)
	origin = area.position+(area.size-base*zoom)/2

func back():
	return Rect2(578 if tall else 1058,25 if touch else 30,162,60 if touch else 50)

func frame():
	return Rect2(48,100,704,398) if tall else Rect2(56,100,448,434)

func arrow(side):
	var box = frame()
	var size = Vector2(64,68) if touch else Vector2(46,52)
	var center = box.get_center()+Vector2(side*(box.size.x/2-39),0)
	return Rect2(center-size/2,size)

func tile(i):
	var boss = i >= FIRST_BOSS
	var slot = i-FIRST_BOSS if boss else i
	if tall:
		var columns = 3 if boss else 8
		var x = 561 if boss else 48
		return Rect2(x+(slot%columns)*63,975+floori(float(slot)/columns)*60,52,52)
	var columns = 4 if boss else 12
	var x = 934 if boss else 56
	return Rect2(x+(slot%columns)*72,574+floori(float(slot)/columns)*72,60,60)

func handle(hud, event, code, click):
	if not is_open:
		if code != KEY_Z and not (click and hud.book_button().has_point(event.position)):
			return false
		layout(hud)
		is_open = true
		if DisplayServer.get_name() != "headless":
			make_portraits(hud)
		stage = studio(hud,Vector2i(576,576),3.42,1.42)
		select(hud,index)
		return true
	layout(hud)
	if code in [KEY_Z,KEY_ESCAPE]:
		close()
	elif code in [KEY_LEFT,KEY_A,KEY_RIGHT,KEY_D]:
		select(hud,index+(-1 if code in [KEY_LEFT,KEY_A] else 1))
	elif event is InputEventMouseMotion and dragging:
		yaw += event.relative.x*0.012/zoom
	elif event is InputEventMouseButton:
		var point = (event.position-origin)/zoom
		if event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
			dragging = false
		elif click:
			if back().has_point(point):
				close()
			elif arrow(-1).has_point(point) or arrow(1).has_point(point):
				select(hud,index+(-1 if arrow(-1).has_point(point) else 1))
			elif frame().has_point(point):
				dragging = true
			else:
				for i in ENTRIES.size():
					if tile(i).has_point(point):
						select(hud,i)
						break
		elif event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			select(hud,index+(-1 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1))
	return true

func close():
	is_open = false
	dragging = false
	stage.queue_free()
	stage = null
	model = null
	clear_portraits()

func clear_portraits():
	if atlas:
		atlas.queue_free()
		atlas = null

func studio(hud, pixels, span, center):
	var view = SubViewport.new()
	view.size = pixels
	view.transparent_bg = true
	view.own_world_3d = true
	view.msaa_3d = Viewport.MSAA_4X
	hud.add_child(view)
	var cam = Camera3D.new()
	view.add_child(cam)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = span
	cam.position = Vector3(0,center+0.84,8)
	cam.look_at(Vector3(0,center,0))
	for data in [[-37,-36,1.52,"ffe8cc"],[-12,43,0.61,"c4e7ff"],[-35,151,2.06,"c1daff"]]:
		var sun = DirectionalLight3D.new()
		sun.rotation_degrees = Vector3(data[0],data[1],0)
		sun.light_energy = data[2]
		sun.light_color = Color(data[3])
		view.add_child(sun)
	return view

# One orthographic strip renders all the headshots once, including Granny's tip portrait.
func make_portraits(hud):
	var count = ENTRIES.size()+1
	var span = 1.67
	atlas = studio(hud,Vector2i(PORTRAIT*count,PORTRAIT),span,0)
	for i in count:
		var kind = ENTRIES[i].kind if i < ENTRIES.size() else 0
		var actor = hud.game.art.actor(atlas,kind)
		actor.scale = Vector3.ONE
		actor.position = Vector3((i-(count-1)*0.5)*span,-1.13 if kind == hud.game.DOG else -2.04,0)
		if kind == hud.game.SURFER:
			actor.get_node("Body/Surfboard").hide()
		elif kind == hud.game.art.SPIDER:
			actor.position.y = -0.58
			# The low crop also catches the rear legs and their shadow.
			actor.get_node("Body/Left").hide()
			actor.get_node("Body/Right").hide()
			actor.get_node("FootShadow").hide()
		elif kind == hud.game.MASCOT:
			actor.scale *= 0.71
			actor.position.y = -1.74
		elif kind in [hud.game.RINGMASTER,hud.game.CONDUCTOR,hud.game.CAPTAIN,hud.game.art.MAGICIAN]:
			# Keep oversized hats inside their portrait cells.
			actor.scale *= 0.88
			actor.position.y = -1.94
		actor.rotation.y = -0.18
		for child in actor.get_node("Body/Chest").get_children():
			if child.name != "Head":
				child.hide()
	atlas.render_target_update_mode = SubViewport.UPDATE_ONCE

func select(hud, i):
	index = wrapi(i,0,ENTRIES.size())
	age = 0
	dragging = false
	var kind = ENTRIES[index].kind
	yaw = -0.36 if kind in [hud.game.DOG,hud.game.art.SPIDER] else 0.36
	if model:
		model.free()
	model = hud.game.art.actor(stage,kind)
	model.scale = Vector3.ONE*(1.41 if kind == hud.game.DOG else 1.0)
	if kind == hud.game.art.SPIDER:
		# Tilt the low crawler toward the camera so the leg motion stays visible.
		model.position.y = 0.68
		model.rotation.x = 0.32
	elif kind == hud.game.MASCOT:
		model.scale *= 0.81
	elif kind in [hud.game.RINGMASTER,hud.game.CONDUCTOR,hud.game.CAPTAIN,hud.game.art.MAGICIAN]:
		model.scale *= 0.95
	animate(hud,0)

func animate(hud, dt):
	age += dt
	var kind = ENTRIES[index].kind
	var game = hud.game
	var beat = age*(7.8 if kind in [game.DOG,game.DISCO,game.art.SPIDER,game.art.THIEF,2] else 3.9)
	var attack = smoothstep(0.65,1.0,sin(age*2.7))
	model.rotation.y = yaw+0.12*sin(age*1.6)
	game.art.pose(model,beat,0.64,0,attack)
	var t = fposmod(age,3.6)
	if kind == game.DISCO:
		game.art.dance(model,beat)
	elif t > 1.3 and t < 2.5:
		var progress = (t-1.3)/1.2
		if kind in [game.RINGMASTER,game.CONDUCTOR] and fposmod(age,7.2) >= 3.6:
			game.art.shoulder_charge(model,sin(PI*progress),0)
		elif kind in [game.GARDENER,game.FOREMAN,game.RINGMASTER,game.CONDUCTOR]:
			game.art.unearth(model,progress)
		elif kind == game.BIG_JOE:
			game.art.shoulder_charge(model,sin(PI*progress),0)
		elif kind == game.UNDERTAKER:
			game.art.toll(model,progress)
		elif kind == game.SPITTER:
			game.art.spit_pose(model,progress)

func portrait(hud, id, rect):
	if atlas:
		hud.draw_texture_rect_region(atlas.get_texture(),rect,Rect2(id*PORTRAIT,0,PORTRAIT,PORTRAIT))

func text(hud, words, at, width, px, color, face):
	var fit = mini(px,floori(px*width/maxf(1,face.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x)))
	hud.draw_string(face,at,words,HORIZONTAL_ALIGNMENT_LEFT,-1,fit,color)

func wrap_lines(words, width):
	var wrapped = []
	var line = ""
	for word in words.split(" "):
		if body_font.get_string_size(line+" "+word,HORIZONTAL_ALIGNMENT_LEFT,-1,21).x > width:
			wrapped.append(line)
			line = ""
		line += (" " if line else "")+word
	wrapped.append(line)
	return wrapped

func lines(hud, words, at, width, color):
	for line in wrap_lines(words,width):
		text(hud,line,at,width,21,color,body_font)
		at.y += 28

func showcase(hud, rect, accent, mouse):
	var mid = rect.get_center()
	var bg = Color("252042").lerp(accent,0.22)
	hud.pill(rect,bg,22)
	# A comic burst behind the live model. Keep the corners inside the rounded frame.
	for i in 28:
		var ray = Vector2.RIGHT.rotated(TAU*i/28)
		var a = ray.rotated(-0.049)*(rect.size/2-Vector2.ONE*4)
		var b = ray.rotated(0.049)*(rect.size/2-Vector2.ONE*4)
		hud.draw_colored_polygon(PackedVector2Array([mid,mid+a,mid+b]),bg.lerp(accent,0.15))
	for i in 4:
		for j in 6-i:
			var dot = Vector2(17+j*13,18+i*13)
			hud.draw_circle(rect.position+dot,3-i*0.52,Color("ffffff36"))
			hud.draw_circle(rect.end-dot,3-i*0.52,Color("ffffff36"))
	var side = rect.size.y-4
	var texture_rect = Rect2(mid-Vector2.ONE*side/2-Vector2(0,8),Vector2.ONE*side)
	hud.pill(Rect2(mid+Vector2(-94,side*0.39-16),Vector2(188,24)),Color("18162c88"),12)
	if DisplayServer.get_name() != "headless":
		hud.draw_texture_rect(stage.get_texture(),texture_rect,false)
	for sign in [-1,1]:
		var button = arrow(sign)
		var hot = button.has_point(mouse)
		hud.pill(button,hud.INK if hot else Color("19122bbb"),15)
		var point = button.get_center()
		hud.draw_polyline(PackedVector2Array([point+Vector2(-5*sign,-10),point+Vector2(5*sign,0),
			point+Vector2(-5*sign,10)]),accent if hot else hud.PAPER,5,true)
	hud.label("DRAG TO TURN",Vector2(mid.x,rect.end.y-20),15,hud.PAPER,2)

func profile(hud, at, data, accent):
	var game = hud.game
	var k = data.kind
	var district = game.BOSSES.find(k)
	var where = "ALL DISTRICTS" if district < 0 else game.District.LEVELS[district].title.to_upper()
	if k in [game.SURFER,game.LIFEGUARD]:
		where = game.District.LEVELS[game.District.BEACH].title.to_upper()
	elif k in [game.SECURITY_GUARD,game.SHOPAHOLIC]:
		where = game.District.LEVELS[game.District.MALL].title.to_upper()
	var tier = "BOSS   /   " if district >= 0 else "FIRST SEEN   /   "
	text(hud,"%sWAVE %d    •    %s" % [tier,data.wave,where],at+Vector2(0,32),478,18,accent,hud.font)
	hud.label("%02d  /  %02d" % [index+1,ENTRIES.size()],at+Vector2(583,25),18,Color("c0b5d2"),0)
	text(hud,data.title.to_upper(),at+Vector2(0,94),640,55,hud.PAPER,hud.heavy)
	var numbers = [str(game.LIFE[k]),str(game.CONTACT_DAMAGE[k]),"$%d" % game.BOUNTY[k]]
	var odds = 100 if k == game.GOLDEN else roundi(100*(1.0-game.loot.EMPTY_CHANCE))
	for i in 3:
		var start = at+Vector2(218*i,114)
		hud.pill(Rect2(start,Vector2(204,56)),Color("19132c"),14)
		text(hud,["HEALTH","DAMAGE","CASH (%d%%)" % odds][i],start+Vector2(15,35),108,16,Color("d1c5df"),hud.font)
		hud.label(numbers[i],start+Vector2(159,28),26,[hud.RED,hud.BLUE,hud.GOLD][i],0,hud.heavy)
	text(hud,"BEHAVIOR",at+Vector2(0,209),640,18,accent,hud.font)
	lines(hud,data.behavior,at+Vector2(0,240),635,hud.PAPER)
	hud.pill(Rect2(at+Vector2(0,293),Vector2(640,120)),Color("473451"),19)
	hud.draw_circle(at+Vector2(55,353),38,Color("261c38"))
	portrait(hud,ENTRIES.size(),Rect2(at+Vector2(8,306),Vector2(94,94)))
	text(hud,"GRANNY'S TIP",at+Vector2(107,322),510,18,hud.GOLD,hud.font)
	lines(hud,data.tip,at+Vector2(107,353),512,hud.PAPER)

func draw(hud):
	layout(hud)
	var mouse = (hud.get_local_mouse_position()-origin)/zoom
	var accent = Color(ENTRIES[index].color)
	hud.draw_rect(Rect2(Vector2.ZERO,hud.size),Color("0d091de6"))
	hud.draw_set_transform(origin,0,Vector2.ONE*zoom)
	var x = 48 if tall else 56
	hud.pill(Rect2(x,30,50,50),hud.LIME,15)
	hud.skull(Vector2(x+25,54),hud.PAPER)
	text(hud,"ZOMBIEPEDIA",Vector2(x+64,71),424,48,hud.LIME,hud.heavy)
	hud.pill(back(),hud.GOLD if back().has_point(mouse) else hud.PAPER,16)
	hud.label("BACK" if touch else "BACK ESC",back().get_center(),18,hud.INK,0,hud.heavy)
	var panel = Rect2(48,100,704,832) if tall else Rect2(56,100,1168,434)
	hud.pill(panel.grow(6),hud.INK,28)
	hud.pill(panel,Color("302441"),24)
	showcase(hud,frame(),accent,mouse)
	profile(hud,Vector2(80,498) if tall else Vector2(544,100),ENTRIES[index],accent)
	var y = 961 if tall else 562
	text(hud,"MEET THE ZOMBIES",Vector2(tile(0).position.x,y),300,20,hud.PAPER,hud.font)
	text(hud,"BOSSES",Vector2(tile(FIRST_BOSS).position.x,y),140,20,hud.GOLD,hud.font)
	hud.label("Tap a portrait" if touch else "A / D   •   Browse",Vector2(433 if tall else 814,y-7),16,Color("d1c5df"),0)
	for i in ENTRIES.size():
		var tile_rect = tile(i)
		var color = Color(ENTRIES[i].color)
		var active = i == index
		var hot = tile_rect.has_point(mouse)
		if active or hot:
			hud.pill(tile_rect.grow(4),color if active else hud.PAPER,19)
		hud.pill(tile_rect,Color("211b35"),16)
		hud.pill(tile_rect.grow(-4),Color("322a48").lerp(color,0.51 if active else 0.18),13)
		portrait(hud,i,tile_rect.grow(-3))
		if ENTRIES[i].kind in hud.game.BOSSES:
			hud.star(tile_rect.position+Vector2(11,10),10,hud.GOLD,5)
	hud.draw_set_transform(Vector2.ZERO)
