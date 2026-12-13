extends SceneTree

# Use an isolated profile. Run without --headless to check actual HUD pixels:
# godot --fixed-fps 40 -s tests/backdrop_test.gd [-- --touch-preview]
var failed := false

func _initialize():
	run.call_deferred()

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func frame(count := 1):
	for i in count:
		await RenderingServer.frame_post_draw
	return root.get_texture().get_image()

# A single moving raindrop should not determine the brightness of an edge.
func edge_color(pic,point):
	var axis = Vector2i.RIGHT if point.y == 0 or point.y == pic.get_height()-1 else Vector2i.DOWN
	var samples = []
	for i in range(-12,13):
		samples.append(pic.get_pixelv(point+axis*i))
	samples.sort_custom(func(a,b): return a.get_luminance() < b.get_luminance())
	return samples[12]

func check_brightness(before,after,ratio,rule):
	var half = before.get_size()/2
	var end = before.get_size()-Vector2i.ONE
	# Sample the midpoint of each outer edge, outside all buttons.
	for point in [Vector2i(0,half.y),Vector2i(end.x,half.y),Vector2i(half.x,0),Vector2i(half.x,end.y)]:
		var original = edge_color(before,point)
		check(original.get_luminance() > 0.5,"Bright gameplay reference at "+str(point))
		var expected = original*ratio
		expected.a = 1.
		var actual = edge_color(after,point)
		var delta = actual-expected
		check(maxf(absf(delta.r),maxf(absf(delta.g),absf(delta.b))) < 0.025,
			"%s at %s: expected %s, got %s" % [rule,point,expected,actual])

func run():
	if DisplayServer.get_name() == "headless":
		print("SKIP: backdrop pixel checks require a renderer and --fixed-fps 40")
		quit()
		return
	var game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.start()
	# A stable, bright scene behind the real HUD avoids sampling moving actors.
	var field = ColorRect.new()
	field.mouse_filter = Control.MOUSE_FILTER_IGNORE
	game.hud.add_sibling(field)
	field.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	field.get_parent().move_child(field,game.hud.get_index())
	# Let startup focus changes settle before capturing the gameplay reference.
	await frame(4)
	game.mode = "play"
	var play = await frame()
	check(game.mode == "play","Gameplay reference must not be auto-paused")
	check(is_equal_approx(game.hud.get_process_delta_time(),0.025),"Run with --fixed-fps 40")
	for mode in ["pause","won","lost","pause"]:
		game.mode = mode
		var entry = await frame()
		var middle = await frame(3)
		var full = await frame(3)
		check_brightness(play,entry,1.,mode+" on entry")
		check_brightness(play,middle,0.7,mode+" at 75 ms")
		check_brightness(play,full,0.4,mode+" at 150 ms")
		check_brightness(play,await frame(3),0.4,mode+" settled")
		# The heart is drawn before the menu and must stay fully bright.
		var heart = Vector2i((game.hud.safe.position+Vector2(48,40))*Vector2(full.get_size())/game.hud.size)
		check(full.get_pixelv(heart) == play.get_pixelv(heart),mode+": status remains bright")
		game.mode = "play"
		check_brightness(play,await frame(),1.,mode+": return to play")
	game.free()
	await create_timer(0.25).timeout
	print("Overlay pixels: ", "FAILED" if failed else "OK")
	quit(int(failed))
