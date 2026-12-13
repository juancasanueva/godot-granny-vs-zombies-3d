extends SceneTree

var failed := false

func _initialize():
	run.call_deferred()

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func run():
	var daily = preload("res://daily_challenge.gd").new()
	var day = 21000
	var midnight = day*86400
	check(daily.today(midnight-0.1) == day-1 and daily.today(midnight) == day,
		"The daily contract rolls over at midnight UTC")
	var game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	var count = game.mission.OFF
	var choice = daily.target(day,count)
	for i in count:
		check(daily.target(day+i,count) == (choice+i)%count,"Each contract features once per rotation")
	check(daily.target(day+count,count) == choice,"The rotation repeats without featuring Off")

	var folder = "user://test-daily-%d" % OS.get_process_id()
	if DirAccess.make_dir_absolute(folder) != OK:
		push_error("Expected a fresh isolated test profile")
		quit(1)
		return
	var legacy = ConfigFile.new()
	legacy.set_value("career","xp",125)
	legacy.set_value("career","daily_day",-1)
	legacy.save(folder+"/career.cfg")
	game.progress_store.open(game,folder)
	check(game.career.save_error and not daily.claim(game,choice,day,count) and not FileAccess.file_exists(folder+"/armory.cfg"),
		"An invalid claim record must not pay a repeatable wallet bonus")
	legacy.erase_section_key("career","daily_day")
	legacy.save(folder+"/career.cfg")
	game.progress_store.open(game,folder)
	var cash = game.armory.cash
	check(game.career.stats.xp == 125 and not daily.claimed(game.career,day),
		"An existing career starts with its XP and an unclaimed challenge")
	var other = daily.target(day+1,count)
	check(not daily.claim(game,other,day,count),"A different contract cannot collect the bonus")
	game.endless.active = true
	check(not daily.claim(game,choice,day,count),"Endless cannot claim a campaign bonus")
	game.endless.active = false
	check(game.armory.cash == cash and game.career.notices.is_empty(),"No payout or toast for ineligible runs")

	game.career.mission_done(game)
	check(daily.claim(game,choice,day,count),"The featured campaign contract claims the daily bonus")
	check(game.armory.cash == cash+250 and game.career.run_cash == 250,"The wallet and summary include the bonus")
	check(game.career.notices.size() == 1 and game.career.notices[0].text.contains("+$250"),
		"The daily bonus is announced once")
	game.progress_store.open(game,folder)
	check(daily.claimed(game.career,day) and game.career.stats.xp == 175 and game.armory.cash == cash+250,
		"Claim immediately saves the mission XP, claim and wallet")
	check(not daily.claim(game,choice,day,count),"A reload cannot repay a completed challenge")
	check(not daily.claim(game,daily.target(day-1,count),day-1,count),"Rolling back the clock cannot repay a bonus")
	check(game.armory.cash == cash+250 and game.career.notices.is_empty(),"Rejected claims do not pay or notify")
	check(daily.claim(game,other,day+1,count) and game.armory.cash == cash+500,"A new day pays again")
	check(game.progress_store.reset(game).begins_with("Progress reset.") and not daily.claimed(game.career,day+1),
		"Resetting the test profile also clears daily claims")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(folder))
	game.queue_free()
	await process_frame
	print("Daily challenge: ", "FAILED" if failed else "OK")
	quit(int(failed))
