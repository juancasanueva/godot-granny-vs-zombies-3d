extends SceneTree

class Wallet:
	var cash := 0
	var queued_drink := -1
	var saves := []

	func save():
		saves.append([cash, queued_drink])

var failed := false

func check(ok, rule):
	if not ok:
		failed = true
		push_error(rule)

func effects(machine):
	return [machine.speed_factor(), machine.jam_factor(), machine.magnet_bonus()]

func _initialize():
	var catalog = load("res://vending.gd")
	if not catalog:
		quit(1)
		return
	var wallet := Wallet.new()
	var machine = catalog.new()
	var stand := Node3D.new()
	machine.build(stand, preload("res://shapes.gd").new())
	check(stand.get_child_count() > 0, "The vending machine has a physical display")
	stand.free()

	var normal = [1.0, 1.0, 0.0]
	var boosts = [[1.25, 1.0, 0.0], [1.0, 0.5, 0.0], [1.0, 1.0, 1.5]]
	check(machine.DRINKS.size() == boosts.size(), "Three flavors")
	wallet.queued_drink = 99
	machine.restore(wallet)
	check(machine.queued == -1, "Unknown flavors are not restored")
	check(not machine.buy(0, wallet), "An empty wallet cannot buy a drink")
	wallet.cash = 100
	check(not machine.buy(-1, wallet) and not machine.buy(3, wallet), "Reject invalid selections")
	check(wallet.saves.is_empty() and wallet.cash == 100, "Rejected purchases do not charge or save")

	for i in boosts.size():
		var drink = machine.DRINKS[i]
		wallet.saves.clear()
		var balance = wallet.cash - drink.cost
		check(machine.buy(i, wallet) and not machine.buy((i+1)%3, wallet), "Only one drink per run")
		machine.clear()
		check(machine.queued == i and wallet.saves == [[balance, i]], "Save the charge and drink together")
		machine = catalog.new()
		machine.restore(wallet)
		machine.tick(10)
		check(machine.queued == i and effects(machine) == normal, "No boost at the depot")
		machine.begin(wallet)
		check(machine.queued == -1 and wallet.saves == [[balance, i], [balance, -1]], "Launch consumes once")
		check(machine.active == i and machine.remaining == drink.duration, "Start a full timer")
		machine.tick(drink.duration - 0.25)
		check(machine.remaining == 0.25 and effects(machine) == boosts[i], "Apply only the purchased boost")
		machine.tick(1.0)
		check(machine.active == -1 and machine.remaining == 0 and effects(machine) == normal, "Expire cleanly")
		machine.begin(wallet)
		check(effects(machine) == normal and wallet.saves.size() == 2, "Do not repeat on a new run")
	wallet.cash = machine.DRINKS[0].cost
	check(machine.buy(0, wallet) and wallet.cash == 0, "Exact change")
	machine.begin(wallet)
	machine.clear()
	check(machine.remaining == 0 and effects(machine) == normal, "Ending a run forfeits unused time")
	print("Vending: ", "FAILED" if failed else "passed")
	quit(1 if failed else 0)
