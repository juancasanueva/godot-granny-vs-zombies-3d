extends RefCounted

# All three parts of each score share a loop length. Keep them rolling even
# between fights so that changing the mix never restarts a phrase.
const SCORE = [
	preload("res://audio/music/theme.ogg"),
	preload("res://audio/music/chase.ogg"),
	preload("res://audio/music/boss.ogg"),
]
const CARNIVAL_LEVEL = 4
const CARNIVAL_SCORE = [
	preload("res://audio/music/carnival.ogg"),
	preload("res://audio/music/carnival_chase.ogg"),
	preload("res://audio/music/carnival_boss.ogg"),
]
const NIGHT = preload("res://audio/ambience/night.ogg")
const ROTOR = preload("res://audio/ambience/rotor.ogg")
const ANNOUNCEMENTS = [
	[preload("res://audio/station/stand_clear.ogg"),"Stand clear!"],
	[preload("res://audio/station/mind_the_gap.ogg"),"Mind the gap!"],
]
# Keep all of the calls in the exported scene's resource dependencies.
const VOICES = [
	preload("res://audio/undead/1.ogg"), preload("res://audio/undead/2.ogg"),
	preload("res://audio/undead/3.ogg"), preload("res://audio/undead/4.ogg"),
	preload("res://audio/undead/5.ogg"), preload("res://audio/undead/6.ogg"),
	preload("res://audio/undead/7.ogg"), preload("res://audio/undead/8.ogg"),
	preload("res://audio/undead/9.ogg"), preload("res://audio/undead/10.ogg"),
	preload("res://audio/undead/11.ogg"), preload("res://audio/undead/12.ogg"),
	preload("res://audio/undead/13.ogg"), preload("res://audio/undead/14.ogg"),
	preload("res://audio/undead/15.ogg"), preload("res://audio/undead/16.ogg"),
	preload("res://audio/undead/17.ogg"), preload("res://audio/undead/18.ogg"),
	preload("res://audio/undead/19.ogg"), preload("res://audio/undead/20.ogg"),
	preload("res://audio/undead/21.ogg"), preload("res://audio/undead/22.ogg"),
	preload("res://audio/undead/23.ogg"), preload("res://audio/undead/24.ogg"),
	preload("res://audio/undead/25.ogg"), preload("res://audio/undead/26.ogg"),
	preload("res://audio/undead/27.ogg"), preload("res://audio/undead/28.ogg"),
	preload("res://audio/undead/29.ogg"), preload("res://audio/undead/30.ogg"),
	preload("res://audio/undead/31.ogg"),
]
const QUIPS = {
	"start": [
		[preload("res://audio/granny/lawn.ogg"),"Get off my lawn!"],
		[preload("res://audio/granny/tea.ogg"),"Time for tea!"],
	],
	"kill": [
		[preload("res://audio/granny/peas.ogg"),"Rest in peas!"],
		[preload("res://audio/granny/toast.ogg"),"You're toast!"],
		[preload("res://audio/granny/greens.ogg"),"Eat your greens!"],
	],
	"hit": [[preload("res://audio/granny/hip.ogg"),"Oh, my hip!"]],
	"jam": [[preload("res://audio/granny/jam.ogg"),"Time for jam!"]],
	"boss": [[preload("res://audio/granny/bed.ogg"),"Past your bedtime!"]],
	"dog": [[preload("res://audio/granny/who.ogg"),"Who's a good boy?"]],
	"wave": [[preload("res://audio/granny/next.ogg"),"Who's next?"]],
}

var layers := []
var music: AudioStreamPlayer
var night: AudioStreamPlayer
var rotor: AudioStreamPlayer
var line: AudioStreamPlayer
var monster: AudioStreamPlayer
var pa: AudioStreamPlayer
var horn: AudioStreamPlayer
var rails: AudioStreamPlayer
var saw: AudioStreamPlayer
var rev := 0.0
var spin_up := false
var announcement := -1
var announcement_time := 0.0
var rng := RandomNumberGenerator.new()
var caption := ""
var quiet := false
var caption_time := 0.0
var talk_delay := 0.0
var groan_delay := 0.0
var combat := 0.0
var boss := 0.0

func _player(parent, clip, db):
	var player := AudioStreamPlayer.new()
	parent.add_child(player)
	player.stream = clip
	player.volume_db = db
	return player

func setup(game):
	rng.randomize()
	night = _player(game,NIGHT,-15.0)
	rotor = _player(game,ROTOR,-18.0)
	line = _player(game,null,-4.0)
	monster = _player(game,null,-10.0)
	pa = _player(game,null,-4.0)
	horn = _player(game,preload("res://audio/station/horn.ogg"),-8.0)
	rails = _player(game,preload("res://audio/station/rails.ogg"),-9.0)
	saw = _player(game,preload("res://audio/effects/chainsaw.ogg"),-12.0)
	game.sounds["buzz"] = saw
	for stream in SCORE:
		layers.append(_player(game,stream,-70.0))
	music = layers[0]
	night.play()
	for layer in layers:
		layer.play()

func reset():
	announcement_time = 0.0
	if not music:
		return
	_stop_train()
	saw.stop()
	line.stop()
	monster.stop()
	rotor.stop()
	caption = ""
	caption_time = 0.0
	talk_delay = 0.0
	groan_delay = 0.0
	combat = 0.0
	boss = 0.0
	pause(false)

func pause(paused):
	if not music:
		return
	for player in layers + [night,rotor,line,monster,pa,horn,rails,saw]:
		player.stream_paused = paused or quiet

func mute(muted, paused):
	quiet = muted
	if not music:
		return
	if quiet:
		_stop_train()
		saw.stop()
		line.stop()
		monster.stop()
		caption = ""
	pause(paused)

func rev_saw(dt,held,started):
	if not saw or quiet:
		return
	# Start on the first paid sweep, then keep one motor running across cooldowns.
	if not saw.playing:
		if not held or not started:
			return
		rev = 0.0
		spin_up = true
		saw.play()
	# Let a quick tap make a short growl instead of a single-frame click.
	var accelerating = held or spin_up
	rev = move_toward(rev,1.0 if accelerating else 0.0,dt*(6.5 if accelerating else 4.0))
	if rev >= 0.65:
		spin_up = false
	saw.pitch_scale = 0.38 + 0.62*rev
	saw.volume_linear = 0.24*smoothstep(0.0,0.42,rev)
	if rev == 0.0:
		saw.stop()

func _stop_train():
	pa.stop()
	horn.stop()
	rails.stop()

func station_warning():
	announcement = (announcement+1)%ANNOUNCEMENTS.size()
	announcement_time = 2.0
	if pa and not quiet:
		pa.stream = ANNOUNCEMENTS[announcement][0]
		pa.play()

func station_caption() -> String:
	return ANNOUNCEMENTS[announcement][1] if announcement_time > 0 else ""

func train_horn():
	if horn and not quiet:
		horn.play()

func train_pass():
	if rails and not quiet:
		rails.play()

func say(event):
	if not line or quiet or talk_delay > 0.0 or line.playing:
		return
	# Don't let frequent defeats crowd out reactions to the rarer events.
	if event == "kill" and rng.randf() > 0.24:
		return
	var choices = QUIPS[event]
	var index = rng.randi_range(0,choices.size()-1)
	if choices[index][0] == line.stream:
		index = (index+1)%choices.size()
	var quip = choices[index]
	caption = quip[1]
	line.stream = quip[0]
	line.play()
	caption_time = maxf(1.8,line.stream.get_length()+0.3)
	talk_delay = rng.randf_range(7.5,11.0)

func growl(kind, distance, is_boss):
	if not monster or quiet or (not is_boss and (groan_delay > 0.0 or distance > 12.0)):
		return
	monster.stream = VOICES[kind-1]
	monster.pitch_scale = rng.randf_range(0.9,1.08)
	monster.volume_db = -6.0 if is_boss else -8.0-distance*0.55
	monster.play()
	groan_delay = rng.randf_range(1.85,3.3)

func title_groan(kinds):
	if not monster or quiet or groan_delay > 0.0 or monster.playing:
		return
	var index = rng.randi_range(0,kinds.size()-1)
	if VOICES[kinds[index]-1] == monster.stream:
		index = (index+1)%kinds.size()
	growl(kinds[index],rng.randf_range(8.0,12.0),false)
	groan_delay = rng.randf_range(5.5,9.0)

func update(game, dt):
	if game.mode == "pause":
		return
	if announcement_time > 0.0:
		announcement_time -= dt
	if not music:
		return
	if saw.playing and (game.mode != "play" or game.health <= 0):
		saw.stop()
	var score = CARNIVAL_SCORE if game.mode == "play" and game.level == CARNIVAL_LEVEL else SCORE
	if music.stream != score[0]:
		for i in layers.size():
			layers[i].stream = score[i]
			layers[i].play()
			layers[i].stream_paused = quiet
	var depot = game.mode in ["depot","shop","perks"]
	if not quiet and depot and not rotor.playing:
		rotor.play()
	elif not depot and rotor.playing:
		rotor.stop()
	caption_time -= dt
	if caption_time <= 0.0:
		caption = ""
	talk_delay -= dt
	groan_delay -= dt
	var pressure = 0.0
	var boss_alive = false
	if game.mode == "play" and game.health > 0:
		for enemy in game.enemies:
			if enemy.kind in game.BOSSES:
				boss_alive = true
			var distance = game.hero.position.distance_to(enemy.node.position)
			pressure += 0.1 + 0.3*(1.0-smoothstep(2.0,10.0,distance))
		if game.cooldown > 0.0:
			pressure += 0.28
	var target = 1.0 if boss_alive else minf(1.0,pressure)
	combat = move_toward(combat,target,dt*(1.8 if target > combat else 0.36))
	boss = move_toward(boss,float(boss_alive),dt*(1.15 if boss_alive else 0.56))
	# Leave the foreground to the punchline instead of competing with the voice.
	var duck = 0.42 if line.playing or pa.playing else 1.0
	music.volume_linear = (0.32-0.09*combat)*duck
	layers[1].volume_linear = 0.34*combat*duck
	layers[2].volume_linear = 0.38*boss*duck
	night.volume_linear = (0.20-0.09*combat)*(1.0-0.7*game.weather.intensity)
