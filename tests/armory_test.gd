extends SceneTree

var failed := false

func check(ok, rule):
	if not ok:
		failed = true
		push_error(rule)

func _initialize():
	var catalog = load("res://armory.gd")
	if not catalog:
		quit(1)
		return
	var shop = catalog.new()
	var path = "user://armory-test-%d.cfg" % OS.get_process_id()
	shop.open(path)
	check(shop.cash == 200 and shop.current() == 1, "New player can afford a first upgrade")
	check(not shop.choose(6) and shop.cash == 200 and shop.current() == 1, "Insufficient funds leave loadout untouched")
	check(shop.choose(2) and shop.cash == 50 and shop.current() == 2, "Buy and equip")
	check(shop.choose(2) and shop.cash == 50 and shop.slots == [1,2], "Never charge twice or duplicate")
	var next = catalog.new()
	next.open(path)
	check(next.cash == 50 and next.current() == 2 and next.slots == [1,2], "Reload credits, gear and selection")
	next.cash += 2000
	for id in [3,4,5,6]:
		check(next.choose(id), "Can buy each item")
	check(next.slots == [1,2,3,6] and next.current() == 6, "Replace active when full")
	next.switch_to(0)
	var balance = next.cash
	check(next.choose(4) and next.slots == [4,2,3,6] and next.cash == balance, "Stored gear can be re-equipped for free")
	shop.open(path)
	check(shop.slots == next.slots and shop.owned == next.owned and shop.current() == 4, "Persist full loadout")
	var file = FileAccess.open(path,FileAccess.WRITE)
	file.store_string("[shop]\ncash=")
	file.close()
	var digest = FileAccess.get_sha256(path)
	var damaged = catalog.new()
	damaged.open(path)
	check(damaged.save_error and damaged.cash == 200 and damaged.owned == [1], "Report an unreadable save and play on with defaults")
	damaged.choose(2)
	damaged.save()
	check(damaged.save_error and FileAccess.get_sha256(path) == digest, "Never overwrite an unreadable save")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	damaged.open(path)
	damaged.save()
	check(not damaged.save_error and FileAccess.file_exists(path), "A missing save is a new player, not an error")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	quit(1 if failed else 0)
