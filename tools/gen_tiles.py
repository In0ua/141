"""Generates the seamless 16x16 pixel tiles and small pixel props (CC0, original).
Run: python3 tools/gen_tiles.py  -> assets/sprites/*.png"""
from PIL import Image
import random, os
O = os.path.join(os.path.dirname(__file__), '..', 'assets', 'sprites') + '/'
random.seed(3)
MORTAR = (34, 29, 33); S0 = (58, 50, 54); S1 = (78, 68, 70); S2 = (99, 88, 86); S3 = (124, 112, 106)
SN0 = (244, 248, 255); SN1 = (214, 226, 246); SN2 = (168, 186, 220); SN3 = (122, 140, 182)
IC0 = (226, 246, 255); IC1 = (164, 214, 246); IC2 = (110, 168, 222); IC3 = (70, 112, 170)

def new(w=16, h=16): return Image.new('RGBA', (w, h), (0, 0, 0, 0))
def bricks(im, seed=0):
    r = random.Random(seed); px = im.load()
    for y in range(16):
        for x in range(16):
            row = y // 8
            off = 4 if row % 2 else 0
            if y % 8 == 7 or (x + off) % 8 == 7:
                px[x, y] = MORTAR; continue
            c = S1
            ly, lx = y % 8, (x + off) % 8
            if ly == 0 or lx == 0: c = S2
            if ly == 6 or lx == 6: c = S0
            if r.random() < 0.08: c = S0 if c != S0 else S1
            px[x, y] = c
    return im
def save(im, name): im.save(O + name + '.png')

save(bricks(new(), 1), 'tile_stone')
t = bricks(new(), 2); p = t.load()
for x in range(16): p[x, 0] = S3; p[x, 1] = S2 if p[x, 1] != MORTAR else S2
save(t, 'tile_stone_top')

def cap(kind, end):
    """Snow / ice cap over bricks. end: m(iddle) l(eft) r(ight) s(ingle)."""
    t = bricks(new(), 5 if kind == 'snow' else 7); p = t.load()
    cols = (SN0, SN1, SN2, SN3) if kind == 'snow' else (IC0, IC1, IC2, IC3)
    for x in range(16):
        depth = 5 + (1 if (x * 7) % 5 == 0 else 0) + (1 if kind == 'ice' else 0)
        if end in 'ls' and x < 2: depth -= 2 - x
        if end in 'rs' and x > 13: depth -= x - 13
        for y in range(depth + 1):
            if y == 0:
                if (end in 'ls' and x == 0) or (end in 'rs' and x == 15): continue
                c = cols[0]
            elif y < depth - 2: c = cols[0] if (x + y) % 6 else cols[1]
            elif y < depth: c = cols[1]
            else: c = cols[2]
            p[x, y] = c
        p[x, depth + 1] = cols[3] if kind == 'ice' else S0
    if kind == 'ice':
        for x in (3, 4, 5, 10):
            p[x, 1] = (255, 255, 255)
    return t
for kind in ('snow', 'ice'):
    for end in 'mlrs':
        save(cap(kind, end), f'tile_{kind}_{end}')

# packed snow step (16x16) and snowdrift pieces
def packed(top=False):
    t = new(); p = t.load(); r = random.Random(11 if top else 12)
    for y in range(16):
        for x in range(16):
            if top:
                # rounded top
                inset = [4, 2, 1, 1, 0, 0][y] if y < 6 else 0
                if x < inset or x > 15 - inset: continue
            c = SN1
            if y % 5 == 0 and not top: c = SN2
            if r.random() < 0.1: c = SN0
            if x == 0 or x == 15: c = SN2
            if y == 15: c = SN3
            p[x, y] = c
    if top:
        for x in range(3, 13): p[x, 1 if 4 <= x <= 11 else 2] = SN0
    return t
save(packed(), 'drift_mid')
save(packed(True), 'drift_top')
blk = new(); p = blk.load()
for y in range(16):
    for x in range(16):
        c = SN1
        if y in (0, 1): c = SN0
        if x in (0, 15) or y == 15: c = SN3
        elif x == 1 or y == 14: c = SN2
        if (x, y) in [(5, 6), (6, 6), (10, 10), (11, 9)]: c = SN2
        p[x, y] = c
save(blk, 'snow_block')

# snowman checkpoint (16x24): plain and lit (scarf + coal eyes + glow)
def snowman(active):
    t = new(16, 24); p = t.load()
    def disc(cx, cy, r):
        for y in range(24):
            for x in range(16):
                d = (x - cx) ** 2 + (y - cy) ** 2
                if d <= r * r:
                    p[x, y] = SN3 if d > (r - 1) ** 2 else (SN1 if x > cx + 1 or y > cy + 1 else SN0)
    disc(7.5, 18, 5.5); disc(7.5, 9.5, 4)
    for x in range(5, 11): p[x, 5] = (40, 34, 38)
    for x in range(6, 10):
        for y in range(1, 5): p[x, y] = (40, 34, 38)
    p[6, 9] = p[9, 9] = (30, 26, 30)
    p[10, 10] = (240, 140, 40)
    if active:
        for x in range(4, 12): p[x, 13] = (200, 40, 50)
        p[10, 14] = p[10, 15] = (200, 40, 50)
        p[7, 17] = p[7, 19] = (30, 26, 30)
    return t
save(snowman(False), 'snowman')
save(snowman(True), 'snowman_on')

# walnut (8x8), golden Krakatuk (12x12), small crown (10x8)
def nut(size, base, light, dark):
    t = new(size, size); p = t.load(); c = (size - 1) / 2
    for y in range(size):
        for x in range(size):
            d = ((x - c) / (size / 2)) ** 2 + ((y - c) / (size / 2 * 0.92)) ** 2
            if d <= 1.0:
                col = base
                if d > 0.7: col = dark
                elif x < c and y < c: col = light
                if x == int(c) and 1 < y < size - 2: col = dark
                p[x, y] = col
    return t
save(nut(8, (150, 100, 52), (196, 146, 84), (92, 58, 30)), 'walnut')
save(nut(12, (232, 182, 50), (255, 232, 130), (150, 100, 20)), 'krakatuk')
cr = new(10, 8); p = cr.load()
for x in range(10):
    for y in range(4, 8): p[x, y] = (226, 176, 48) if y < 7 else (150, 100, 20)
for x in (0, 4, 5, 9):
    for y in range(1, 4): p[x, y] = (240, 200, 80)
p[2, 5] = (210, 40, 60); p[7, 5] = (60, 120, 220)
save(cr, 'crown_pickup')
print('tiles ok')
