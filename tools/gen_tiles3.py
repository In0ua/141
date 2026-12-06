from PIL import Image
import random, os
O = os.path.join(os.path.dirname(__file__), '..', 'assets', 'sprites') + '/'
SPINES = [((40, 44, 70), (52, 58, 88)), ((92, 34, 38), (112, 46, 48)), ((38, 62, 46), (50, 78, 58)), ((78, 54, 36), (96, 68, 46))]
GOLD = (150, 122, 64); DARK = (20, 14, 18); PAGE = (226, 214, 186); PAGE2 = (196, 182, 150)


def book_tile(seed, top=False):
    im = Image.new('RGBA', (16, 16)); p = im.load(); r = random.Random(seed)
    y = 0
    while y < 16:
        h = r.choice([4, 5, 6])
        c0, c1 = r.choice(SPINES)
        sh = r.randint(-1, 1)
        for yy in range(y, min(16, y + h)):
            for x in range(16):
                c = c1 if yy == y + 1 else c0
                if yy == y + h - 1: c = DARK
                if (x + sh * 3) % 8 in (2, 3) and yy not in (y, y + h - 1): c = GOLD if (x + sh * 3) % 8 == 2 else tuple(v * 3 // 4 for v in GOLD)
                p[x, yy] = c
            if yy == y and top and y == 0:
                for x in range(16): p[x, yy] = PAGE
        y += h
    if top:
        for x in range(16):
            p[x, 0] = PAGE; p[x, 1] = PAGE2 if x % 3 else PAGE; p[x, 2] = DARK
    return im


def floor_tile(top=False):
    im = Image.new('RGBA', (16, 16)); p = im.load(); r = random.Random(5)
    for y in range(16):
        for x in range(16):
            band = (y // 4) % 2
            off = 6 if band else 0
            c = (78, 46, 34) if band else (86, 52, 38)
            if y % 4 == 3 or (x + off) % 16 == 0: c = (42, 24, 20)
            elif r.random() < 0.06: c = (98, 62, 44)
            p[x, y] = c
    if top:
        for x in range(16):
            p[x, 0] = (150, 40, 44); p[x, 1] = (120, 30, 36); p[x, 2] = (196, 160, 74) if x % 4 == 1 else (120, 30, 36); p[x, 3] = (42, 24, 20)
    return im


def chest_tile(top=False):
    im = Image.new('RGBA', (16, 16)); p = im.load(); r = random.Random(9)
    for y in range(16):
        for x in range(16):
            c = (70, 40, 30)
            if x in (0, 15) or y in (0, 15): c = (40, 22, 18)
            elif x in (1, 14) or y in (1, 14): c = (96, 58, 40) if (x == 1 or y == 1) else (54, 30, 24)
            elif r.random() < 0.08: c = (80, 48, 34)
            p[x, y] = c
    p[7, 7] = (180, 146, 70); p[8, 7] = (180, 146, 70); p[7, 8] = (120, 96, 50); p[8, 8] = (120, 96, 50)
    if top:
        for x in range(16):
            p[x, 0] = (150, 100, 64); p[x, 1] = (122, 78, 50); p[x, 2] = (98, 60, 40); p[x, 3] = (36, 20, 16)
    return im


if __name__ == '__main__':
    chest_tile(True).save(O + 'tile_chest_top.png')
    chest_tile().save(O + 'tile_chest.png')
    book_tile(1, True).save(O + 'tile_book_top.png')
    book_tile(2).save(O + 'tile_book.png')
    floor_tile(True).save(O + 'tile_floor_top.png')
    floor_tile().save(O + 'tile_floor.png')
