"""Generates all game sounds and music procedurally (original, CC0).
Run: python3 tools/gen_sfx.py  -> writes assets/sfx/*.wav"""
import math, os, random, struct, wave

SR = 22050
OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "sfx")
random.seed(7)

def write(name, samples):
    os.makedirs(OUT, exist_ok=True)
    with wave.open(os.path.join(OUT, name + ".wav"), "w") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes(b"".join(struct.pack("<h", int(max(-1, min(1, s)) * 30000)) for s in samples))

def env(i, n, a=0.01, r=0.3):
    t = i / SR; dur = n / SR
    if t < a: return t / a
    return max(0.0, 1 - (t - a) / max(1e-4, dur - a)) ** (1 / max(r, 1e-3) * 0.3 + 1)

def tone(freq0, freq1, dur, wave_="sq", vol=0.4, noise=0.0):
    n = int(SR * dur); out = []; ph = 0.0
    for i in range(n):
        f = freq0 + (freq1 - freq0) * i / n
        ph += f / SR
        if wave_ == "sq": v = 1 if (ph % 1) < 0.5 else -1
        elif wave_ == "tri": v = 4 * abs((ph % 1) - 0.5) - 1
        else: v = math.sin(2 * math.pi * ph)
        v = v * (1 - noise) + (random.random() * 2 - 1) * noise
        out.append(v * vol * env(i, n))
    return out

def noise(dur, vol=0.4, lp=0.2):
    n = int(SR * dur); out = []; y = 0.0
    for i in range(n):
        y += lp * ((random.random() * 2 - 1) - y)
        out.append(y * vol * 3 * env(i, n))
    return out

def mix(*parts):
    n = max(len(p) for p in parts); out = [0.0] * n
    for p in parts:
        for i, v in enumerate(p): out[i] += v
    return out

write("jump", tone(300, 700, 0.15, "sq", 0.25))
write("throw", noise(0.12, 0.5, 0.5))
write("big_throw", mix(noise(0.35, 0.5, 0.08), tone(180, 90, 0.35, "tri", 0.3)))
write("freeze", mix(tone(1400, 2200, 0.25, "sin", 0.25), tone(2100, 2900, 0.25, "sin", 0.15)))
write("hit", mix(noise(0.15, 0.6, 0.3), tone(220, 80, 0.15, "sq", 0.2)))
write("hurt", tone(400, 120, 0.35, "sq", 0.3, 0.2))
write("melt", noise(0.5, 0.35, 0.05))
write("pickup", mix(tone(880, 880, 0.08, "sq", 0.2), [0] * int(SR * 0.07) + tone(1320, 1320, 0.12, "sq", 0.2)))
write("charge", tone(200, 600, 0.9, "tri", 0.15))
write("extinguish", mix(noise(0.8, 0.6, 0.15), tone(500, 100, 0.8, "sin", 0.2)))
write("boss_hit", mix(tone(160, 60, 0.4, "sq", 0.35), noise(0.3, 0.4, 0.2)))
# Short fanfares (original note sequences)
def seq(notes, step, w="sq", vol=0.25):
    out = []
    for m in notes:
        out += tone(440 * 2 ** ((m - 69) / 12), 440 * 2 ** ((m - 69) / 12), step, w, vol) if m else [0.0] * int(SR * step)
    return out
write("win", seq([72, 76, 79, 84, 0, 79, 84], 0.14))
write("lose", seq([67, 63, 60, 55], 0.22, "tri", 0.35))

# Музыка теперь в tools/gen_music.py

# Looping wind ambience
w = []
y = 0.0
L = int(SR * 4.0)
for i in range(L):
    lp = 0.015 + 0.01 * math.sin(i / SR * 2.1)
    y += lp * ((random.random() * 2 - 1) - y)
    w.append(y * 2.2 * (0.7 + 0.3 * math.sin(i / SR * math.pi * 0.5) ** 2))
# crossfade ends for seamless loop
F = int(SR * 0.3)
for i in range(F):
    a = i / F
    w[i] = w[i] * a + w[L - F + i] * (1 - a)
write("wind", w[: L - F])

# Cutscene sounds
write("clock", mix(tone(880, 870, 0.9, "sin", 0.3), tone(1320, 1300, 0.9, "sin", 0.12), tone(440, 438, 1.2, "sin", 0.15)))
write("crash", mix(noise(0.7, 0.8, 0.6), tone(3000, 1500, 0.4, "sin", 0.1), noise(0.5, 0.4, 0.9)))
write("laugh", seq([45, 0, 44, 0, 43, 0, 41], 0.12, "sq", 0.2))
write("squeak", tone(2400, 3200, 0.12, "sin", 0.15))
print("done")
