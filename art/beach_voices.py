"""Generate the three Deadwater Beach calls offline with Python and FFmpeg."""

from math import sin, tau

from night_voices import rasp
from station_audio import RATE, echo, noise, ramp, save


def surfer(t):
    # A two-syllable whoop dissolving into sea foam.
    return (rasp(t, 137, 65)*ramp((.36-t)*16)
            + rasp(t, 215, -135)*ramp((t-.35)*20)
            + noise(-.26,.26)*ramp((t-.48)*3))


def lifeguard(t):
    # Two short whistle blasts before a gravelly exhale.
    whistle = sin(tau*1130*t+1.6*sin(92*t))*(.72+.28*sin(188*t))
    gate = ramp((.17-t%.23)*60)*ramp((.41-t)*50)
    return .44*whistle*gate + rasp(t, 97, -27)*ramp((t-.26)*7)


def captain(t):
    # Dissonant foghorn over a deep, rolling growl.
    horn = sin(tau*143*t) + .57*sin(tau*199*t)
    return rasp(t, 81, -19) + .55*horn*ramp((1.1-t)*3) + .35*rasp(t, 59, 5)


if __name__ == "__main__":
    for kind, voice, duration in [(26, surfer, .91), (27, lifeguard, 1.07), (28, captain, 1.62)]:
        samples = []
        for i in range(round(duration*RATE)):
            t = i/RATE
            samples.append(voice(t)*ramp(t*32)*ramp((duration-t)*5))
        save(f"undead/{kind}", echo(samples))
