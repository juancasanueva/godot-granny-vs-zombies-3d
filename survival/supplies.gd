extends RefCounted

const RESTORES = {
	"Apple":["hunger",25], "Sandwich":["hunger",45], "Canned food":["hunger",60],
	"Chocolate":["hunger",20], "Water bottle":["thirst",40], "Juice":["thirst",35],
	"Soda":["thirst",25], "Bandage":["health",20], "First aid kit":["health",60],
	"Medicine":["health",35], "Battery":["charge",100],
}
const DISTRACTIONS = ["Stone","Bottle","Alarm clock","Radio"]
const PROTECTED = ["Map","Shop key","Portable radio","Radio battery"]
const UPGRADES = {"School Backpack":9, "Hiking Backpack":12, "Expedition Backpack":15}
const EFFECTS = {
	"Apple":"+25 hunger", "Sandwich":"+45 hunger", "Canned food":"+60 hunger",
	"Chocolate":"+20 hunger", "Water bottle":"+40 thirst", "Juice":"+35 thirst",
	"Soda":"+25 thirst", "Bandage":"+20 health", "First aid kit":"+60 health",
	"Medicine":"+35 health", "Battery":"Recharge flashlight", "Flashlight":"Toggle beam",
	"Map":"Town map", "Shop key":"Unlock shop", "Lockpick":"Open a locked door",
	"Portable radio":"Call with radio battery", "Radio battery":"Powers portable radio",
	"Stone":"Throw · 9 m", "Bottle":"Throw · 20 m", "Alarm clock":"Rings in 5 s",
	"Radio":"Plays for up to 30 s", "School Backpack":"9 slots", "Hiking Backpack":"12 slots",
	"Expedition Backpack":"15 slots",
}
const STOCK = {
	"home":["Map","Flashlight","Water bottle","Apple","Bottle"],
	"shop":["Juice","Canned food","Bottle","Alarm clock"],
	"farm":["Shop key","Apple","Water bottle","Stone"],
	"gas":["Soda","Battery","Chocolate"],
	"school":["School Backpack","Sandwich","Battery"],
	"police_cache":["Medicine","Radio"],
	"tower_cache":["Battery","Lockpick"],
	"downtown":["Alarm clock","Lockpick","Bandage"],
	"mall":["School Backpack","Canned food","Juice"],
	"cemetery":["Stone","Bottle"],
	"forest":["Apple","Stone"],
	"hospital":["Bandage","First aid kit","Medicine"],
}
const EXTRAS = ["Water bottle","Juice","Sandwich","Bandage","Chocolate","Bottle","Battery"]

func setup(s, town):
	s.merge({
		health=100.0, hunger=100.0, thirst=100.0, stamina=100.0, exhausted=false,
		charge=100.0, lit=false, slots=6, bag_name="Granny's Handbag",
		bag={}, stash={}, quick=["",""], loot={}, drops={}, gear={}, collected=0,
		power=false, contact=false, countdown=-1.0, won=false, drop_id=0, radio_charge=30.0,
	},true)
	var rng = RandomNumberGenerator.new()
	rng.seed = s.run_seed
	for id in town.sites:
		if town.sites[id].kind == "container":
			s.loot[id] = STOCK.get(id,[]).duplicate()
			if not s.hard and id != "home":
				s.loot[id].append(EXTRAS[rng.randi_range(0,EXTRAS.size()-1)])
	# Non-overlapping pools keep both parts outside the locked shop.
	s.loot[["gas","school","farm"][rng.randi_range(0,2)]].append("Radio battery")
	s.loot[["downtown","cemetery","forest"][rng.randi_range(0,2)]].append("Portable radio")
	if rng.randf() < 0.6:
		s.loot.forest.append("Hiking Backpack")
	if rng.randf() < 0.2:
		s.loot.mall.append("Expedition Backpack")

func step(s, dt:float):
	if s.won or s.health <= 0 or dt <= 0:
		return
	# Only charge damage for the portion of a tick spent without food or water.
	var hungry = maxf(0,dt - s.hunger * 4)
	var thirsty = maxf(0,dt - s.thirst * 3)
	s.hunger = maxf(0,s.hunger - dt / 4)
	s.thirst = maxf(0,s.thirst - dt / 3)
	s.health = maxf(0,s.health - hungry - thirsty)
	if s.running and not s.exhausted:
		s.stamina = maxf(0,s.stamina - dt * 12.5)
		if s.stamina == 0:
			s.exhausted = true
			s.running = false
	else:
		s.stamina = minf(100,s.stamina + dt * (30 if s.refuge != "" else 10))
		if s.stamina >= 20:
			s.exhausted = false
	if s.lit:
		s.charge = maxf(0,s.charge - dt * 0.8)
		s.lit = s.charge > 0
	if s.countdown > 0:
		s.countdown = maxf(0,s.countdown - dt)
	for id in s.drops:
		var placed = s.drops[id]
		if placed.playing:
			_play(s,placed,dt)

func _pack(s, item:String) -> bool:
	if not s.bag.has(item) and s.bag.size() >= s.slots:
		return false
	s.bag[item] = s.bag.get(item,0) + 1
	return true

func take(s, id:String, index:int, direct := false) -> String:
	var dropped = s.drops.has(id)
	var items = s.drops[id].items if dropped else s.loot.get(id,[])
	if index < 0 or index >= items.size():
		return "Nothing here."
	var item = items[index]
	if direct:
		if not _consume(s,item):
			return "Cannot use that now."
	elif item in PROTECTED:
		s.gear[item] = true
	elif item in UPGRADES:
		if s.slots >= UPGRADES[item]:
			return "Your bag is already as large or larger."
		s.slots = UPGRADES[item]
		s.bag_name = item
	elif not _pack(s,item):
		if dropped and s.drops[id].playing:
			s.drops[id].playing = false
			return "Switched off. Free a slot to pick up."
		return "Bag full. Use a supply here or drop something."
	items.remove_at(index)
	if not dropped:
		s.collected += 1
	elif items.is_empty():
		s.drops.erase(id)
	return ("Used " if direct else "Took ") + item

func _consume(s, item:String) -> bool:
	if not RESTORES.has(item) or s.health <= 0:
		return false
	if item == "Battery" and not s.bag.has("Flashlight"):
		return false
	var effect = RESTORES[item]
	var meter = effect[0]
	if s[meter] >= 100:
		return false
	s[meter] = minf(100,s[meter] + effect[1])
	return true

func _remove(s, item:String):
	s.bag[item] -= 1
	if s.bag[item] == 0:
		s.bag.erase(item)
		for i in s.quick.size():
			if s.quick[i] == item:
				s.quick[i] = ""
		if item == "Flashlight":
			s.lit = false

func use_item(s, item:String) -> String:
	if not s.bag.has(item):
		return "Not in the bag."
	if item == "Flashlight":
		if s.charge <= 0:
			return "Find a battery."
		s.lit = not s.lit
		return "Flashlight on" if s.lit else "Flashlight off"
	if item != "Lockpick" and not _consume(s,item):
		return "Cannot use that now."
	_remove(s,item)
	return "Used " + item

func _place(s, item:String, p:Vector2, playing:bool):
	_remove(s,item)
	# Share one search target for a pile, but keep active timers independent.
	if not playing:
		for id in s.drops:
			var pile = s.drops[id]
			if not pile.playing and pile.p == p:
				pile.items.append(item)
				return
	s.drop_id += 1
	s.drops["drop_%d" % s.drop_id] = {
		p=p, items=[item], playing=playing, delay=5.0 if item == "Alarm clock" else 2.0
	}

func drop(s, item:String) -> String:
	if not s.bag.has(item):
		return "Not in the bag."
	_place(s,item,s.pos,false)
	return "Dropped " + item

func stash(s, item:String, withdraw:bool) -> String:
	if s.refuge == "":
		return "Find a safe house first."
	if withdraw:
		if not s.stash.has(item):
			return "Not in storage."
		if not _pack(s,item):
			return "Bag full."
		s.stash[item] -= 1
		if s.stash[item] == 0:
			s.stash.erase(item)
		return "Withdrew " + item
	if not s.bag.has(item):
		return "Not in the bag."
	_remove(s,item)
	s.stash[item] = s.stash.get(item,0) + 1
	return "Stored " + item

func distract(s, item:String, p:Vector2) -> String:
	if not s.bag.has(item) or not item in DISTRACTIONS:
		return "No distraction available."
	if item == "Alarm clock":
		_place(s,item,p,true)
		return "Alarm set for 5 seconds."
	if item == "Radio":
		if s.radio_charge <= 0:
			return "Radio out of power."
		_place(s,item,p,true)
		s.sounds.append({p=p, radius=18.0, kind=item})
		return "Playing. Pick up to stop."
	_remove(s,item)
	s.sounds.append({p=p, radius=20.0 if item == "Bottle" else 9.0, kind=item})
	return "Threw " + item

func _play(s, placed, dt:float):
	placed.delay -= dt
	if placed.items[0] == "Alarm clock":
		if placed.delay <= 0:
			s.sounds.append({p=placed.p, radius=25.0, kind="Alarm clock"})
			placed.playing = false
		return
	# One diversion radio per town; picking it up never resets its cell.
	s.radio_charge = maxf(0,s.radio_charge - dt)
	placed.playing = s.radio_charge > 0
	if placed.playing and placed.delay <= 0:
		s.sounds.append({p=placed.p, radius=18.0, kind="Radio"})
		placed.delay = 2.0

func rescue(s, kind:String) -> String:
	if s.health <= 0 or s.won:
		return ""
	match kind:
		"power":
			s.power = true
			return "Power restored. Use the tower console."
		"police", "tower", "portable":
			if s.contact:
				return "Call already received."
			if kind == "tower" and not s.power:
				return "Restore tower power first."
			if kind == "portable" and not (s.gear.has("Portable radio") and s.gear.has("Radio battery")):
				return "Find a portable radio and radio battery."
			s.contact = true
			return "Rescue: Signal us from the hospital rooftop."
		"beacon":
			if not s.contact:
				return "Make radio contact first. Try the police station."
			if s.countdown >= 0:
				return "Beacon already active."
			s.countdown = 90.0
			return "Hold out for 90 seconds."
		"board":
			if s.countdown != 0:
				return "Wait for the helicopter."
			s.won = true
			return "Aboard the rescue helicopter."
	return ""
