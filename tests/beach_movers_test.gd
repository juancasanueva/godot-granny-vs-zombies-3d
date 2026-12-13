extends SceneTree

var failed := false
var g
var map
var movers
const DT = 1.0/60

func _initialize():
	run.call_deferred()

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func tick(frames):
	for frame in frames:
		map.traffic.step(g,DT,Vector3.ZERO)

func push(item,dir,reach):
	g.hero.position = item.root.position-dir*reach
	map.traffic.step(g,DT,dir*0.08)

func barricade(bed):
	var start = bed.rect.get_center()
	var old = bed.rect
	var dir = Vector3.LEFT
	for i in 12:
		push(bed,dir,old.size.x/2+0.02)
	var mid = bed.rect.get_center()
	check(mid.x<start.x-0.5 and not map.obstacles.has(old) and map.obstacles.has(bed.rect),
		"Walking pushes the entire barricade")
	check(map.grid.is_point_solid(map._cell_projection(mid+Vector2.LEFT*.6)) and
		not map.grid.is_point_solid(map._cell_projection(start+Vector2.RIGHT*.6)),
		"Navigation loses old cells and gains the new footprint")
	g.add_enemy(bed.root.position+dir*(old.size.x/2+0.01),1)
	push(bed,dir,old.size.x/2+0.02)
	check(bed.rect.get_center()==mid,"Cannot trap an enemy in the moving barrier")
	g.clear_round()
	var at = bed.root.position+Vector3.UP
	var hit = map.traffic.first_hit(at+Vector3.RIGHT,at)
	check(hit and hit.gate==bed,"A shot at the relocated lounger reaches it")
	if hit:
		map.traffic.hit(g,hit.gate,2)
	check(not bed.root.visible and not map.grid.is_point_solid(map._cell_projection(mid)) and
		not map.traffic.first_hit(at+Vector3.RIGHT,at),"Destroying a lounger frees collision, navigation and shots")

func wind(umbrella):
	g.weather.intensity = 0.0
	push(umbrella,Vector3.BACK,0.7)
	tick(65)
	var rest = umbrella.root.position
	var pose = umbrella.model.basis
	check(absf(pose.y.y)<0.7,"Contact tips the umbrella over")
	tick(20)
	check(umbrella.root.position==rest,"A fallen umbrella settles in calm weather")
	g.weather.intensity = 1.0
	tick(50)
	check(umbrella.root.position.distance_to(rest)>1 and not pose.is_equal_approx(umbrella.model.basis),
		"A gust rolls a downed umbrella away")
	g.weather.intensity = 0.0

func crowd(item,dir):
	for distance in [2.4,4.0]:
		g.add_enemy(item.home+dir*distance,1)
		g.enemies.back().rising = 0.0
	push(item,dir,0.85)
	var downhill = false
	for i in 58:
		var pos = item.root.position
		var speed = item.speed.length()
		tick(1)
		if item.root.position.y<pos.y and item.speed.length()>speed:
			downhill = true
	check((item.root.position-item.home).dot(dir)>3.5,"Keeps moving after a push: "+item.mover)
	if item.mover=="IceCart":
		check(downhill and item.root.position.y==0,"Cart accelerates down a real curb onto the road")
	check(g.enemies.all(func(e): return e.get("stun",0)>0 and e.get("knockdown",false)),
		"One pass knocks down several zombies: "+item.mover)
	g.clear_round()

func tide(bird):
	push(bird,Vector3.RIGHT,0.85)
	tick(8)
	check(bird.model.position.y>.1 and bird.root.position.x>bird.home.x,"Inflatable bounces on impact")
	tick(100)
	var dry = bird.root.position
	map.beach.advance(g,map.beach.LOW-map.beach.elapsed)
	tick(42)
	var pos = bird.root.position
	check(map.beach.high and pos.y>dry.y and map.beach.channels.front().has_point(Vector2(pos.x,pos.z)),
		"The rising tide lifts the flamingo instead of ejecting it")
	check(absf(pos.x-dry.x)>.25,"Current carries the floating ring across the channel")
	map.beach.advance(g,map.beach.LOW+map.beach.HIGH-map.beach.elapsed)
	check(not map.beach.high and is_equal_approx(bird.root.position.y,g.ground(bird.root.position)),"Ebb strands it back on the ground")

func luggage(bag):
	var defeats = g.loot.defeats
	push(bag,Vector3.BACK,0.7)
	tick(34)
	map.traffic.blast(g,bag.root.position,0.75)
	check(absf(bag.model.basis.y.y)<.1 and g.loot.items.size()==2 and
		g.loot.defeats==defeats,"A suitcase spills once without counting as a defeat")

func run():
	g = load("res://street.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	g.armory.save_path = ""
	g.career.save_path = ""
	g.endless.save_path = ""
	g.level = g.District.BEACH
	g.start()
	g.clear_round()
	map = g.district
	movers = map.beach.get("movers")
	var kinds = {}
	if movers:
		for item in movers.items:
			if not kinds.has(item.mover):
				kinds[item.mover] = item
			if item.mover!="Lounger":
				check(map.constrain(item.home).is_equal_approx(item.home*Vector3(1,0,1)),
					"Clear initial placement for "+item.mover+" at "+str(item.home))
	for kind in ["Lounger","Umbrella","Surfboard","Flamingo","IceCart","Suitcase"]:
		check(kinds.has(kind),"Playable beach prop: "+kind)
	if not failed:
		for lounger in movers.items.filter(func(i): return i.mover=="Lounger"):
			push(lounger,Vector3.FORWARD,1.32)
			check(lounger.root.position.z<lounger.home.z,"Every lounger can move from spawn")
			movers.reset(map)
		barricade(kinds.Lounger)
		wind(kinds.Umbrella)
		crowd(kinds.Surfboard,Vector3.RIGHT)
		crowd(kinds.IceCart,Vector3.BACK)
		tide(kinds.Flamingo)
		luggage(kinds.Suitcase)
		g.start()
		check(movers.items.all(func(i): return i.root.visible and i.root.position==i.home and i.speed.is_zero_approx())
			and g.loot.items.is_empty(),"Replay restores props, motion and pickups")
		var bed = kinds.Lounger
		check(map.obstacles.count(bed.rect)==1,"Restore the destroyed barrier once")
		map.traffic.blast(g,bed.home,1.0)
		check(not bed.root.visible and not map.obstacles.has(bed.rect),"Explosions destroy loungers too")
	g.free()
	await create_timer(.2).timeout
	print("Beach movers: ", "FAILED" if failed else "OK")
	quit(int(failed))
