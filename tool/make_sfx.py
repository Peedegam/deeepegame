"""Synthesises Harbor Lights' sound effects from scratch (no samples, no
licences needed). Run: python tool/make_sfx.py  -> writes assets/sfx/*.wav"""
import math, random, struct, wave, os

RATE = 22050
OUT = os.path.join(os.path.dirname(__file__), '..', 'assets', 'sfx')

def write(name, samples):
    os.makedirs(OUT, exist_ok=True)
    peak = max(1e-9, max(abs(s) for s in samples))
    gain = 0.8 / peak
    with wave.open(os.path.join(OUT, name + '.wav'), 'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(RATE)
        w.writeframes(b''.join(struct.pack('<h', int(max(-1, min(1, s * gain)) * 32767)) for s in samples))

def bell(freq, dur, decay=6.0, partials=((1, 1.0), (2.01, 0.35), (3.02, 0.12)), attack=0.004):
    n = int(RATE * dur)
    out = []
    for i in range(n):
        t = i / RATE
        env = (min(1.0, t / attack)) * math.exp(-decay * t)
        out.append(env * sum(a * math.sin(2 * math.pi * freq * m * t) for m, a in partials))
    return out

def mix(*parts):
    """parts: (offset_seconds, samples)"""
    n = max(int(o * RATE) + len(s) for o, s in parts)
    out = [0.0] * n
    for o, s in parts:
        k = int(o * RATE)
        for i, v in enumerate(s):
            out[k + i] += v
    return out

# Soft glass clink for a lamp tap.
write('tap', bell(1320, 0.18, decay=22))
# Lower clink for undo.
write('undo', bell(880, 0.16, decay=24))
# Rising three-note chime when a board is solved.
write('solve', mix((0, bell(784, 0.9, 5)), (0.09, bell(988, 0.9, 5)), (0.18, bell(1175, 1.1, 4))))
# Bright ping per star.
write('star', bell(1568, 0.35, decay=10, partials=((1, 1.0), (2.76, 0.25))))
# Two-note "unlock" for purchases, achievements, new districts.
write('unlock', mix((0, bell(659, 0.6, 6)), (0.12, bell(1319, 0.8, 5))))
# Gentle muted thud for a locked/unavailable action.
write('locked', bell(196, 0.2, decay=20, partials=((1, 1.0), (1.5, 0.3))))
# Hint shimmer.
write('hint', mix(*[(i * 0.05, bell(1760 + i * 220, 0.3, 14)) for i in range(4)]))

# Calm sea ambience: brown-ish noise shaped into slow wave swells, looping.
random.seed(7)
dur = 8.0
n = int(RATE * dur)
out, b = [], 0.0
for i in range(n):
    b = 0.995 * b + 0.05 * (random.random() * 2 - 1)
    t = i / RATE
    swell = 0.55 + 0.45 * math.sin(2 * math.pi * t / dur * 2) ** 2
    out.append(b * swell)
# Crossfade ends so the loop is seamless.
fade = int(RATE * 0.5)
for i in range(fade):
    a = i / fade
    out[i] = out[i] * a + out[n - fade + i] * (1 - a)
write('sea', out[: n - fade])
print('ok', sorted(os.listdir(OUT)))
