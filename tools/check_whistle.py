#!/usr/bin/env python3
"""Compares whistle.wav with the loudness per band measured in the video (measured.txt).

Each row there: peep, 0, time in blocks of 128 samples, then dB in bands 32 to 41 of a
512-point spectrum (3000 to 3844 Hz)."""
import array, cmath, math, wave
from pathlib import Path
here = Path(__file__).resolve().parent
with wave.open(str(here.parent / "apple/Conducteur/whistle.wav")) as w:
    x = [0.0] * 4096 + [s / 32768 for s in array.array("h", w.readframes(w.getnframes()))]
N = 512
W = [(.42 - .5 * math.cos(2 * math.pi * i / N) + .08 * math.cos(4 * math.pi * i / N)) / N for i in range(N)]
T = [[W[i] * cmath.exp(-2j * math.pi * b * i / N) for i in range(N)] for b in range(32, 42)]
def bands(end):
    s = x[4096 + end - N:4096 + end]
    return [20 * math.log10(abs(sum(a * b for a, b in zip(s, t))) + 1e-6) for t in T]
rows = [list(map(int, l.split())) for l in open(here / "measured.txt")]
bad = False
for run, name, zero, start, length in ((0, "first peep", 65154, 0, .127), (1, "second peep", 65454, .289, .083)):
    best = None
    for shift in range(-900, 301, 48):          # the video's clock has an unknown offset
        pairs = []
        for r in rows:
            end = (r[2] - zero) * 128 + shift
            if r[0] == run and 300 < end < length * 48000:
                pairs += [(a, b) for a, b in zip(bands(round(start * 48000) + end), r[3:]) if b > -35]
        gain = sum(b - a for a, b in pairs) / len(pairs)
        err = sorted(abs(a + gain - b) for a, b in pairs)
        best = min(best or (99,), (err[len(err) // 2], err[len(err) * 9 // 10], len(pairs), shift))
    print(f"{name}: middle difference {best[0]:.1f} dB, 9 in 10 within {best[1]:.1f} dB ({best[2]} points)")
    bad |= best[0] > 2.5
raise SystemExit(bad)
