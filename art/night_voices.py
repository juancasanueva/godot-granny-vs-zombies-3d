"""Rebuild the five night-shift calls offline with Python and FFmpeg."""

from math import exp, sin, tanh, tau

from station_audio import RATE, echo, noise, ramp, save


def rasp(t, pitch, slope):
    # A sliding, irregular voice with a rattling undertone.
    phase = tau*(pitch*t + .5*slope*t*t) + .52*sin(32*t) + .18*sin(137*t)
    throat = sin(phase) + .48*sin(.5*phase) + .61*sin(3*phase) + .29*sin(5*phase)
    return tanh(throat + noise(-.19, .19))*(.76 + .24*sin(116*t))


def firefighter(t):
    # A two-note alarm under a long, wheezing exhale.
    alarm = sin(tau*462*t) if t < .5 else sin(tau*330*t)
    hiss = noise(-.24, .24)*ramp((t-.6)*3)
    return rasp(t, 96, -21) + .17*alarm*ramp((1.1-t)*5) + hiss


def spider(t):
    # A quickening series of clicks dissolves into a hiss.
    click = (9*t + 5*t*t) % 1
    rattle = exp(-7*click)*(sin(5100*t) + noise(-.46, .46))
    return rattle + .46*rasp(t, 192, 87) + noise(-.32, .32)*t


def magician(t):
    # A backward swell and a cascade of glassy notes.
    total = rasp(t, 74, 46)*ramp(2*t)
    for i, freq in enumerate((523, 784, 1047, 1568)):
        age = t - .13*i
        if age > 0:
            total += .44*exp(-4*age)*sin(tau*freq*age)
    return total


def thief(t):
    # Three short chuckles, followed by the clink of loose change.
    age = t % .21
    laugh = rasp(t, 169, -55)*ramp(87*age)*ramp(12*(.19-age))*ramp(22*(.63-t))
    for start, freq in ((.49, 1760), (.595, 1320), (.69, 1976)):
        if t > start:
            phase = tau*freq*(t-start)
            laugh += .32*exp(-14*(t-start))*(sin(phase)+.42*sin(2.13*phase))
    return laugh


def necromancer(t):
    # A single deep voice splits into a dissonant choir.
    choir = rasp(t, 123, 6) + rasp(t, 134, -4)
    return rasp(t, 65, -7) + .52*choir*ramp((t-.25)*2)


if __name__ == "__main__":
    for kind, voice, duration in [
        (21, firefighter, 1.33), (22, spider, .92), (23, magician, 1.05),
        (24, thief, .98), (25, necromancer, 1.48),
    ]:
        samples = []
        for i in range(round(duration*RATE)):
            t = i/RATE
            samples.append(voice(t)*ramp(t*32)*ramp((duration-t)*5))
        save(f"undead/{kind}", echo(samples))
