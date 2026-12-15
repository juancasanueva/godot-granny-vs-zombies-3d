extends SceneTree

var supplies = preload("res://survival/supplies.gd").new()
var failed := false

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func fresh(hard := false, run_seed := 42) -> Dictionary:
	var s = {run_seed=run_seed, hard=hard, time=0.0, pos=Vector2.ZERO, running=false, refuge="", sounds=[]}
	var town = {start=Vector2.ZERO, sites={}}
	for id in ["home","shop","farm","gas","school","police_cache","tower_cache",
			"downtown","mall","cemetery","forest","hospital"]:
		town.sites[id] = {kind="container"}
	town.sites.beacon = {kind="beacon"}
	supplies.setup(s,town)
	return s

func escape():
	var s = fresh()
	check(s.slots == 6 and s.bag.is_empty() and s.quick == ["",""],"Start with an empty handbag")
	for item in ["Flashlight","Water bottle","Apple","Bottle","Map"]:
		supplies.take(s,"home",s.loot.home.find(item))
	check(s.gear.has("Map") and s.bag.size() == 4,"The map does not cost a slot")
	supplies.use_item(s,"Flashlight")
	s.running = true
	supplies.step(s,4.0)
	check(s.health == 100 and s.hunger < 100 and s.thirst < 100 and s.stamina < 100 and
		s.lit,"Sprint and needs still cost resources while the flashlight is on")
	supplies.distract(s,"Bottle",Vector2(5,-3))
	check(not s.bag.has("Bottle") and s.sounds.size() == 1 and s.sounds[0].p == Vector2(5,-3),
		"Bottles are consumed and attract listeners at the landing point")
	check(supplies.rescue(s,"beacon").contains("contact") and s.countdown == -1,
		"An early visit explains the missing call")
	supplies.rescue(s,"police")
	supplies.rescue(s,"beacon")
	check(s.contact and s.countdown == 90,"Police contact works without any equipment")
	supplies.step(s,60.0)
	supplies.rescue(s,"beacon")
	supplies.rescue(s,"board")
	check(s.countdown == 30 and not s.won,"Cannot restart a beacon or board before landing")
	supplies.step(s,30.5)
	check(s.countdown == 0 and not s.won,"Landing needs explicit boarding")
	var lost = s.duplicate(true)
	lost.health = 0
	supplies.rescue(lost,"board")
	check(not lost.won,"A death before boarding stays a loss")
	var result = supplies.rescue(s,"board")
	check(s.won and supplies.rescue(s,"board") != result,"Board exactly once")

func routes():
	var s = fresh()
	check(s.loot == fresh().loot and s.loot != fresh(false,85).loot,"Reproducible, varied supplies")
	var hard = fresh(true)
	check(not s.loot.has("beacon") and s.loot.farm.has("Shop key"),"Shop key is outside the lock")
	var locations = {}
	for id in s.loot:
		for item in s.loot[id]:
			locations[item] = id
			check(supplies.EFFECTS.has(item),"Missing item hint: " + item)
	check(s.loot.gas.size() > hard.loot.gas.size(),"Scarcer Hardcore supplies")
	for run in [s,hard]:
		for items in run.loot.values():
			check(not items.has("Battery"),"No spare flashlight batteries in Survival loot")
	# A flashlight from a depleted older run must still work.
	s.charge = 0.0
	s.bag = {"Flashlight":1,"Bandage":1,"Radio":1,"Stone":1,"Apple":1,"Bottle":1}
	var tower = s.duplicate(true)
	supplies.rescue(tower,"tower")
	check(not tower.contact,"The tower needs power")
	supplies.rescue(tower,"power")
	check(tower.power and not tower.contact,"Restoring power does not automatically transmit")
	supplies.rescue(tower,"tower")
	check(tower.contact,"The repaired tower needs no gear")
	for parts in [["Portable radio","Radio battery"],["Radio battery","Portable radio"]]:
		var run = s.duplicate(true)
		for item in parts:
			supplies.rescue(run,"portable")
			check(not run.contact,"Both parts are required")
			var id = locations.get(item,"shop")
			check(id != "shop","Portable route bypasses the lock")
			supplies.take(run,id,run.loot[id].find(item))
		check(not run.contact and run.bag == s.bag,"Neither part needs a slot or auto-transmits")
		supplies.use_item(run,"Flashlight")
		supplies.distract(run,"Radio",run.pos)
		check(run.lit and run.gear.has("Radio battery"),
			"A flat legacy flashlight works without spending rescue gear")
		supplies.rescue(run,"portable")
		check(run.contact,"Either order enables the portable route")

func inventory():
	var s = fresh()
	s.loot.home = ["Apple","Apple","Flashlight","Water bottle","Bandage","Bottle","Lockpick",
		"Soda","Map","School Backpack","Hiking Backpack","Expedition Backpack"]
	for i in 7:
		supplies.take(s,"home",0)
	check(s.bag.size() == s.slots and s.bag.Apple == 2,"Identical supplies stack")
	supplies.take(s,"home",0)
	check(s.loot.home[0] == "Soda" and s.collected == 7,"No item is lost on overflow")
	s.thirst = 30
	supplies.take(s,"home",0,true)
	supplies.take(s,"home",0)
	check(s.thirst > 30 and s.gear.has("Map") and not s.bag.has("Soda") and s.collected == 9,
		"Consume in place and take protected gear at capacity")
	var contents = s.bag.duplicate()
	supplies.drop(s,"Apple")
	supplies.drop(s,"Bottle")
	check(s.drops.size() == 1 and s.drops.values()[0].items == ["Apple","Bottle"],
		"Drops at the same spot can be searched without blocking each other")
	var pile = s.drops.keys()[0]
	supplies.take(s,pile,1)
	supplies.take(s,pile,0)
	check(s.bag == contents and s.drops.is_empty() and s.collected == 9,
		"A full bag can recover onto an existing stack without scoring twice")
	for slots in [9,12,15]:
		supplies.take(s,"home",0)
		check(s.slots == slots and s.bag == contents,"Upgrade preserves bag contents")
	s.quick = ["Apple","Flashlight"]
	s.hunger = 30
	supplies.use_item(s,"Apple")
	check(s.bag.Apple == 1 and s.quick[0] == "Apple" and s.hunger == 55,"Quick slot tracks remaining stack")
	supplies.use_item(s,"Flashlight")
	s.pos = Vector2(-4,7)
	supplies.drop(s,"Flashlight")
	supplies.drop(s,"Map")
	s.pos = Vector2.ZERO
	check(s.drops.size() == 1 and s.quick[1] == "" and not s.lit and s.gear.has("Map"),
		"Dropping clears the last quick binding and light but never drops gear")
	supplies.stash(s,"Apple",false)
	check(s.stash.is_empty(),"Storage requires refuge")
	s.refuge = "safe_0"
	supplies.stash(s,"Apple",false)
	var snapshot = s.duplicate(true)
	check(s.stash == {"Apple":1} and not s.bag.has("Apple") and s.quick[0] == "","Stash transfers one item")
	var id = s.drops.keys()[0]
	supplies.take(s,id,0)
	supplies.stash(s,"Apple",true)
	check(s.drops.is_empty() and s.stash.is_empty() and s.bag.Flashlight == 1 and s.bag.Apple == 1 and
		s.collected == snapshot.collected,"Moving supplies does not duplicate or score them")
	check(snapshot.drops[id].p == Vector2(-4,7) and snapshot.drops[id].items == ["Flashlight"] and
		snapshot.stash.Apple == 1 and not snapshot.bag.has("Apple") and not snapshot.bag.has("Flashlight") and
		snapshot.loot.home.is_empty(),"An independent snapshot holds exact supply ownership")

func needs():
	var s = fresh()
	s.running = true
	supplies.step(s,8)
	check(s.exhausted and not s.running and s.stamina == 0,"Exhaustion stops sprinting")
	supplies.step(s,2)
	check(not s.exhausted and s.stamina == 20,"Walking recovers stamina")
	s.bag.Flashlight = 1
	supplies.use_item(s,"Flashlight")
	supplies.step(s,290)
	check(s.lit and s.health == 100 and is_zero_approx(s.thirst),
		"The flashlight stays on past its former limit while thirst still depletes")
	supplies.use_item(s,"Flashlight")
	check(not s.lit,"The flashlight still switches off manually")
	supplies.use_item(s,"Flashlight")
	check(s.lit,"The flashlight can be switched on again without a refill")
	supplies.step(s,10)
	check(is_equal_approx(s.health,90) and s.thirst == 0,"Dehydration damages gradually")
	s.bag.Bandage = 1
	supplies.use_item(s,"Bandage")
	check(s.health == 100 and not s.bag.has("Bandage"),"Healing cannot exceed full health")

func diversions():
	var s = fresh()
	s.bag = {"Stone":1,"Alarm clock":1,"Radio":1}
	var p = Vector2(3,5)
	supplies.distract(s,"Stone",p)
	check(s.sounds.size() == 1 and s.sounds[0].radius < 20 and s.sounds[0].p == p,
		"Stone makes a smaller noise than a bottle")
	supplies.distract(s,"Alarm clock",p)
	supplies.step(s,3)
	check(s.sounds.size() == 1,"Clock leaves time to escape")
	supplies.take(s,s.drops.keys()[0],0)
	supplies.step(s,6)
	check(s.sounds.size() == 1 and s.drops.is_empty(),"Picking up the clock cancels the alarm")
	supplies.distract(s,"Alarm clock",p)
	supplies.step(s,5)
	check(s.sounds.size() == 2 and s.sounds.back().p == p,"Rearmed clock rings where placed")
	supplies.distract(s,"Radio",p)
	supplies.step(s,2)
	check(s.sounds.size() == 4 and s.sounds.back().p == p,"Radio repeats from the original location")
	supplies.take(s,s.drops.keys()[-1],0)
	var remaining = s.radio_charge
	supplies.step(s,5)
	check(s.sounds.size() == 4 and s.radio_charge == remaining,"Recovering radio stops sound and power drain")
	supplies.distract(s,"Radio",p)
	supplies.step(s,remaining)
	var total = s.sounds.size()
	supplies.step(s,5)
	check(s.radio_charge == 0 and total == s.sounds.size(),"Radio switches off at empty")

func _initialize():
	escape()
	routes()
	inventory()
	needs()
	diversions()
	print("Survival supplies: ", "FAILED" if failed else "OK")
	quit(int(failed))
