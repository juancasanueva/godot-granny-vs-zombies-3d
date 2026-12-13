extends RefCounted

# Keys are stable cast, gear and district IDs, not their display order.
var defeated := {}
var attacks := {}
var cleared := {}
var scores := {}
var playtime := 0.0
var longest := 0.0
var best_kills := 0
var run_time := 0.0
var run_kills := 0

func begin():
	run_time = 0.0
	run_kills = 0

func tick(dt: float):
	playtime += dt
	run_time += dt
	longest = maxf(longest,run_time)

func defeat(kind: int):
	if kind > 0:
		defeated[kind] = defeated.get(kind,0)+1
	run_kills += 1
	best_kills = maxi(best_kills,run_kills)

func attack(gear: int):
	attacks[gear] = attacks.get(gear,0)+1

func favorite() -> int:
	# A tie goes to the first equipment ID, even after reloading the file.
	var top := 0
	for id in preload("res://armory.gd").GEAR:
		if attacks.get(id,0) > attacks.get(top,0):
			top = id
	return top

func best_score(endless) -> int:
	var best := 0
	for score in scores.values():
		best = maxi(best,score)
	for district in preload("res://district.gd").LEVELS.size():
		best = maxi(best,endless.best_score(district))
	return best

func clear_wave(district: int, wave: int):
	cleared[district] = maxi(cleared.get(district,0),wave)

func campaign_checkpoint(district: int, score: int):
	scores[district] = maxi(scores.get(district,0),score)

func read(file: ConfigFile) -> bool:
	# All fields are optional for older profiles. Validate a fresh instance
	# before replacing the live career or granting write access to this file.
	for key in ["defeated","attacks","cleared","scores"]:
		var counts = file.get_value("records",key,{})
		if counts is not Dictionary:
			return false
		for id in counts:
			if id is not int or id < 0 or counts[id] is not int or counts[id] < 0:
				return false
			if id == 0 and key in ["defeated","attacks"]:
				return false
		set(key,counts)
	var total = file.get_value("records","play_ms",0)
	var survival = file.get_value("records","longest_ms",0)
	var kills = file.get_value("records","best_kills",0)
	if total is not int or survival is not int or kills is not int:
		return false
	if total < 0 or survival < 0 or survival > total or kills < 0:
		return false
	playtime = total / 1000.0
	longest = survival / 1000.0
	best_kills = kills
	return true

func write(file: ConfigFile):
	for key in ["defeated","attacks","cleared","scores","best_kills"]:
		file.set_value("records",key,get(key))
	file.set_value("records","play_ms",roundi(playtime*1000))
	file.set_value("records","longest_ms",roundi(longest*1000))
