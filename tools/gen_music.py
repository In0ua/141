"""Музыка игры, синтез с нуля. Мелодии: «Щедрик» Леонтовича (1916), «Jingle Bells» Пирпонта (1857)
и темы из «Щелкунчика» Чайковского (1892) — общественное достояние; мрачные аранжировки написаны здесь.
Запуск: python3 tools/gen_music.py (нужен numpy) -> assets/sfx/music_*.wav"""
import os, wave
import numpy as np

SR = 22050
OUT = os.path.join(os.path.dirname(__file__), '..', 'assets', 'sfx')
rng = np.random.default_rng(3)


def hz(m):
    return 440.0 * 2 ** ((m - 69) / 12)


def t_(d):
    return np.arange(int(SR * d)) / SR


def mbox(m, d, vol=0.3):
    t = t_(d + 0.8); f = hz(m)
    s = np.sin(2 * np.pi * f * t) + 0.35 * np.sin(2 * np.pi * 2 * f * t) * np.exp(-t * 6) + 0.12 * np.sin(2 * np.pi * 4.1 * f * t) * np.exp(-t * 12)
    return vol * s * np.exp(-t * 3.2) * np.minimum(1, t / 0.003)


def bell(m, vol=0.25):
    t = t_(2.5); f = hz(m)
    s = sum(a * np.sin(2 * np.pi * f * r * t) * np.exp(-t * k) for r, a, k in [(1, 1, 1.4), (2.76, 0.5, 2.5), (5.4, 0.3, 4), (8.93, 0.15, 6)])
    return vol * s * np.minimum(1, t / 0.002)


def pluck(m, d, vol=0.35):
    t = t_(d + 0.3); f = hz(m)
    ph = (f * t) % 1
    s = (4 * np.abs(ph - 0.5) - 1) + 0.3 * np.sin(2 * np.pi * f * t)
    return vol * s * np.exp(-t * 5) * np.minimum(1, t / 0.004)


def pad(ms, d, vol=0.08):
    t = t_(d + 0.4)
    s = np.zeros_like(t)
    for m in ms:
        for det in (-0.12, 0.0, 0.11):
            f = hz(m + det)
            s += 2 * ((f * t) % 1) - 1
    y = np.zeros_like(s); a = 0.06; acc = 0.0
    for i in range(len(s)):
        acc += a * (s[i] - acc); y[i] = acc
    envl = np.minimum(1, t / 0.25) * np.clip((d + 0.4 - t) / 0.4, 0, 1)
    return vol * y * envl / max(1, len(ms))


def sleigh(vol=0.12):
    t = t_(0.12)
    n = rng.standard_normal(len(t))
    n = n - np.concatenate([[0], n[:-1]])
    return vol * n * np.exp(-t * 40) * (1 + 0.5 * np.sin(2 * np.pi * 5200 * t))


def kick(vol=0.6):
    t = t_(0.35)
    f = 45 + 80 * np.exp(-t * 30)
    return vol * np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t * 9)


def snare(vol=0.25):
    t = t_(0.2)
    n = rng.standard_normal(len(t))
    return vol * (n * np.exp(-t * 22) + 0.4 * np.sin(2 * np.pi * 190 * t) * np.exp(-t * 30))


def timp(m, vol=0.4):
    t = t_(1.2); f = hz(m)
    return vol * (np.sin(2 * np.pi * f * t) + 0.4 * np.sin(2 * np.pi * 1.5 * f * t)) * np.exp(-t * 3.5)


class Track:
    def __init__(self, length):
        self.n = int(SR * length); self.buf = np.zeros(self.n + SR * 4)

    def add(self, at, s):
        i = int(at * SR); self.buf[i:i + len(s)] += s[:max(0, len(self.buf) - i)]

    def render(self, name, gain_db=-1.0):
        b = self.buf.copy()
        for dly, g in [(0.19, 0.28), (0.31, 0.18), (0.47, 0.12)]:
            k = int(dly * SR); e = np.zeros_like(b); e[k:] = b[:-k] * g; b += e
        loop = b[:self.n].copy(); tail = b[self.n:]
        loop[:len(tail)] += tail[:self.n]
        loop /= np.max(np.abs(loop)) / (10 ** (gain_db / 20))
        pcm = (np.clip(loop, -1, 1) * 32000).astype('<i2')
        with wave.open(os.path.join(OUT, name + '.wav'), 'w') as w:
            w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes(pcm.tobytes())
        print(name, round(self.n / SR, 1), 's')


def carol(name, bpm, drums, bars=32):
    q = 60 / bpm; bar = 3 * q
    tr = Track(bars * bar)
    bass = [43, 41, 39, 38]
    for b in range(bars):
        t0 = b * bar
        o = 70 if b % 8 < 4 else 82
        for off, m, d in [(0, o, q), (q, o - 1, q / 2), (1.5 * q, o, q / 2), (2 * q, o - 3, q)]:
            tr.add(t0 + off, mbox(m, d, 0.28))
        if b >= 4:
            tr.add(t0, pluck(bass[b % 4], bar, 0.4))
            tr.add(t0 + 2 * q, pluck(bass[b % 4] + 12, q, 0.18))
        if b >= 8:
            up = [74, 72, 74, 70] if b % 2 == 0 else [77, 75, 77, 74]
            for off, m, d in zip([0, q, 1.5 * q, 2 * q], up, [q, q / 2, q / 2, q]):
                tr.add(t0 + off, mbox(m + 12, d, 0.12))
            tr.add(t0, pad([bass[b % 4] + 12, bass[b % 4] + 19, bass[b % 4] + 24], bar, 0.07))
        if b >= 12 and b % 2 == 0:
            tr.add(t0, bell(79 if b % 4 == 0 else 74, 0.16))
        if drums:
            tr.add(t0, kick(0.55)); tr.add(t0 + 2 * q, kick(0.35))
            tr.add(t0 + q, snare(0.18))
            if b % 4 == 3:
                for k in range(6):
                    tr.add(t0 + k * q / 2, snare(0.06 + k * 0.02))
            tr.add(t0, timp(bass[b % 4], 0.25))
    return tr


def jingle(name):
    bpm = 132; q = 60 / bpm; bar = 4 * q
    E, F, G, C, D = 63, 65, 67, 60, 62
    mel = [[(E, 1), (E, 1), (E, 2)], [(E, 1), (E, 1), (E, 2)], [(E, 1), (G, 1), (C, 1.5), (D, 0.5)], [(E, 4)],
           [(F, 1), (F, 1), (F, 1.5), (F, 0.5)], [(F, 1), (E, 1), (E, 1), (E, 0.5), (E, 0.5)], [(E, 1), (D, 1), (D, 1), (E, 1)], [(D, 2), (G, 2)],
           [(E, 1), (E, 1), (E, 2)], [(E, 1), (E, 1), (E, 2)], [(E, 1), (G, 1), (C, 1.5), (D, 0.5)], [(E, 4)],
           [(F, 1), (F, 1), (F, 1.5), (F, 0.5)], [(F, 1), (E, 1), (E, 1), (E, 0.5), (E, 0.5)], [(G, 1), (G, 1), (F, 1), (D, 1)], [(C, 4)]]
    chords = [[48, 55, 63], [48, 55, 63], [48, 55, 63], [48, 55, 63], [41, 56, 60], [48, 55, 63], [43, 59, 62], [43, 59, 62],
              [48, 55, 63], [48, 55, 63], [48, 55, 63], [48, 55, 63], [41, 56, 60], [48, 55, 63], [43, 59, 62], [48, 55, 63]]
    passes = 2
    tr = Track(passes * 16 * bar)
    for p in range(passes):
        for b in range(16):
            t0 = (p * 16 + b) * bar
            pos = 0.0
            for m, d in mel[b]:
                tr.add(t0 + pos * q, mbox(m + 12, d * q, 0.3))
                if p == 1:
                    tr.add(t0 + pos * q, mbox(m + 24, d * q, 0.08))
                pos += d
            ch = chords[b]
            tr.add(t0, pad([c + 12 for c in ch], bar, 0.07))
            for k in range(4):
                tr.add(t0 + k * q, pluck(ch[0] - (0 if k % 2 == 0 else -7), q, 0.32))
            for k in range(8):
                tr.add(t0 + k * q / 2, sleigh(0.1 if k % 2 == 0 else 0.06))
            if b % 4 == 0:
                tr.add(t0, bell(ch[0] + 36, 0.12))
    return tr


def march(name):
    bpm = 104; q = 60 / bpm; bar = 4 * q
    D = 62
    mel = [[(D, 1), (D + 3, 0.5), (D + 7, 0.5), (D + 12, 1), (D + 10, 1)], [(D + 8, 1.5), (D + 7, 0.5), (D + 5, 2)],
           [(D + 3, 1), (D + 5, 0.5), (D + 7, 0.5), (D + 8, 1), (D + 7, 1)], [(D + 5, 1), (D + 3, 1), (D + 2, 2)],
           [(D, 1), (D + 3, 0.5), (D + 7, 0.5), (D + 12, 1), (D + 15, 1)], [(D + 13, 1.5), (D + 12, 0.5), (D + 10, 2)],
           [(D + 8, 1), (D + 7, 1), (D + 5, 1), (D + 3, 1)], [(D + 2, 2), (D - 3, 1), (D, 1)]]
    roots = [38, 34, 36, 33, 38, 39, 34, 33]
    tr = Track(2 * 8 * bar)
    for p in range(2):
        for b in range(8):
            t0 = (p * 8 + b) * bar
            pos = 0.0
            for m, d in mel[b]:
                tr.add(t0 + pos * q, mbox(m + (12 if p else 0), d * q, 0.26))
                pos += d
            r = roots[b]
            tr.add(t0, pad([r + 12, r + 15, r + 19], bar, 0.08))
            for k in range(4):
                tr.add(t0 + k * q, pluck(r if k % 2 == 0 else r + 7, q, 0.34))
            tr.add(t0, timp(r, 0.35)); tr.add(t0 + 2 * q, timp(r, 0.22))
            tr.add(t0 + 3 * q + q / 2, snare(0.08)); tr.add(t0 + 3 * q + 3 * q / 4, snare(0.1))
            if p == 1 and b % 2 == 0:
                tr.add(t0, bell(r + 36, 0.12))
    return tr


def celesta(m, d, vol=0.22):
    t = t_(d + 0.6); f = hz(m)
    s = np.sin(2 * np.pi * f * t) + 0.25 * np.sin(2 * np.pi * 4 * f * t) * np.exp(-t * 18)
    return vol * s * np.exp(-t * 4.5) * np.minimum(1, t / 0.002)


def brass(m, d, vol=0.12):
    t = t_(d + 0.08); f = hz(m)
    s = np.zeros_like(t)
    for det in (-0.08, 0.07):
        s += 2 * ((hz(m + det) * t) % 1) - 1
    y = np.zeros_like(s); acc = 0.0
    a = 0.12
    for i in range(len(s)):
        acc += a * (s[i] - acc); y[i] = acc
    env = np.minimum(1, t / 0.03) * np.clip((d + 0.08 - t) / 0.08, 0, 1) * (0.8 + 0.2 * np.exp(-t * 6))
    return vol * y * env


def organ(ms, d, vol=0.07):
    t = t_(d + 0.3)
    s = np.zeros_like(t)
    for m in ms:
        f = hz(m)
        s += np.sin(2 * np.pi * f * t) + 0.5 * np.sin(2 * np.pi * 2 * f * t) + 0.3 * np.sin(2 * np.pi * 3 * f * t) + 0.2 * np.sin(2 * np.pi * 4 * f * t)
    env = np.minimum(1, t / 0.06) * np.clip((d + 0.3 - t) / 0.3, 0, 1)
    return vol * s * env / max(1, len(ms))


def seq(tr, t0, q, notes, inst, shift=0):
    pos = 0.0
    for m, d in notes:
        if m is not None:
            tr.add(t0 + pos * q, inst(m + shift, d * q))
        pos += d
    return pos


def boss_king():
    # Глава 1: «Марш» из «Щелкунчика», тяжёлая мрачная версия в соль миноре
    bpm = 120; q = 60 / bpm; bar = 4 * q
    G = 67
    call = [(G, 0.5), (None, 0.25), (G, 0.25), (G, 0.5), (G, 0.5), (G, 0.5), (G + 2, 0.5), (G + 3, 0.5), (G + 5, 0.5)]
    ans = [(G + 7, 1), (G + 5, 0.5), (G + 3, 0.5), (G + 2, 1), (None, 1)]
    call2 = [(G + 7, 0.5), (None, 0.25), (G + 7, 0.25), (G + 7, 0.5), (G + 7, 0.5), (G + 7, 0.5), (G + 8, 0.5), (G + 7, 0.5), (G + 5, 0.5)]
    ans2 = [(G + 3, 1), (G + 2, 0.5), (G, 0.5), (G - 1, 1), (G - 5, 1)]
    run = [(G - 5 + k, 0.25) for k in (0, 2, 3, 5, 7, 8, 10, 12)] + [(G + 7, 1), (G + 3, 1)]
    phrase = [call, ans, call2, ans2, call, ans, run, [(G, 2), (G - 5, 1), (G, 1)]]
    roots = [43, 43, 39, 38, 43, 36, 38, 43]
    tr = Track(2 * 8 * bar)
    for p in range(2):
        for b in range(8):
            t0 = (p * 8 + b) * bar
            seq(tr, t0, q, phrase[b], lambda m, d: brass(m - 12, d, 0.14))
            seq(tr, t0, q, phrase[b], lambda m, d: mbox(m, d, 0.12 if p == 0 else 0.18))
            r = roots[b]
            tr.add(t0, pad([r + 12, r + 15, r + 19], bar, 0.07))
            for k in range(4):
                tr.add(t0 + k * q, pluck(r if k % 2 == 0 else r + 7, q, 0.3))
            tr.add(t0, timp(r, 0.3)); tr.add(t0 + 2 * q, timp(r + 7, 0.18))
            tr.add(t0, kick(0.3)); tr.add(t0 + 2 * q, kick(0.2))
            tr.add(t0 + q, snare(0.08)); tr.add(t0 + 3 * q, snare(0.08))
            if b % 2 == 1:
                tr.add(t0 + 3.5 * q, snare(0.05)); tr.add(t0 + 3.75 * q, snare(0.07))
    return tr


def boss_queen():
    # Глава 2: «Танец Феи Драже» для Мышильды — челеста, пиццикато, колдовской гул
    bpm = 112; q = 60 / bpm; bar = 2 * q
    B, G, As, Fs, F, E, Ds = 71, 67, 70, 66, 65, 64, 63
    a = [[(B, 0.5), (G, 0.5), (B, 0.5), (As, 0.5)], [(Fs, 0.5), (G, 0.5), (Fs, 0.5), (F, 0.5)],
         [(E, 0.25), (E, 0.25), (E, 0.25), (Ds, 0.25), (E, 0.5), (None, 0.5)], [(None, 2)]]
    b2 = [[(m + 3, d) if m else (None, d) for m, d in bar_] for bar_ in a]
    run = [[(B + 12 - k, 0.25) for k in range(8)], [(B - k, 0.25) for k in range(8)]]
    order = a + a + b2 + run + [[(E, 1), (B - 12, 1)], [(None, 2)]] + a + [[(E + 12, 2)], [(None, 2)]]
    bass = [40, 47]
    tr = Track(2 * len(order) * bar)
    for p in range(2):
        for i, bb in enumerate(order):
            t0 = (p * len(order) + i) * bar
            seq(tr, t0, q, bb, lambda m, d: celesta(m + 12, d, 0.24))
            if p == 1:
                seq(tr, t0, q, bb, lambda m, d: celesta(m + 24, d, 0.07))
            for k in range(4):
                tr.add(t0 + k * q / 2, pluck(bass[k % 2] - (3 if i % 8 >= 6 else 0), q / 2, 0.26))
            if i % 4 == 0:
                tr.add(t0, pad([52, 55, 59, 64], 4 * bar, 0.05))
                tr.add(t0, timp(40, 0.2))
            tr.add(t0 + q, snare(0.03))
    return tr


def boss_king7():
    # Глава 3: «Вальс цветов» для Семиглавого короля — орган, колокола, вальс в ре миноре
    bpm = 168; q = 60 / bpm; bar = 3 * q
    D = 62
    mel = [[(D - 3, 3)], [(D, 3)], [(D + 3, 2), (D + 2, 1)], [(D, 3)],
           [(D + 7, 3)], [(D + 5, 2), (D + 3, 1)], [(D + 2, 3)], [(D - 1, 3)],
           [(D - 3, 3)], [(D, 3)], [(D + 3, 2), (D + 5, 1)], [(D + 7, 3)],
           [(D + 10, 2), (D + 8, 1)], [(D + 7, 2), (D + 5, 1)], [(D + 3, 2), (D + 2, 1)], [(D, 3)]]
    roots = [38, 38, 43, 38, 46, 43, 45, 45, 38, 38, 43, 46, 43, 45, 45, 38]
    tr = Track(2 * 16 * bar)
    for p in range(2):
        for b in range(16):
            t0 = (p * 16 + b) * bar
            seq(tr, t0, q, mel[b], lambda m, d: brass(m, d, 0.12))
            seq(tr, t0, q, mel[b], lambda m, d: mbox(m + 12, d, 0.1 if p == 0 else 0.16))
            r = roots[b]
            minor = r in (38, 43, 45) and r != 45
            third = 3 if minor else 4
            tr.add(t0, organ([r + 12, r + 12 + third, r + 19], bar, 0.08))
            tr.add(t0, pluck(r, q, 0.36))
            tr.add(t0 + q, pluck(r + 12 + third, q, 0.18)); tr.add(t0 + 2 * q, pluck(r + 19, q, 0.18))
            tr.add(t0, kick(0.22))
            if b % 4 == 0:
                tr.add(t0, bell(r + 36, 0.14)); tr.add(t0, timp(r, 0.3))
            if p == 1 and b % 2 == 1:
                tr.add(t0 + 2 * q, bell(r + 31, 0.08))
    return tr


if __name__ == '__main__':
    carol('music_carol', 138, False).render('music_carol')
    boss_king().render('music_boss')
    boss_queen().render('music_boss2')
    boss_king7().render('music_boss3')
    jingle('music_jingle').render('music_jingle')
    march('music_march').render('music_march')
