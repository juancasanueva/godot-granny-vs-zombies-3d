extends SceneTree

var failed := false
var g
var path = "user://records_test_%d.cfg" % OS.get_process_id()

func check(ok, rule):
	if not ok:
		failed = true
		push_error(rule)

func _initialize():
	call_deferred("run")

func play(dt, trigger := false):
	g.step(dt,Vector2.ZERO,trigger,true)

func start():
	g.start()
	g.clear_round()
	g.delay = 100.0
	g.remaining = 1

func run():
	g = load("res://street.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	g.armory = g.armory.get_script().new()
	g.endless = g.endless.get_script().new()
	g.career = g.career.get_script().new()
	var career = g.career
	if not "records" in career:
		push_error("Missing Career records")
		quit(1)
		return
	var file = ConfigFile.new()
	file.set_value("career","kills",41)
	file.set_value("stars","2",1)
	file.save(path)
	career.open(path)
	var r = career.records
	check(not career.save_error and career.stats.kills == 41 and r.defeated.is_empty(),"Legacy totals remain unattributed")
	check(career.completion(2,g.WAVE_SETS[2].size()) == 100,"Legacy wins are complete")
	check(r.favorite() == 0,"No favorite before using gear")
	play(3.0)
	g.visit_depot()
	play(1.0)
	start()
	play(0.25,true)
	g.mode = "pause"
	play(12.0,true)
	g.mode = "play"
	play(0.25)
	check(r.playtime == 0.5 and r.longest == 0.5,"Only active gameplay counts")
	check(r.favorite() == 1 and r.attacks[1] == 1,"One successful attack")
	g.armory.cash = 1000
	g.armory.choose(3)
	g.equip()
	for i in 2:
		play(0.5,true)
	g.armory.stock[3] = 0
	play(0.5,true)
	check(r.attacks.get(3,0) == 2 and r.favorite() == 3,"Triple volleys count once, empty attempts never count")
	g.clear_round()
	for entry in g.hud.book.ENTRIES:
		g.add_enemy(Vector3(7,0,0),entry.kind)
		var e = g.enemies.back()
		e.rising = 0.0
		g.damage(e,Vector3.RIGHT,1,1)
		check(not r.defeated.has(e.kind),"Nonfatal hit not credited")
		g.damage(e,Vector3.RIGHT,100,1)
		g.damage(e,Vector3.RIGHT,100,1)
		check(r.defeated.get(e.kind,0) == 1,"One credit for "+entry.title)
	g.add_enemy(Vector3(5,0,0),1)
	g.enemies.back().revived = true
	g.damage(g.enemies.back(),Vector3.RIGHT,100,1)
	check(r.defeated[1] == 1 and r.best_kills == g.hud.book.ENTRIES.size() and career.stats.kills == 41+g.hud.book.ENTRIES.size(),"No repeat credit for revived zombies")
	g.clear_round()
	g.remaining = 0
	play(0.5)
	check(career.completion(0,5) == 20,"One of five campaign waves cleared")
	var score = g.score
	g.checkpoint()
	g.checkpoint()
	check(score > 0 and r.scores.get(0) == score,"Campaign high score")
	g.finish("lost")
	play(4.0)
	g.endless.active = true
	start()
	g.wave = 11
	g.remaining = 0
	g.score = score+500
	play(0.5)
	g.finish("lost")
	check(career.completion(0,5) == 20 and r.scores[0] == score,"Endless does not advance campaign records")
	check(r.best_score(g.endless) == score+500,"Best score includes Endless")
	check(r.playtime == 3.0 and r.longest == 2.5,"Checkpoints never double count or restart survival")
	g.endless.active = false
	start()
	g.finish("won")
	var copy = career.get_script().new()
	copy.open(path)
	check(copy.completion(0,5) == 100 and copy.records.scores[0] == score,"Victory completes district without lowering high score")
	check(copy.records.playtime == 3.0 and copy.records.longest == 2.5 and copy.records.best_kills == g.hud.book.ENTRIES.size(),"Time and kill records survive reload")
	check(copy.records.defeated == r.defeated and copy.records.favorite() == 3,"Breakdowns reload")
	file.load(path)
	file.set_value("records","defeated",{1:-7})
	file.save(path)
	var digest = FileAccess.get_sha256(path)
	copy.open(path)
	copy.save()
	check(copy.save_error and FileAccess.get_sha256(path) == digest,"Protect malformed records against overwrite")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	g.free()
	await create_timer(0.20).timeout
	print("Career records: ", "FAILED" if failed else "OK")
	quit(int(failed))
