extends SceneTree

var failures := []
func check(ok, label):
	if not ok:
		failures.append(label)
		push_error(label)

func _initialize():
	call_deferred("run")

func run():
	var g = preload("res://street.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	g.muted = true
	var file = ConfigFile.new()
	for i in 7:
		file.set_value("stars",str(i),i%4)
	var path = "user://mall_history_%d.cfg" % OS.get_process_id()
	check(file.save(path) == OK,"save old")
	g.career.open(path)
	check(g.career.stars == [0,1,2,3,0,1,2,0],"read old")
	g.level = g.District.MALL
	g.start()
	g.clear_round()
	g.add_enemy(Vector3(4,0,0),g.SECURITY_GUARD)
	g.add_enemy(Vector3(0,0,4),g.SHOPAHOLIC)
	for e in g.enemies:
		e.rising = 0
	g.update_enemies(.1)
	check(g.enemies[1].rally>0 and g.enemies[1].windup>0,"call, dash")
	for i in 55:
		g.update_enemies(.02)
	check(g.health < g.max_health,"dash impact")
	g.clear_round()
	g.health = g.max_health
	g.shield = 0
	g.hero.position = Vector3.ZERO
	g.add_enemy(Vector3(-2,0,0),g.MASCOT)
	g.enemies[0].rising = 0
	g.update_enemies(.02)
	check(g.enemies[0].mark.visible,"warning")
	for i in 56:
		g.update_enemies(.02)
	check(g.health < g.max_health and not g.enemies[0].mark.visible,"stomp")
	g.career.stars[g.level] = 3
	for kind in [g.SECURITY_GUARD,g.SHOPAHOLIC,g.MASCOT]:
		g.career.records.defeat(kind)
	g.career.save()
	var c = preload("res://career.gd").new()
	c.open(path)
	check(c.stars == [0,1,2,3,0,1,2,3] and c.records.defeated == {29:1,30:1,31:1},"read new")
	file.set_value("stars","7",4)
	file.save(path)
	var before = FileAccess.get_sha256(path)
	c.open(path)
	c.save()
	check(c.save_error and before==FileAccess.get_sha256(path),"reject bad profile")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	g.free()
	print("Mall history: ",failures)
	quit(int(not failures.is_empty()))
