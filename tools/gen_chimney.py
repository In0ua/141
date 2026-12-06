from PIL import Image
import random, os
O = os.path.join(os.path.dirname(__file__), '..', 'assets', 'sprites') + '/'

MORTAR = (58, 30, 34); B0 = (96, 42, 38); B1 = (136, 62, 50); B2 = (170, 88, 66)
CAP0 = (52, 48, 60); CAP1 = (84, 80, 96); CAP2 = (118, 114, 132)
SOOT = (30, 22, 26); OUT = (22, 16, 22)
SN0 = (244, 248, 255); SN1 = (214, 226, 246); SN2 = (168, 186, 220)
W, H = 32, 48


def body(lit):
    im = Image.new('RGBA', (W, H), (0, 0, 0, 0)); p = im.load(); r = random.Random(7)
    for y in range(8, H):
        for x in range(3, W - 3):
            off = 4 if ((y - 8) // 5) % 2 else 0
            ly, lx = (y - 8) % 5, (x - 3 + off) % 9
            if ly == 4 or lx == 8:
                c = MORTAR
            else:
                c = B1
                if ly == 0 or lx == 0: c = B2
                if ly == 3 or lx == 7: c = B0
                if r.random() < 0.07: c = B0
            if x in (3, 4) or y > H - 4: c = tuple(v * 3 // 4 for v in c)
            p[x, y] = c
        p[3, y] = OUT; p[W - 4, y] = OUT
    for y in range(9, 20):
        for x in range(4, W - 4):
            if r.random() < 0.55 - (y - 9) * 0.05:
                p[x, y] = SOOT
    for y in range(2, 9):
        for x in range(1, W - 1):
            c = CAP1
            if y == 2: c = CAP2
            if y >= 7: c = CAP0
            if x in (1, W - 2): c = OUT
            p[x, y] = c
    for x in range(1, W - 1):
        p[x, 1] = OUT; p[x, 9] = OUT
    for x in range(6, W - 6):
        for y in range(2, 5):
            p[x, y] = (14, 8, 10)
    if lit:
        for x in range(6, W - 6):
            p[x, 4] = (255, 150, 40); p[x, 3] = (255, 210, 90)
        for x in range(6, W - 6, 3):
            p[x, 5] = (220, 90, 30)
        for y in range(10, H - 3):
            for x in range(4, W - 4):
                if (x + y) % 11 == 0 and y < 20:
                    p[x, y] = (150, 60, 40)
    else:
        for x in range(0, W):
            top = 0 if (x * 7) % 5 in (0, 1) else 1
            for y in range(top, 4):
                p[x, y] = SN0 if y < 3 else SN1
            p[x, 4] = SN2 if p[x, 4][3] else p[x, 4]
        for i, x in enumerate(range(5, W - 5, 6)):
            for y in range(9, 9 + 2 + (i % 3)):
                p[x, y] = SN1 if y < 10 else SN2
    return im


if __name__ == '__main__':
    body(True).save(O + 'chimney_on.png')
    body(False).save(O + 'chimney_off.png')
