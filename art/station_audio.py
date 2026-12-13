"""Rebuild the original station one-shots offline with Python and FFmpeg."""

from array import array
from math import cos, exp, pi, sin, tanh, tau
from pathlib import Path
from random import Random
from subprocess import run

RATE = 32000
AUDIO = Path(__file__).resolve().parents[1] / "audio"
noise = Random(1977).uniform


def ramp(x):
    return min(max(x, 0), 1)


def save(name, samples):
    path = AUDIO / (name + ".ogg")
    path.parent.mkdir(parents=True, exist_ok=True)
    peak = max(map(abs, samples))
    pcm = array("h", (round(27200 * s / peak) for s in samples))
    run(["ffmpeg", "-v", "error", "-y", "-f", "s16le", "-ar", str(RATE),
         "-ac", "1", "-i", "-", "-c:a", "libvorbis", "-q:a", "5", str(path)],
        input=pcm.tobytes(), check=True)


def echo(samples):
    result = samples + [0.] * (RATE // 3)
    for lag, gain in [(0.063, .23), (.102, .16), (.151, .12), (.245, .07)]:
        offset = round(lag * RATE)
        for i, sample in enumerate(samples):
            result[i + offset] += gain * sample
    return result


# A voiced intercom: duration (ms), pitch, vowel formants F1-F3 (Hz),
# glottal pulse strength, aspirated/burst noise strength. Interpolate the
# mouth positions through diphthongs, but leave gaps for the stop consonants.
STAND_CLEAR = [
    (175, 174, 4900, 6200, 7000, 0, .20),  # s
    (42, 174, 480, 1900, 2900, 0, 0),
    (45, 174, 980, 2900, 3900, 0, .15),  # t
    (65, 192, 810, 1900, 2800, 1, .01),  # æ
    (108, 183, 730, 2000, 2800, 1, .01),
    (101, 161, 275, 1750, 2700, .65, 0),  # n
    (43, 161, 320, 1800, 2700, 0, 0),
    (82, 161, 430, 1800, 2600, 0, 0),
    (62, 178, 1750, 2100, 2550, 0, .27),  # k
    (69, 182, 385, 1260, 2750, .64, .01),  # l
    (95, 188, 315, 2580, 3250, 1, .01),  # ɪ
    (82, 167, 432, 2270, 2900, 1, .01),
    (115, 134, 510, 1460, 1710, .73, .01),  # ɹ
    (44, 131, 500, 1400, 1700, .2, .01),
]
MIND_THE_GAP = [
    (99, 155, 260, 1000, 2350, .55, 0),  # m
    (85, 186, 840, 1350, 2750, 1, .01),  # aɪ
    (100, 177, 395, 2300, 2990, 1, .01),
    (77, 162, 275, 1750, 2700, .43, 0),  # n
    (29, 160, 340, 1700, 2700, 0, 0),
    (18, 159, 410, 1800, 2800, 0, .12),  # d
    (36, 158, 340, 1590, 2800, .29, .05),  # ð
    (76, 160, 520, 1580, 2670, .68, .01),  # ə
    (74, 160, 360, 2120, 2310, 0, 0),
    (27, 178, 320, 2010, 2120, .07, .21),  # g
    (84, 192, 840, 1880, 2900, 1, .01),  # æ
    (130, 155, 780, 1820, 2850, 1, .01),
    (66, 136, 520, 1200, 2400, .65, .01),
    (102, 136, 310, 950, 2500, 0, 0),
    (45, 136, 1100, 1520, 2880, 0, .10),  # p
]


def intercom(phrase):
    samples = []
    for i in range(round(.47 * RATE)):
        t = i / RATE
        bell = 0
        for start, freq in [(0, 880), (.165, 659)]:
            if t > start:
                age = t - start
                phase = tau * freq * age
                bell += (sin(phase) + .17*sin(phase*2.7)) * exp(-10*age) * ramp(age*200)
        samples.append(.32 * bell)

    # Three parallel damped resonators model the vocal tract. Saturate
    # their sum gently to mimic the platform's overloaded loudspeakers.
    prev = phrase[0][1:5]
    phase = 0
    z = [0j] * 3
    for ms, pitch, f1, f2, f3, voice, air in phrase:
        length = ms * RATE // 1000
        for i in range(length):
            u = ramp(i / min(length, RATE * .043))
            pitch_now, *bands = [a+(b-a)*u for a,b in zip(prev, (pitch,f1,f2,f3))]
            phase += pitch_now / RATE
            gate = ramp(min(i, length-1-i) / (.006 * RATE))
            source = gate * (voice * int(phase) + air * noise(-1, 1))
            phase %= 1
            for j, freq in enumerate(bands):
                angle = tau * freq / RATE
                z[j] = source + z[j]*complex(cos(angle), sin(angle))*exp(-pi*(90+45*j)/RATE)
            samples.append(tanh(.97*z[0].imag + .62*z[1].imag + .36*z[2].imag))
        prev = pitch, f1, f2, f3
    return echo(samples)


def horn(t):
    # Unequal pipe attacks and a slight pressure drop between two blasts.
    total = 0
    for j, freq in enumerate((220, 277.6, 330, 391.2, 493.9)):
        x = t - j*.006
        envelope = max(min(ramp(x*24), ramp((.34-x)*13)),
                       min(ramp((x-.46)*20), ramp((1.42-x)*7)))
        p = tau*freq*(x - .004*exp(-9*x) + .00018*sin(22*x+j))
        total += envelope*(sin(p)+.68*sin(2*p)+.31*sin(3*p)+.23*sin(5*p))
    return tanh(total*.36)


def train():
    samples = []
    thump = hiss = 0
    for i in range(round(RATE*3.4)):
        t = i / RATE
        # Paired axles pass over a rail joint, with a descending wheel whine.
        x = t - .019*t*t
        thump += .018*(noise(-1,1)-thump)
        hiss += .38*(noise(-1,1)-hiss)
        clank = 0
        for offset in (0, .11):
            a = (x-offset) % .345
            clank += exp(-37*a)*(1.3*hiss + .37*sin(950*a) + .18*sin(3520*a))
        hum = .22*sin(tau*62*x) + .035*sin(tau*940*x + .7*sin(37*t))
        samples.append(tanh(3*thump + .29*hiss + hum + clank)*ramp(t*2)*ramp((3.4-t)*.96))
    return echo(samples)


def conductor(t):
    # A descending, throaty call with a rattling subharmonic and whistle.
    p = tau*(94*t - 14*t*t) + .55*sin(31*t) + .09*sin(143*t)
    throat = sin(p) + .52*sin(p*.5) + .7*sin(p*3) + .35*sin(p*6)
    growl = tanh(throat + noise(-.42,.42))*(.71+.28*sin(137*t))
    whistle = .2*sin(tau*(770*t-90*t*t))*ramp((.69-t)*5)
    return (growl + whistle)*ramp(t*11)*ramp((1.54-t)*3)


if __name__ == "__main__":
    save("station/stand_clear", intercom(STAND_CLEAR))
    save("station/mind_the_gap", intercom(MIND_THE_GAP))
    save("station/horn", echo([horn(i/RATE) for i in range(round(1.5*RATE))]))
    save("station/rails", train())
    save("undead/20", echo([conductor(i/RATE) for i in range(round(1.55*RATE))]))
