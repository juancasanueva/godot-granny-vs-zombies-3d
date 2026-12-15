extends SceneTree

var failed := false

func check(ok,rule):
	if not ok:
		push_error(rule)
		failed = true

func _initialize():
	var script = load("res://survival/journal.gd")
	if not script:
		quit(1)
		return
	var root_path = "user://test_raven_%d" % Time.get_ticks_usec()
	var book = script.new(root_path)
	var run = {run_seed=19,hard=false,pos=Vector2(3,4),health=33.0,time=72.0,
		enemies=[{state="chasing",p=Vector2(2,1)}],doors={"shop":1},bag={"Apple":1},
		sounds=[{p=Vector2(2,5)}],countdown=54.0,won=false,distance=42.2,
		stash={},drops={},loot={},discovered={"Walker":true},stories={},detected=1}
	var checkpoint = run.duplicate(true)
	run.bag.clear()
	run.stash.Apple = 1
	check(book.suspend(run,checkpoint),"Save mid-chase")
	var reopened = script.new(root_path)
	var snapshot = reopened.read_run()
	check(snapshot.current == run and snapshot.checkpoint == checkpoint,"Preserve the exact instant and independent refuge")
	snapshot.checkpoint.bag.clear()
	check(reopened.read_run().checkpoint.bag.has("Apple"),"Reads cannot mutate a saved checkpoint")
	check(reopened.consume() and reopened.read_run().is_empty(),"Consume only after rebuilding")
	check(not reopened.consume(),"No second resume")
	run.hard = true
	check(book.suspend(run,{}),"Save Hardcore")
	check(book.read_run().checkpoint.is_empty(),"Hardcore cannot use a refuge checkpoint")
	check(book.consume(),"Resume Hardcore once")
	run.won = true
	check(not book.suspend(run,{}),"Cannot retry a boarded run")
	check(book.record(run),"Record the flight")
	check(book.record(run),"Repeating the same result is harmless")
	var history = script.new(root_path).profile
	check(history.extractions == 1 and history.best == 72 and history.longest == 42.2,"Exactly one extraction")
	check(history.kinds.has("Walker") and history.badges.size()>=1,"Discoveries and achievements persist")
	run.won = false
	run.health = 0.0
	check(not book.suspend(run,{}),"No post-death saves")
	var broken = FileAccess.open(root_path+".run",FileAccess.WRITE)
	broken.store_32(0)
	broken.close()
	check(book.read_run().is_empty() and not book.consume(),"Reject broken save without consuming")
	check(FileAccess.file_exists(root_path+".run"),"Preserve unreadable data")
	print("Survival journal: ", "FAILED" if failed else "OK")
	quit(int(failed))
