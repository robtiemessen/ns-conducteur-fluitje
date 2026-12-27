#!/usr/bin/env python3
"""Synthesises the digital conductor's whistle and writes it into both apps.

The numbers were measured from the Telegraaf video "Zo klinkt de nieuwe digitale
conducteursfluit" (the whistle at 0:09); no audio was copied. It gives two short peeps, and
in each the pitch races up and down between LOW and HIGH. Run: python3 tools/whistle.py
"""
import array, math, random, wave
from pathlib import Path

RATE = 48000
PEEPS = [(0.0, .127), (.289, .083)]     # start and length in seconds
LOW, HIGH = 3281, 3712                  # Hz
WARBLE, SLOWDOWN = 71.9, -51            # sweeps per second, and how that changes per second...
LATER, SPEEDUP = .0433, 405             # ...until this moment, when they start to speed up
PHASE, SHARP, LEAN = .207, 1.39, -.093  # where in the sweep a peep starts, how square it is, more low than high
HIGH_LOUDER = 1.5                       # dB
THIRD = 10 ** (-12 / 20)                # the overtone of the buzzer, against the ground tone
EDGE = .0006                            # seconds to full strength
ECHO, ECHO_TIME = .035, .11             # the sound of the station: strength, seconds to fade to a third
LENGTH = .95


def peep(out, start, length):
    phase = 0.0
    first = round(start * RATE)
    for i in range(round(length * RATE)):
        t = i / RATE
        sweep = PHASE + WARBLE * t + SLOWDOWN * t * t / 2 + SPEEDUP * max(0, t - LATER) ** 2 / 2
        s = .5 + .5 * math.tanh(SHARP * (math.sin(2 * math.pi * sweep) + LEAN))
        phase += 2 * math.pi * (LOW + (HIGH - LOW) * s) / RATE
        loud = 10 ** (HIGH_LOUDER * (s - 1) / 20) * min(1, (t + 1 / RATE) / EDGE, (length - t) / EDGE)
        out[first + i] += loud * (math.sin(phase) + THIRD * math.sin(3 * phase))


def render():
    dry = [0.0] * round(LENGTH * RATE)
    for p in PEEPS:
        peep(dry, *p)
    random.seed(5)
    out = dry[:]
    for _ in range(90):
        d = random.uniform(.004, .5)
        g, n = ECHO * math.exp(-d / ECHO_TIME) * random.choice((-1, 1)), round(d * RATE)
        for i in range(n, len(out)):
            out[i] += g * dry[i - n]
    fade = round(.1 * RATE)
    for i in range(fade):
        out[-1 - i] *= i / fade
    peak = max(map(abs, out))
    return [x / peak * .95 for x in out]


def main():
    pcm = array.array("h", (round(x * 32767) for x in render()))
    root = Path(__file__).resolve().parent.parent
    for f in ("apple/Conducteur/whistle.wav", "android/app/src/main/res/raw/whistle.wav"):
        with wave.open(str(root / f), "wb") as w:
            w.setnchannels(1); w.setsampwidth(2); w.setframerate(RATE); w.writeframes(pcm.tobytes())


if __name__ == "__main__":
    main()
