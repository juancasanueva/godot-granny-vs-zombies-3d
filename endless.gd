extends RefCounted

const LIVE_LIMIT = 22
const BOSS_INTERVAL = 5

var active := false
var rng := RandomNumberGenerator.new()
var previous_score := 0
var save_error := false
var records := ConfigFile.new()
var save_path := ""

func open(path: String):
	var result = records.load(path)
	save_error = result not in [OK,ERR_FILE_NOT_FOUND]
	# Don't overwrite a record file we couldn't read.
	save_path = "" if save_error else path

func record(level, key):
	var value = records.get_value(str(level),key,0)
	return maxi(0,value) if value is int else 0

func best_score(level):
	return record(level,"score")

func best_wave(level):
	return record(level,"wave")

func checkpoint(level, score, wave):
	if score <= best_score(level) and wave <= best_wave(level) and not save_error:
		return
	records.set_value(str(level),"score",maxi(score,best_score(level)))
	records.set_value(str(level),"wave",maxi(wave,best_wave(level)))
	if not save_path.is_empty():
		save_error = records.save(save_path) != OK

func begin(level):
	previous_score = best_score(level)
	rng.randomize()

func wave_size(wave, level):
	return 8 + 2*level + 2*(wave-1)

func boss_wave(wave):
	return wave % BOSS_INTERVAL == 0

func boss_index(wave, level, total):
	@warning_ignore("integer_division")
	return (level + wave/BOSS_INTERVAL - 1) % total

func batch_size(wave, live):
	var maximum = 1 if wave < 3 else (2 if wave < 7 else 3)
	return mini(maxi(0,LIVE_LIMIT-live),rng.randi_range(1,maximum))

func interval(wave, level):
	return maxf(0.42,(1.48 - wave*0.105)*(1.0 - level*0.1))

func pick(game):
	# A single lottery slot per wave keeps Golden rare even in long runs.
	if game.wave >= 3 and game.remaining == 4 and rng.randf() < 0.35:
		return game.GOLDEN
	var pool = [1,1,1,2]
	if game.wave >= 2:
		pool.append_array([game.SPITTER,game.EXPLODER,game.DOG,game.CLOWN])
	if game.wave >= 3:
		pool.append_array([3,game.ARMORED,game.DISCO,game.SCREAMER,game.BURROWER])
	if game.wave >= 4:
		pool.append_array([game.MEDIC,game.MIME])
	# Append newcomers after the original roster so existing indices stay stable.
	if game.wave >= 2:
		pool.append(game.SPIDER)
	if game.wave >= 3:
		pool.append_array([game.FIREFIGHTER,game.THIEF])
	if game.wave >= 4:
		pool.append_array([game.MAGICIAN,game.NECROMANCER])
	if game.level == game.District.BEACH:
		pool.append(game.SURFER)
		if game.wave >= 2:
			pool.append(game.LIFEGUARD)
	elif game.level == game.District.MALL:
		pool.append(game.SECURITY_GUARD)
		if game.wave >= 2:
			pool.append(game.SHOPAHOLIC)
	return pool[rng.randi_range(0,pool.size()-1)]
