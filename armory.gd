extends RefCounted

# IDs are stable and one-based, matching the painted props in Cast.PROPS.
const GEAR_COLUMNS = 3
const MELON = 8
const FIZZ = 9
const GEAR = {
	1: {title="Preserver", cost=0, interval=0.19, tint="ffba45", effect="Classic", detail="Steady single shots. No frills."},
	2: {title="Sherbet", cost=150, interval=0.21, tint="70efff", effect="Frost", detail="Chills zombies for 2 seconds."},
	3: {title="Honeycomb", cost=200, interval=0.38, tint="ffdb58", effect="Triple", detail="Three shots in a wide fan."},
	4: {title="Blueberry Blitz", cost=300, interval=0.105, tint="ac8aff", effect="Rapid", detail="A stream of blueberry bolts."},
	5: {title="Pepper Pop", cost=450, interval=0.48, tint="ff5135", effect="Splash", detail="Blasts a cluster on impact.", radius=2.3, power=2},
	6: {title="Lime Zest", cost=550, interval=0.23, tint="b6ff48", effect="Pierce", detail="Slices through a whole line."},
	7: {title="Cherry Chainsaw", cost=175, interval=0.14, tint="ff5574", effect="Melee", detail="Hold to sweep nearby zombies.", reach=2.1},
	MELON: {title="Melon Bomb", cost=200, interval=0.85, tint="a5ff4d", effect="Grenade", detail="Bounces once, then bursts.", radius=3.6, power=3},
	FIZZ: {title="Fizz Rocket", cost=500, interval=1.05, tint="46eaff", effect="Rocket launcher", detail="Explodes on contact or at range.", radius=3.2, power=4},
}

# One charge pays for a whole attack, including a triple volley or saw sweep.
const PACK = {1:60, 2:48, 3:24, 4:90, 5:18, 6:36, 7:72, MELON:10, FIZZ:8}
const PACK_COST = 30

const PRICES = [150,300,500]
const FINISHES = [
	{title="Mint", tint="48f4cf", cost=150},
	{title="Grape", tint="d396ff", cost=300},
	{title="Gold", tint="ffca42", cost=500},
]
const SPEED_STEP = 10
const PERKS = {
	"heart": {title="Iron Heart", tint="ff657b", detail="Maximum health", base=100, step=15, unit=" HP"},
	"shoes": {title="Quick Feet", tint="62dfff", detail="Street speed bonus", step=8, unit="%"},
	"regen": {title="Radioactive", tint="9cf567", detail="Health every 5 seconds", step=1, unit=" HP"},
	"cash": {title="Penny Pincher", tint="ffcc40", detail="Cash bonus per bundle", step=20, unit="%"},
	"jam": {title="Quick Jam", tint="ff83d2", detail="Jam Burst cooldown", base=6.0, step=-0.5, unit="s"},
	"magnet": {title="Magnet", tint="bb9aff", detail="Pickup radius", base=0.94, step=0.35, unit=" m"},
}

var companions = preload("res://companion_roster.gd").new()
var ranks := {}
var gear_tiers := {}
var cash := 200
var queued_drink := -1
var owned := [1]
var slots := [1]
var active := 0
var save_path := ""
var save_error := false
var stock := {}

func starter_ammo(id: int) -> int:
	return PACK[id]*2

func capacity(id: int) -> int:
	return PACK[id]*(6+tier(id))

func tier(id: int) -> int:
	return gear_tiers.get(id,0)

func interval(id: int) -> float:
	return GEAR[id].interval / (1.0 + tier(id)*SPEED_STEP/100.0)

func buy_upgrade(id: int) -> bool:
	var current_tier = tier(id)
	if id not in owned or not GEAR.has(id) or current_tier >= FINISHES.size():
		return false
	var price = FINISHES[current_tier].cost
	if cash < price:
		return false
	cash -= price
	gear_tiers[id] = current_tier+1
	save()
	return true

func ammo_left(id: int) -> int:
	return stock.get(id,starter_ammo(id)) if id in owned else 0

func spend_charge() -> bool:
	var id = current()
	var count = ammo_left(id)
	if count <= 0:
		return false
	stock[id] = count-1
	return true

func refill_size(id: int) -> int:
	if id not in owned:
		return 0
	return mini(PACK[id],capacity(id)-ammo_left(id))

func refill(id: int) -> int:
	var amount = refill_size(id)
	if amount > 0:
		stock[id] = ammo_left(id)+amount
	return amount

func refill_cost(id: int) -> int:
	if id not in owned:
		return 0
	return ceili(float(PACK_COST*refill_size(id))/PACK[id])

func buy_ammo(id: int) -> bool:
	var price = refill_cost(id)
	if price == 0 or price > cash:
		return false
	refill(id)
	cash -= price
	save()
	return true

func rank(id: String) -> int:
	return ranks.get(id,0)

func perk_value(id: String, level := -1):
	var perk = PERKS[id]
	return perk.get("base",0) + (rank(id) if level < 0 else level)*perk.step

func buy_perk(id: String) -> bool:
	var level = rank(id)
	if not PERKS.has(id) or level >= PRICES.size() or cash < PRICES[level]:
		return false
	cash -= PRICES[level]
	ranks[id] = level+1
	save()
	return true

func current() -> int:
	return slots[active]

func switch_to(slot: int) -> bool:
	if slot < 0 or slot >= slots.size():
		return false
	active = slot
	return true

func choose(id: int) -> bool:
	if not GEAR.has(id):
		return false
	if id not in owned:
		if cash < GEAR[id].cost:
			return false
		cash -= GEAR[id].cost
		owned.append(id)
	if id in slots:
		active = slots.find(id)
	elif slots.size() < 4:
		active = slots.size()
		slots.append(id)
	else:
		slots[active] = id
	save()
	return true

func open(path: String):
	queued_drink = -1
	var file := ConfigFile.new()
	var result = file.load(path)
	save_error = result not in [OK,ERR_FILE_NOT_FOUND]
	# Don't overwrite a save we couldn't read.
	save_path = "" if save_error else path
	if result != OK:
		return
	companions.restore(file)
	ranks.clear()
	var upgrades = file.get_value("shop","perks",{})
	if upgrades is Dictionary:
		for id in PERKS:
			if upgrades.get(id) is int:
				ranks[id] = clampi(upgrades[id],0,PRICES.size())
	var balance = file.get_value("shop", "cash", 200)
	if balance is int:
		cash = maxi(0, balance)
	var drink = file.get_value("shop", "drink", -1)
	if drink is int:
		queued_drink = drink
	owned = [1]
	var items = file.get_value("shop", "owned", [])
	if items is Array:
		for id in items:
			if id is int and GEAR.has(id) and id not in owned:
				owned.append(id)
	# Restore capacity before clamping stock, including ammo above the old limit.
	gear_tiers.clear()
	stock.clear()
	for id in owned:
		var level = file.get_value("upgrades",str(id),0)
		if level is int and level > 0 and level <= FINISHES.size():
			gear_tiers[id] = level
		var count = file.get_value("ammo",str(id),starter_ammo(id))
		if count is int:
			stock[id] = clampi(count,0,capacity(id))
	slots = []
	var equipped = file.get_value("shop", "slots", [])
	if equipped is Array:
		for id in equipped:
			if id is int and id in owned and id not in slots and slots.size() < 4:
				slots.append(id)
	if slots.is_empty():
		slots.append(1)
	var selected = file.get_value("shop", "active", 0)
	active = 0
	if selected is int:
		switch_to(selected)

func save():
	if save_path.is_empty():
		return
	var file := ConfigFile.new()
	companions.store(file)
	file.set_value("shop", "cash", cash)
	if queued_drink >= 0:
		file.set_value("shop", "drink", queued_drink)
	file.set_value("shop", "owned", owned)
	file.set_value("shop", "slots", slots)
	file.set_value("shop", "active", active)
	for id in owned:
		file.set_value("ammo",str(id),ammo_left(id))
		if tier(id) > 0:
			file.set_value("upgrades",str(id),tier(id))
	if not ranks.is_empty():
		file.set_value("shop", "perks", ranks)
	save_error = file.save(save_path) != OK
