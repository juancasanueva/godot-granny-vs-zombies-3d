extends RefCounted

# These indices are saved with the wallet; append new flavors rather than reordering.
const DRINKS = [
	{title="Lime Dash", tint="a5ff48", detail="+25% speed", cost=30, duration=45},
	{title="Berry Rush", tint="ff569c", detail="Half Jam cooldown", cost=30, duration=45},
	{title="Peach Pull", tint="ffac50", detail="+1.5 m pickup range", cost=30, duration=45},
]

var queued := -1
var active := -1
var remaining := 0.0

func restore(armory):
	var index = armory.queued_drink
	queued = index if index >= 0 and index < DRINKS.size() else -1
	armory.queued_drink = queued

func buy(index: int, armory) -> bool:
	if index < 0 or index >= DRINKS.size() or armory.queued_drink != -1:
		return false
	var price = DRINKS[index].cost
	if armory.cash < price:
		return false
	armory.cash -= price
	queued = index
	armory.queued_drink = queued
	armory.save()
	return true

func begin(armory):
	clear()
	restore(armory)
	if queued == -1:
		return
	active = queued
	remaining = DRINKS[active].duration
	queued = -1
	armory.queued_drink = -1
	armory.save()

func clear():
	active = -1
	remaining = 0.0

func tick(dt: float):
	if active == -1:
		return
	remaining -= dt
	if remaining <= 0.0:
		clear()

func speed_factor() -> float:
	return 1.25 if active == 0 else 1.0

func jam_factor() -> float:
	return 0.5 if active == 1 else 1.0

func magnet_bonus() -> float:
	return 1.5 if active == 2 else 0.0

func build(parent, art):
	var red = "d32f52"
	var ice = "+79faff"
	var trim = "18233f"
	art.box(parent,Vector3(0,.09,0),Vector3(1.82,.18,.78),trim)
	art.box(parent,Vector3(0,1.34,-.16),Vector3(1.98,2.4,.62),red)
	for side in [-1,1]:
		art.tube(parent,Vector3(.91*side,1.34,.26),.15,.15,2.4,red)
		art.box(parent,Vector3(.91*side,1.34,.411),Vector3(.033,2.19,.018),ice)
	art.box(parent,Vector3(0,2.34,.24),Vector3(1.76,.46,.31),trim)
	_cherries(parent,art)
	art.box(parent,Vector3(0,1.43,.16),Vector3(1.73,1.4,.08),"142e4a")
	for row in 2:
		var y = .83+.63*row
		art.box(parent,Vector3(-.2,y,.31),Vector3(1.21,.055,.23),"73859c")
		art.box(parent,Vector3(-.2,y,.425),Vector3(1.2,.018,.018),ice)
		for i in DRINKS.size():
			_can(parent,art,Vector3(-.59+i*.39,y+.28,.29),DRINKS[i].tint)
	var glass := StandardMaterial3D.new()
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.albedo_color = Color("94f5ff24")
	glass.roughness = .15
	var pane = art.box(parent,Vector3(-.2,1.44,.444),Vector3(1.22,1.31,.012),trim)
	pane.material_override = glass
	pane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for x in [-.66,-.56]:
		art.box(parent,Vector3(x,1.89,.455),Vector3(.026,.32,.01),"a7edff").rotation.z = -.47

	# Coin slot, illuminated flavor keys and the collection flap.
	art.box(parent,Vector3(.62,1.43,.29),Vector3(.4,1.39,.26),trim)
	art.box(parent,Vector3(.61,1.91,.43),Vector3(.24,.09,.04),"abbac9")
	art.box(parent,Vector3(.61,1.91,.451),Vector3(.18,.04,.01),"13182d")
	for i in DRINKS.size():
		art.ball(parent,Vector3(.61,1.64-.29*i,.424),Vector3(.2,.2,.08),"+"+DRINKS[i].tint)
	art.box(parent,Vector3(0,.45,.26),Vector3(1.72,.62,.34),red)
	art.box(parent,Vector3(-.2,.46,.44),Vector3(1.16,.33,.06),trim)
	art.box(parent,Vector3(-.2,.56,.47),Vector3(.96,.04,.018),ice)
	for i in 4:
		art.box(parent,Vector3(.62,.33+.075*i,.43),Vector3(.29,.034,.032),trim)
	art.light(parent,Vector3(-.18,1.7,.46),"76eaff",1.35,2.4)

func _can(parent, art, at, tint):
	art.tube(parent,at,.127,.127,.41,"+"+tint,12)
	for side in [-1,1]:
		art.tube(parent,at+Vector3.UP*.216*side,.116,.116,.04,"dbe7ee",12)
	art.box(parent,at+Vector3(0,0,.12),Vector3(.18,.084,.013),"ffffff").rotation.z = .38

func _cherries(parent, art):
	for side in [-1,1]:
		art.box(parent,Vector3(.055*side,2.375,.41),Vector3(.025,.19,.018),"+99ff67").rotation.z = side*.59
		art.ball(parent,Vector3(.105*side,2.285,.42),Vector3(.2,.2,.104),"+ff335f")
		art.ball(parent,Vector3(.105*side-.038,2.32,.466),Vector3(.045,.044,.02),"+ffffff")
		for i in 3:
			art.box(parent,Vector3((.46+.05*i)*side,2.265+.075*i,.415),Vector3(.32+.1*i,.028,.026),"+79faff")
	art.ball(parent,Vector3(.079,2.47,.42),Vector3(.18,.07,.03),"+99ff67").rotation.z = .34
