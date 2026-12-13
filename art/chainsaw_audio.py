"""Rebuild the Cherry Chainsaw's original motor loop with Python and FFmpeg."""
from math import exp, sin, tanh, tau
from random import Random

from station_audio import RATE, save


def motor():
    rng = Random(1977)
    samples = []
    phase = whine = low = rasp = flutter = 0.0
    strength = 1.0
    overlap = RATE // 8
    for i in range(3 * RATE + overlap):
        t = i / RATE
        # A rough, pulsing exhaust with short dips under load, not a held note.
        flutter += .012 * (rng.uniform(-1, 1) - flutter)
        load = sum(exp(-((t - at) / width) ** 2)
                   for at, width in ((.42, .08), (1.36, .14), (2.49, .09)))
        hz = 175 + 5 * sin(tau * 3.3 * t) + 2 * sin(tau * 12 * t) - 17 * load + 94 * flutter
        phase += hz / RATE
        if phase >= 1:
            phase -= 1
            strength = rng.uniform(.72, 1.18)
        pulse = strength * exp(-6 * phase)
        growl = pulse * (2.8 * sin(tau * phase) + 1.7 * sin(tau * 3 * phase))
        growl += .45 * sin(tau * phase - 1.1) + .27 * sin(tau * 2 * phase)

        # Band-limited grit and a thinner metallic whine ride over the motor.
        noise = rng.uniform(-1, 1)
        low += .13 * (noise - low)
        rasp += .72 * (noise - rasp)
        whine += tau * (hz * 7.36 + 25 * sin(tau * 5 * t)) / RATE
        chain = .18 * sin(whine + .7 * sin(tau * phase)) + .07 * sin(2 * whine)
        grit = (rasp - low) * (.31 + .92 * pulse + .26 * load)
        samples.append(.76 * tanh(growl * 1.7) + chain + grit)

    # Blend the preroll into the end so the motor can run indefinitely.
    for i in range(overlap):
        blend = i / overlap
        samples[i - overlap] += blend * (samples[i] - samples[i - overlap])
    loop = samples[overlap:]
    dc = sum(loop) / len(loop)
    return [sample - dc for sample in loop]


if __name__ == "__main__":
    save("effects/chainsaw", motor())
