extends RefCounted

const LEVEL_XP = 500
const LEVEL_CASH = 100
const Records = preload("res://career_records.gd")
const BADGES = [
	{title="Get off my lawn", hint="Defeat 25 zombies", stat="kills", goal=25},
	{title="Big game", hint="Defeat a boss", stat="bosses", goal=1},
	{title="Good neighbor", hint="Finish 5 missions", stat="missions", goal=5},
	{title="Home sweet home", hint="Win a district", stat="wins", goal=1},
	{title="Night shift", hint="Clear 10 Endless waves in a run", stat="endless", goal=10},
	{title="Seasoned pro", hint="Clear 50 waves", stat="waves", goal=50},
	{title="Crowd control", hint="Defeat 500 zombies", stat="kills", goal=500},
	{title="Queen of town", hint="Earn 12 district stars", stat="stars", goal=12},
]

var stats = {xp=0, kills=0, bosses=0, waves=0, missions=0, wins=0, endless=0, daily_day=0}
var stars := [0,0,0,0,0,0,0,0]
var records := Records.new()
var run_xp := 0
var run_cash := 0
var run_stars := 0
var run_badges := []
var notices := []
var notice_time := 0.0
var save_error := false
var save_path := ""
var _earned := {}

func open(path):
	var file := ConfigFile.new()
	save_path = ""
	var result = file.load(path)
	save_error = result not in [OK,ERR_FILE_NOT_FOUND]
	if save_error:
		return
	# Don't apply a partial profile or overwrite an unreadable save.
	var loaded = stats.duplicate()
	var ratings = stars.duplicate()
	for key in stats:
		var value = file.get_value("career",key,0)
		if value is not int or value < 0:
			save_error = true
			return
		loaded[key] = value
	for i in stars.size():
		var count = file.get_value("stars",str(i),0)
		if count is not int or count < 0 or count > 3:
			save_error = true
			return
		ratings[i] = count
	var history = Records.new()
	if not history.read(file):
		save_error = true
		return
	records = history
	stats = loaded
	stars = ratings
	save_path = path
	begin()
	_earned.clear()
	_unlock(false)

func save():
	if save_path.is_empty():
		return
	var file := ConfigFile.new()
	for key in stats:
		file.set_value("career",key,stats[key])
	for i in stars.size():
		file.set_value("stars",str(i),stars[i])
	records.write(file)
	save_error = file.save(save_path) != OK

func completion(district: int, waves: int) -> int:
	if stars[district] > 0:
		return 100
	return mini(100,roundi(100.0*records.cleared.get(district,0)/waves))

func level():
	return 1 + floori(float(stats.xp)/LEVEL_XP)

func value(badge):
	if badge.stat == "stars":
		return stars.reduce(func(a,b): return a+b,0)
	return stats[badge.stat]

func earned():
	return _earned.size()

func begin():
	records.begin()
	run_xp = 0
	run_cash = 0
	run_stars = 0
	run_badges.clear()
	notices.clear()
	notice_time = 0.0

func _unlock(announce):
	for badge in BADGES:
		if badge.title in _earned or value(badge) < badge.goal:
			continue
		_earned[badge.title] = true
		if announce:
			run_badges.append(badge.title)
			notices.append({heading="ACHIEVEMENT", text=badge.title})

func _award(game, amount):
	var previous = level()
	stats.xp += amount
	run_xp += amount
	if level() > previous:
		game.armory.cash += LEVEL_CASH
		run_cash += LEVEL_CASH
		notices.append({heading="LEVEL UP!", text="Level %d   +$%d" % [level(),LEVEL_CASH]})
	_unlock(true)

func defeat(game, boss, kind := 0):
	records.defeat(kind)
	stats.kills += 1
	if boss:
		stats.bosses += 1
	_award(game,50 if boss else 5)

func mission_done(game,bonus_xp := 0):
	stats.missions += 1
	_award(game,50+bonus_xp)

func wave_done(game, victory := false):
	stats.waves += 1
	if game.endless.active:
		stats.endless = maxi(stats.endless,game.wave)
	elif victory:
		stats.wins += 1
		run_stars = 1 + int(game.mission.any_completed()) + int(game.health*2 >= game.max_health)
		stars[game.level] = maxi(stars[game.level],run_stars)
	_award(game,75 if victory else 25)

func tick(dt):
	records.tick(dt)
	if notices.is_empty():
		return
	notice_time += dt
	if notice_time >= 3:
		notices.pop_front()
		notice_time = 0.0
