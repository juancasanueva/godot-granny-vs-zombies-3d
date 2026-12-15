"""Generate the three Midnight Mall calls offline with Python and FFmpeg."""
from math import exp, sin, tau

from night_voices import rasp
from station_audio import RATE, echo, ramp, save


def security_guard(t):
    # A rising patrol whistle followed by a bark over the radio.
    whistle = sin(tau*t*(920+285*t)+.64*sin(156*t))
    return .45*whistle*ramp((.446-t)*24) + rasp(t,132,-67)*ramp((t-.358)*22)


def shopaholic(t):
    # Two checkout chimes and a rising squeal.
    chime = 0
    for start, freq in ((0,987),(.165,1318)):
        age = t-start
        if age >= 0:
            chime += sin(tau*age*freq)*exp(-9*age)
    return .59*chime + rasp(t,133,145)*ramp((t-.173)*9)


def mascot(t):
    # A warped wind-up toy winds down over a low, doubled roar.
    toy = sin(tau*t*(389-69*t))*(.5+.5*sin(29*t))
    return .39*toy + rasp(t,96,-22) + .61*rasp(t,71,-9)


if __name__ == "__main__":
    for kind, voice, duration in [(29, security_guard, 1.01), (30, shopaholic, .91), (31, mascot, 1.63)]:
        samples = []
        for i in range(round(duration*RATE)):
            t = i/RATE
            samples.append(voice(t)*ramp(t*32)*ramp((duration-t)*5))
        save(f"undead/{kind}", echo(samples))
