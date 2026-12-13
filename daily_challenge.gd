extends RefCounted

const BONUS = 250

func today(unix_seconds := Time.get_unix_time_from_system()) -> int:
	return floori(unix_seconds/86400.0)

func target(day: int, count: int) -> int:
	return posmod(day,count)

func claimed(career, day: int) -> bool:
	return day <= career.stats.daily_day

func claim(game, choice: int, day: int, count: int) -> bool:
	var career = game.career
	if game.endless.active or career.save_error or choice != target(day,count) or claimed(career,day):
		return false
	career.stats.daily_day = day
	game.armory.cash += BONUS
	career.run_cash += BONUS
	career.notices.append({heading="DAILY CHALLENGE", text="Bonus   +$%d" % BONUS})
	game.checkpoint()
	return true
