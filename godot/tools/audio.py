"""Every sound of the game, synthesized here. venv python tools/audio.py [music|sfx]"""
import os, subprocess, sys, wave
import numpy as np
SR = 44100
OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "audio")
rng = np.random.default_rng(5)
t_ = lambda d: np.arange(int(d * SR)) / SR
def env(n, a, k): 
    t = np.arange(n) / SR; return np.minimum(1, t / max(a, 1e-4)) * np.exp(-t * k)
def low(x, hz):
    f = np.fft.rfft(x); w = np.fft.rfftfreq(len(x), 1 / SR); return np.fft.irfft(f / (1 + (w / hz) ** 4) ** .5, len(x))
def high(x, hz):
    f = np.fft.rfft(x); w = np.fft.rfftfreq(len(x), 1 / SR); r = (w / hz) ** 2; return np.fft.irfft(f * r / (1 + r), len(x))
def noise(d): return rng.standard_normal(int(d * SR))
def sweep(f0, f1, d, k=1.0):
    t = t_(d); f = f1 + (f0 - f1) * np.exp(-t * k / d * 4); return np.sin(2 * np.pi * np.cumsum(f) / SR)
def kalimba(f, d=1.4, soft=1.0):
    t = t_(d); y = np.sin(2 * np.pi * f * t) * np.exp(-t * 3.4) + .33 * np.sin(2 * np.pi * f * 2.76 * t) * np.exp(-t * 11) * soft + .2 * np.sin(2 * np.pi * f * 2 * t) * np.exp(-t * 6)
    y[:300] += low(rng.standard_normal(300), 5000) * np.linspace(.12, 0, 300) * soft
    return y * np.minimum(1, t / .002)
def pluck(f, d=1.2, bright=.5):  # Karplus-Strong: a real plucked string
    n = int(SR / f); buf = low(rng.uniform(-1, 1, n), 1500 + 6000 * bright); out = np.empty(int(d * SR)); m = len(out)
    pos = 0; damp = .996 if f < 200 else .992
    while pos < m:
        k = min(n, m - pos); out[pos:pos + k] = buf[:k]; buf = damp * .5 * (buf + np.roll(buf, 1)); pos += n
    return out / (np.abs(out).max() + 1e-9) * np.minimum(1, (m - np.arange(m)) / 2000)
def mix(parts, d):
    y = np.zeros(int(d * SR))
    for at, x, g in parts:
        i = int(at * SR); e = min(len(y), i + len(x)); y[i:e] += x[:e - i] * g
    return y
def save(name, y, peak=.8, fmt="wav"):
    y = y / (np.abs(y).max() + 1e-9) * peak
    if y.ndim == 1 and fmt == "wav": y[-200:] *= np.linspace(1, 0, 200)
    if fmt == "ogg":
        import soundfile
        with soundfile.SoundFile(os.path.join(OUT, name + ".ogg"), "w", SR, 2, format="OGG", subtype="VORBIS") as f:
            for i in range(0, len(y), SR): f.write(y[i:i + SR])
        return
    with wave.open(os.path.join(OUT, name + ".wav"), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((y * 32767).astype("<i2").tobytes())
def note(m): return 440 * 2 ** ((m - 69) / 12)

def sfx():
    save("throw", low(noise(.16), 2600) * env(int(.16 * SR), .02, 26) + .3 * sweep(300, 620, .16) * env(int(.16 * SR), .01, 24), .45)
    for i in range(6):  # each link of the chain rings one step higher
        m = [72, 74, 76, 79, 81, 84][i]
        save(f"hit{i}", mix([(0, low(noise(.07), 1500) * env(int(.07 * SR), .001, 60), .8), (0, sweep(210, 90, .12) * env(int(.12 * SR), .001, 30), .9), (0, kalimba(note(m), .5), .42)], .5), .6)
    for i in range(3):
        d = .5 + i * .12
        twang = pluck(note([50, 45, 40][i]), d, 1)
        crack = high(noise(.05), 2500) * env(int(.05 * SR), .0005, 90)
        chord = mix([(k * .018, kalimba(note(n), d), .3) for k, n in enumerate([74, 78, 81, 86, 90][:2 + i + (i > 1)])], d)
        save(f"snap{i}", mix([(0, crack, .8), (0, twang, .7), (0, sweep(170, 48, .22) * env(int(.22 * SR), .001, 16), .9 + .2 * i), (.01, chord, .9)], d), .62 + .12 * i)
    save("pounce", low(noise(.24), 1800) * np.sin(np.linspace(0, np.pi, int(.24 * SR))) ** 2 + .35 * sweep(260, 760, .24) * env(int(.24 * SR), .02, 10), .5)
    save("hurt", mix([(0, sweep(420, 150, .22) * env(int(.22 * SR), .002, 14), .8), (0, low(noise(.1), 900) * env(int(.1 * SR), .001, 35), 1)], .24), .65)
    save("pop", mix([(0, sweep(260, 820, .09) * env(int(.09 * SR), .001, 34), 1), (0, low(noise(.13), 3000) * env(int(.13 * SR), .002, 34), .5)], .15), .5)
    save("sprout", sweep(180, 520, .16) * env(int(.16 * SR), .01, 18) + .25 * low(noise(.16), 2500) * env(int(.16 * SR), .002, 30), .35)
    save("shoot", sweep(1100, 480, .1) * env(int(.1 * SR), .002, 34) + .3 * high(noise(.1), 3000) * env(int(.1 * SR), .001, 60), .28)
    save("dash", low(noise(.34), 1400) * np.sin(np.linspace(0, np.pi, int(.34 * SR))) + .4 * sweep(90, 190, .34), .5)
    save("boom", mix([(0, sweep(150, 38, .5) * env(int(.5 * SR), .001, 8), 1), (0, low(noise(.4), 1200) * env(int(.4 * SR), .001, 12), .9)], .55), .8)
    save("yarn", mix([(0, kalimba(note(88), .3), .6), (.05, kalimba(note(93), .35), .5)], .4), .3)
    save("tap", mix([(0, sweep(520, 300, .05) * env(int(.05 * SR), .001, 70), 1), (0, low(noise(.03), 4000) * env(int(.03 * SR), .0005, 140), .5)], .07), .5)
    save("page", high(low(noise(.62), 5200), 500) * np.interp(np.linspace(0, 1, int(.62 * SR)), [0, .15, .4, .55, .8, 1], [0, .5, .35, .9, .3, 0]) * (1 + .5 * np.sin(np.linspace(0, 60, int(.62 * SR)))), .42)
    save("patch", mix([(i * .06, kalimba(note(n), .9), .5) for i, n in enumerate([69, 74, 78, 81])], 1.1), .5)
    save("knit", mix([(0, high(noise(.025), 1800) * env(int(.025 * SR), .0005, 160), 1), (.055, sweep(1700, 1500, .03) * env(int(.03 * SR), .0005, 130), .5)], .1), .32)
    for i in range(5):
        ns = [[74, 81], [74, 78, 81], [74, 78, 81, 86], [74, 78, 81, 86, 90], [74, 78, 81, 86, 90, 93, 98]][i]
        save(f"reveal{i}", mix([(k * .07, kalimba(note(n), 1.6), .5) for k, n in enumerate(ns)] + [(len(ns) * .07, kalimba(note(ns[-1] - 12), 1.5), .4)], 2.0), .6)
    save("win", mix([(a, kalimba(note(n), 1.6), .5) for a, n in [(0, 74), (.13, 78), (.26, 81), (.39, 86), (.62, 83), (.75, 86), (.88, 90), (.88, 74), (.88, 62)]] + [(.88, pluck(note(50), 1.6), .5)], 2.6), .7)
    save("lose", mix([(a, kalimba(note(n), 1.6, .4), .5) for a, n in [(0, 74), (.22, 71), (.44, 69), (.72, 62), (.72, 65)]], 2.3), .55)
    save("boss", mix([(0, pluck(note(38), 1.5, .7), .9), (.28, pluck(note(38), 1.5, .7), .9), (.56, pluck(note(41), 1.6, .8), 1), (.56, sweep(110, 45, .6) * env(int(.6 * SR), .003, 6), .8)], 2.0), .75)
    save("shield", mix([(0, kalimba(note(83), .9, .3), .5), (.03, kalimba(note(90), .9, .3), .4), (0, high(noise(.12), 3000) * env(int(.12 * SR), .002, 30), .3)], 1.0), .5)
    save("friend", mix([(0, sweep(620, 980, .07) * env(int(.07 * SR), .004, 26), .8), (.07, sweep(760, 1180, .08) * env(int(.08 * SR), .004, 26), .7)], .17), .34)
    save("land", mix([(0, sweep(200, 70, .18) * env(int(.18 * SR), .001, 22), 1), (0, low(noise(.12), 1600) * env(int(.12 * SR), .001, 34), .8)], .2), .5)
    save("level", mix([(i * .07, kalimba(note(n), 1.2), .5) for i, n in enumerate([69, 73, 76, 81, 85, 88])], 1.6), .55)
    save("munch", mix([(i * .11, low(noise(.05), 1500) * env(int(.05 * SR), .001, 60), .9) for i in range(3)] + [(.34, sweep(500, 900, .1) * env(int(.1 * SR), .005, 22), .5)], .46), .5)
    save("purr", low(noise(.9), 260) * (.55 + .45 * np.sin(2 * np.pi * 24 * t_(.9))) * np.sin(np.linspace(0, np.pi, int(.9 * SR))) ** .7, .5)

# --- music: each track is a small score. chords per bar, a melody in scale steps -------------
SC = {"maj": [0, 2, 4, 5, 7, 9, 11], "min": [0, 2, 3, 5, 7, 8, 10], "dor": [0, 2, 3, 5, 7, 9, 10], "lyd": [0, 2, 4, 6, 7, 9, 11], "mix": [0, 2, 4, 5, 7, 9, 10], "har": [0, 2, 3, 5, 7, 8, 11], "phr": [0, 1, 4, 5, 7, 8, 10]}
def deg(root, scale, d): o, k = divmod(d, 7); return root + 12 * o + SC[scale][k]
def track(name, bpm, root, scale, chords, melody, lead, drums, swing=.0, bass_oct=-2, arp=True, arp_gain=.16):
    beat = 60 / bpm; bars = len(chords); L = bars * 4 * beat; tail = 2.5; y = np.zeros((int((L + tail) * SR), 2))
    def put(at, x, g, pan=0.0):
        i = int((at + rng.uniform(0, .006)) * SR); e = min(len(y), i + len(x)); y[i:e, 0] += x[:e - i] * g * (1 - max(0, pan)); y[i:e, 1] += x[:e - i] * g * (1 + min(0, pan))
    for b, c in enumerate(chords):
        s = b * 4 * beat
        for q, g in ([(0, .5), (2, .34)] if drums < 2 else [(0, .5), (1.5, .3), (2, .4), (3.5, .28)]):
            put(s + q * beat, pluck(note(deg(root, scale, c) + 12 * bass_oct + 12), 1.4, .15), g * .8)
        if arp:
            for i in range(8):
                put(s + (i * .5 + (swing if i % 2 else 0)) * beat, pluck(note(deg(root, scale, c + [0, 2, 4, 7, 4, 2, 4, 2][i])), .9, .35), arp_gain * (1.1 if i % 4 == 0 else .8), .45 if i % 2 else -.45)
        if drums:
            for i in range(8):
                h = high(noise(.045), 5000) * env(int(.045 * SR), .001, 90)
                put(s + (i * .5 + (swing if i % 2 else 0)) * beat, h, .05 if i % 2 else .03, .3)
            for q in ([0, 2] if drums == 1 else [0, 1.5, 2, 3]):
                put(s + q * beat, sweep(120, 48, .16) * env(int(.16 * SR), .001, 22), .5)
            for q in [1, 3]:
                put(s + q * beat, low(noise(.09), 2600) * env(int(.09 * SR), .001, 45), .13)
    at = 0.0
    for d, ln in melody:
        if d is not None:
            f = note(deg(root + 12, scale, d))
            put(at * beat, lead(f), .3, .08); put((at + .75) * beat, lead(f), .055, -.6)
        at += ln
    assert at <= bars * 4 + .01, (name, at, bars * 4)
    # fold the ringing tail onto the start, so the loop has no seam
    n = int(L * SR); out = y[:n].copy(); r = y[n:]; out[:len(r)] += r
    save(name, np.tanh(out * 1.1), .62, "ogg"); print(name, round(L, 1), "s")
def m(s):  # "4 2:.5 - 7:2" -> steps with lengths in beats
    o = []
    for w in s.split():
        a, _, b = w.partition(":"); o.append((None if a == "-" else int(a), float(b or 1)))
    return o
def music(which=None):
    kal = lambda f: kalimba(f, 1.5); box = lambda f: kalimba(f * 2, 1.6, .5); pl = lambda f: pluck(f, 1.1, .8)
    T = {
    "home": lambda: track("home", 84, 62, "maj", [0, 5, 3, 4, 0, 5, 3, 4, 5, 2, 3, 0, 3, 2, 1, 4],
        m("4:1.5 2:.5 4 7 6:1.5 5:.5 4:2 3:1.5 4:.5 5 3 1:3 -  4:1.5 2:.5 4 7 9:1.5 8:.5 7:2 5 7 5 3 4:3 -  7:1.5 6:.5 5 4 6:1.5 5:.5 4:2 5:1.5 4:.5 3 2 4:3 -  5 3 5 7 6 4 2:2 3 1 3 5 4:3 -"), kal, 0, .06),
    "meadow": lambda: track("meadow", 116, 62, "maj", [0, 0, 3, 4, 0, 5, 3, 4, 5, 3, 0, 4, 5, 3, 4, 4],
        m("4:.5 4:.5 7 4 2 4:.5 5:.5 4:.5 2:.5 0:2 3:.5 3:.5 5 7 5 4:.5 3:.5 1 4:2 4:.5 4:.5 7 9 7 7:.5 6:.5 5 4:2 3:.5 4:.5 5 3 1 4:3 -  9 7:.5 9:.5 7 5 5 3:.5 5:.5 7:2 4 2:.5 4:.5 7 4 6:.5 5:.5 4 1:2 9 7:.5 9:.5 7 5 7 5:.5 3:.5 5:2 4 5 6 8 7:.5 6:.5 4:2 -"), kal, 1, .05),
    "attic": lambda: track("attic", 104, 57, "dor", [0, 3, 0, 4, 0, 3, 5, 4, 2, 6, 3, 0, 5, 3, 4, 4],
        m("0:.5 2:.5 4:1.5 6:.5 4 3:.5 5:.5 7:2 5 4:.5 2:.5 0 2 4 1:3 -  0:.5 2:.5 4:1.5 7:.5 6 5:.5 3:.5 5:2 7 9 7 5 7 6:2.5 4:.5 -  6:1.5 4:.5 2 4 8:1.5 6:.5 5:2 7:1.5 5:.5 3 5 4:3 -  5 7 9:2 7 5 3:2 4:.5 6:.5 8 6 4 1:3 -"), box, 1, .16),
    "winter": lambda: track("winter", 112, 60, "maj", [0, 4, 5, 3, 0, 4, 3, 4, 5, 2, 3, 0, 3, 0, 1, 4],
        m("7:.5 7:.5 7 9 7 6:1.5 4:.5 1:2 5:.5 5:.5 5 7 5 3:2 - - 7:.5 7:.5 7 9 11 8:1.5 6:.5 4:2 5 3 5 7 6:3 -  9 7 5 7 6:1.5 4:.5 2:2 5 7 5 3 4:3 -  5:.5 7:.5 10 7 5 4:.5 7:.5 9 7:2 3 5 8 5 6:3 -"), box, 1, .08),
    "beach": lambda: track("beach", 108, 65, "maj", [0, 3, 0, 4, 0, 3, 4, 0, 5, 3, 0, 4, 5, 3, 4, 4],
        m("4 2:.5 4:1.5 7 5:1.5 3:.5 5:2 4 2:.5 4:1.5 2 1:3 -  4 2:.5 4:1.5 7 9:1.5 7:.5 5:2 6:.5 5:.5 4 1 3 2:3 -  7:1.5 9:.5 7 5 5 3:.5 5:1.5 7 4:1.5 2:.5 4 7 6:3 -  9:1.5 7:.5 5 7 5 3:.5 5:1.5 3 4 6 8 6 4:3 -"), kal, 1, .1),
    "bakery": lambda: track("bakery", 122, 60, "maj", [0, 5, 3, 4, 0, 5, 1, 4, 3, 0, 1, 4, 3, 0, 4, 0],
        m("7:.5 6:.5 7 4 2 7:.5 6:.5 7 9:2 5:.5 4:.5 5 3 1 4:2 6 -  7:.5 6:.5 7 4 2 9:.5 8:.5 9 7:2 5:.5 6:.5 7 5 3 4:3 -  5:.5 7:.5 10 7 5 4:.5 7:.5 9 7:2 3:.5 5:.5 8 5 3 6:3 -  5:.5 7:.5 10 7 5 4 2 7:2 6:.5 5:.5 4 1 6 7:3 -"), box, 1, .12),
    "hollow": lambda: track("hollow", 100, 57, "har", [0, 0, 3, 4, 0, 5, 3, 4, 3, 0, 4, 0, 5, 3, 4, 4],
        m("0:.5 2:.5 4 7:1.5 6:.5 7 4 2:2 3:.5 5:.5 7 5:1.5 3:.5 4:3 -  0:.5 2:.5 4 7:1.5 9:.5 7 5 4:2 3 5:.5 3:.5 1 3 4:3 -  7 5 3:.5 5:.5 7 4 2 0:2 6 4 1:.5 4:.5 6 7:3 -  9 7 5:.5 7:.5 9 7 5 3:2 4:.5 6:.5 8 6 4 6:3 -"), pl, 1, .16),
    "toybox": lambda: track("toybox", 126, 62, "maj", [0, 4, 0, 4, 3, 0, 1, 4, 0, 4, 5, 3, 0, 4, 4, 0],
        m("4 4:.5 5:.5 4 2 1 1:.5 2:.5 1 -1 0 2 4 7 6:2 4 -  5 5:.5 6:.5 7 5 4 4:.5 5:.5 4 2 3 2 1 3 4:3 -  4:.5 4:.5 4 7 4 6:.5 6:.5 6 4:2 7:.5 7:.5 7 9 7 5:3 -  7 4:.5 7:.5 9 7 6 4:.5 6:.5 8 6 4 6 8 6 7:3 -"), box, 1),
    "desert": lambda: track("desert", 106, 62, "phr", [0, 0, 1, 0, 0, 3, 1, 0, 3, 3, 0, 0, 5, 1, 0, 0],
        m("4:1.5 3:.5 2:.5 1:.5 0 2:.5 3:.5 4 4:2 5:1.5 4:.5 3:.5 2:.5 1 2:3 -  4:1.5 3:.5 2:.5 1:.5 0 5:.5 6:.5 7 5:2 5:.5 4:.5 3 1:.5 2:.5 1 0:3 -  7:1.5 6:.5 5:.5 6:.5 7 5:.5 4:.5 3 5:2 4:1.5 3:.5 2:.5 3:.5 4 2:3 -  7:.5 8:.5 7 5 4 5:.5 4:.5 3 1:2 2:.5 1:.5 0 2 1 0:3 -"), pl, 2, .06),
    "sky": lambda: track("sky", 96, 65, "lyd", [0, 1, 0, 1, 5, 4, 1, 4, 0, 1, 5, 2, 3, 0, 1, 4],
        m("4:2 7 6 8:2 5:2 7:1.5 6:.5 4 2 5:3 -  7:2 9 7 6:2 4:2 5:1.5 6:.5 8 5 6:3 -  7:2 9 11 8:2 5:2 7:1.5 5:.5 7 9 6:3 -  5 7 9 10 9:2 7:2 8 5 3 5 6:3 -"), kal, 1),
    "stars": lambda: track("stars", 92, 59, "dor", [0, 3, 0, 6, 2, 3, 5, 4, 0, 3, 2, 6, 3, 5, 6, 0],
        m("4:1.5 7:.5 9:2 7 5 3:2 4:1.5 2:.5 0 2 6:3 -  6:1.5 8:.5 9:2 7 5 7:2 9:1.5 7:.5 5 7 8:3 -  11:1.5 9:.5 7 9 7 5:.5 7:.5 10:2 9:1.5 8:.5 6 4 6:3 -  7 5 3 5 9 7 5:2 8 6 4 6 7:3 -"), box, 1),
    "daily": lambda: track("daily", 130, 64, "mix", [0, 0, 6, 3, 0, 0, 6, 4, 3, 3, 0, 0, 6, 3, 4, 4],
        m("4:.5 4:.5 7 4:.5 2:.5 4 5:.5 4:.5 2 0:2 6:.5 6:.5 8 6 4 5 7:.5 5:.5 3:2  4:.5 4:.5 7 4:.5 2:.5 4 7:.5 9:.5 7 4:2 6 8:.5 6:.5 4 6 4:.5 6:.5 8 6:2  10 7:.5 10:.5 12 10 7 10:.5 12:.5 10:2 9 7:.5 9:.5 11 9 7 4 7:2  8 6 8 10 7 5 3 5 6:.5 8:.5 6:.5 4:.5 6 8 11:3 -"), kal, 2, .05),
    "boss": lambda: track("boss", 138, 50, "min", [0, 0, 5, 4, 0, 0, 5, 6, 3, 3, 0, 0, 5, 5, 4, 4],
        m("7:.5 7:.5 9 7:.5 6:.5 4 7:.5 7:.5 9 11 9 9:.5 7:.5 5 7 9 8:3 -  7:.5 7:.5 9 7:.5 6:.5 4 7:.5 9:.5 11 9 7 12:.5 11:.5 9 7 9 8:.5 10:.5 13:2 -  10:1.5 9:.5 7 5 7:2 5:2 11:1.5 9:.5 7 4 7:3 -  9:.5 9:.5 12 9 7 9:.5 7:.5 5 9:2 8 6 4 6 8:3 -"), pl, 2, 0, -1, True, .2),
    "last": lambda: track("last", 146, 52, "har", [0, 0, 3, 4, 0, 5, 3, 4, 5, 5, 0, 0, 3, 3, 4, 4],
        m("7:.5 7:.5 9 11 9 7:.5 6:.5 7 4:2 5:.5 5:.5 7 10 7 8:.5 6:.5 4 6:2  7:.5 7:.5 9 11 14 12:.5 11:.5 9 7:2 10:.5 9:.5 7 5 7 8:3 -  9:1.5 12:.5 14 12 9 7 5:2 11:1.5 9:.5 7 9 11:3 -  10 7:.5 10:.5 12 10 7 5 3:2 8:.5 9:.5 10 11 13 11:3 -"), pl, 2, 0, -1, True, .22),
    }
    for k, f in T.items():
        if which is None or which == k: f()
a = sys.argv[1:] or ["sfx", "home", "meadow", "attic", "winter", "boss", "beach", "bakery", "hollow", "toybox", "desert", "sky", "stars", "last", "daily"]
for x in a:
    sfx() if x == "sfx" else music(x)
