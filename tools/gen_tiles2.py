from PIL import Image
import random, os
O = os.path.join(os.path.dirname(__file__), '..', 'assets', 'sprites') + '/'
SN0 = (244, 248, 255); SN1 = (214, 226, 246); SN2 = (168, 186, 220)

def new(): return Image.new('RGBA', (16, 16), (0, 0, 0, 0))

def bricks(pal, seed, bw=8, bh=8):
    mortar, s0, s1, s2 = pal
    im = new(); px = im.load(); r = random.Random(seed)
    for y in range(16):
        for x in range(16):
            off = bw // 2 if (y // bh) % 2 else 0
            ly, lx = y % bh, (x + off) % bw
            if ly == bh - 1 or lx == bw - 1:
                px[x, y] = mortar; continue
            c = s1
            if ly == 0 or lx == 0: c = s2
            if ly == bh - 2 or lx == bw - 2: c = s0
            if r.random() < 0.08: c = s0 if c != s0 else s1
            px[x, y] = c
    return im

def snowcap(im, depth=4):
    p = im.load()
    for x in range(16):
        d = depth + (1 if (x * 5) % 7 == 0 else 0)
        for y in range(d):
            p[x, y] = SN0 if y < d - 2 else SN1
        p[x, d] = SN2
    return im

RED = ((40, 22, 24), (92, 44, 40), (122, 60, 50), (150, 82, 66))
im = bricks(RED, 1, 8, 4); im.save(O + 'tile_brick.png')

def shingles(seed):
    im = new(); p = im.load(); r = random.Random(seed)
    dark, mid, light, edge = (46, 36, 44), (74, 58, 66), (98, 78, 84), (30, 22, 28)
    for y in range(16):
        for x in range(16):
            row = y // 4; off = 2 if row % 2 else 0
            ly, lx = y % 4, (x + off) % 4
            c = mid
            if ly == 3: c = edge
            elif lx == 0: c = dark
            elif ly == 0: c = light
            if r.random() < 0.06: c = dark
            p[x, y] = c
    return im
shingles(2).save(O + 'tile_roof.png')
snowcap(shingles(3)).save(O + 'tile_roof_top.png')

CAS = ((26, 22, 34), (52, 48, 64), (70, 66, 84), (92, 88, 106))
bricks(CAS, 4, 8, 8).save(O + 'tile_castle.png')
snowcap(bricks(CAS, 5, 8, 8), 3).save(O + 'tile_castle_top.png')
