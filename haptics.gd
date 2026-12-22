extends RefCounted

# Milliseconds and strength for each kind of blow.
const PULSES = {
	"hurt": [90,0.85],
	"down": [300,1.0],
	"blast": [70,0.8],
	"burst": [130,0.95],
	"boss": [220,1.0],
}
# Keyed by gear. Rapid weapons tick, heavy ones kick.
const SHOTS = {
	1: [18,0.4], 2: [18,0.35], 3: [28,0.5], 4: [15,0.28], 5: [40,0.65],
	6: [20,0.42], 7: [45,0.32], 8: [45,0.6], 9: [60,0.75],
}
# iOS layers overlapping pulses instead of replacing them. Leave a gap between them.
const REST = 60

var game
var device: Callable = Input.vibrate_handheld
var clock: Callable = Time.get_ticks_msec
var busy_until := 0
var level := 0.0

func setup(owner):
	game = owner

func shot(gear: int):
	_play(SHOTS[gear])

func pulse(kind: String):
	_play(PULSES[kind])

func _play(spec):
	if not game.touch or not game.settings.values.vibration:
		return
	var now: int = clock.call()
	# Only something stronger may cut into the current pulse.
	if now < busy_until and spec[1] <= level:
		return
	busy_until = now+spec[0]+REST
	level = spec[1]
	device.call(spec[0],spec[1])
