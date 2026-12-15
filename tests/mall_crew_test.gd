extends SceneTree

const GUARD = 29
const SHOPPER = 30
const MASCOT = 31
const COSTUMES = {
	GUARD: ["security_guard","Chest/Head/PatrolCap"],
	SHOPPER: ["shopaholic","Chest/SleeveL/HandL/BagL"],
	MASCOT: ["mascot","Chest/Head/EarR"],
}
const BOSSES = [MASCOT]
const GOLDEN = 12
const CONTACT_RANGE = {SHOPPER: 0.9}
const STREET_YAW = 0.0

var art = preload("res://cast.gd").new()
var mix = preload("res://game_audio.gd").new()
var crew
var hero := Node3D.new()
var enemies := []
var effects = self
var beach_crew = preload("res://beach_crew.gd").new()
var shield := 0.0
var strikes := []
var alerts := []
var cues := []
var failed := false

func check(ok, rule):
	if not ok:
		failed = true
		push_error(rule)

func sound(cue): cues.append(cue)
func spray(_pos, _tint, _count): pass
func call_wave(_at): pass
func alert(at, _yaw): alerts.append(at)
func ground(_point): return 0.0
func open_lane(_start, end): return end.z < 6.0
func strike_granny(kind, _direction): strikes.append(kind)

func _initialize():
	call_deferred("run")

func put(kind, pos):
	var e = {kind=kind,node=art.actor(root,kind),phase=0.0,rising=0.0,hit=0.0,chill=0.0,
		rally=0.0,repath=0.0}
	e.node.position = pos
	crew.setup(self,e)
	enemies.append(e)
	return e

func tick(e, frames):
	for frame in frames:
		crew.step(self,e,hero.position-e.node.position,1.0/60)

func run():
	root.add_child(hero)
	for kind in COSTUMES:
		var label = COSTUMES[kind][0]
		check(kind < art.CAST.size(), "Missing actor: "+label)
		check(kind <= mix.VOICES.size() and mix.VOICES[kind-1].get_length() > 0.5,
			"Missing voice: "+label)
	check(ResourceLoader.exists("res://mall_crew.gd"), "Missing mall actions")
	if failed:
		quit(1)
		return
	crew = load("res://mall_crew.gd").new()
	for kind in COSTUMES:
		var actor = put(kind,Vector3.ZERO).node
		var body = actor.get_node("Body")
		var detail = body.get_node_or_null(COSTUMES[kind][1])
		check(body.scene_file_path == "res://models/cast/%s.glb" % COSTUMES[kind][0],
			"Mall cast slot")
		check(detail and detail.mesh.surface_get_material(0).vertex_color_use_as_albedo,
			"Painted costume: "+COSTUMES[kind][0])
		art.pose(actor,PI/2,1,0,1)
		check(body.get_node("Chest/Head/Jaw").rotation.x > 0.1, "Animated jaw")

	var guard = enemies[0]
	var shopper = enemies[1]
	var mascot = enemies[2]
	var distant = put(GUARD,Vector3.RIGHT*10)
	hero.position = Vector3(0,0,5)
	tick(guard,15)
	check(shopper.rally > 0 and guard.rally == 0 and mascot.rally == 0 and distant.rally == 0
		and alerts == [shopper.node.position], "Patrol whistle speeds nearby allies once, never bosses")

	tick(shopper,20)
	check(shopper.node.position == Vector3.ZERO
		and shopper.node.get_node("Body/Chest/SleeveL").rotation.x < -0.3,
		"Shopper raises bags before the rush")
	hero.position.x = 2
	tick(shopper,70)
	check(shopper.node.position.x == 0 and shopper.node.position.z > 5 and shopper.node.position.z < 6
		and strikes.is_empty(), "A sidestep evades the rush and walls halt it")
	hero.position.x = 0
	tick(put(SHOPPER,Vector3.ZERO),80)
	check(strikes == [SHOPPER], "Staying in the lane takes one hit")
	strikes.clear()

	hero.position = Vector3(0,0,2)
	tick(mascot,34)
	check(mascot.mark.visible and mascot.node.get_node("Body").position.y > 0 and strikes.is_empty(),
		"Mascot jumps within a warning ring")
	hero.position.z = 5
	tick(mascot,50)
	check(not mascot.mark.visible and strikes.is_empty(), "Exit the ring to dodge the stomp")
	hero.position.z = 2
	tick(mascot,310)
	check(strikes == [MASCOT] and cues.has("rumble"), "Staying inside takes one hit on landing")
	shield = 1.0
	tick(mascot,310)
	check(strikes == [MASCOT], "Protection blocks the next stomp")
	print("Mall crew: ", "FAILED" if failed else "OK")
	quit(1 if failed else 0)
