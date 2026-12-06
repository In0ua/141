# Рисует пиксельный снежный шар для главного меню: globe_back (небо, город, сугробы внутри)
# и globe_front (стекло с бликами и резная подставка). 1 пиксель арта = 2 пикселя экрана.
import numpy as np
from PIL import Image

W, H = 240, 232
CX, CY = 120, 104
R = 100
OUT = 'assets/sprites/'
BAYER = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16.0
rng = np.random.default_rng(1816)

def hexc(s, a=255):
    return (int(s[0:2], 16), int(s[2:4], 16), int(s[4:6], 16), a)

yy, xx = np.mgrid[0:H, 0:W]
dx, dy = xx - CX + 0.5, yy - CY + 0.5
dist = np.sqrt(dx * dx + dy * dy)
inside = dist < R - 1

def ramp(cols, v):
    # v 0..1 -> цвет из палитры с дизерингом Байера
    v = np.clip(v, 0, 0.999) * (len(cols) - 1)
    i = np.floor(v).astype(int)
    f = v - i
    j = np.where(f > BAYER[yy % 4, xx % 4], i + 1, i)
    j = np.clip(j, 0, len(cols) - 1)
    pal = np.array(cols)
    return pal[j]

back = np.zeros((H, W, 4), np.uint8)
sky = ramp([hexc('0b1030'), hexc('131a46'), hexc('1d2a63'), hexc('2c3d7c'), hexc('45569a')], (dy + R) / (R * 1.5))
back[inside] = sky[inside]
# звёзды
for _ in range(40):
    x, y = rng.integers(CX - 90, CX + 90), rng.integers(CY - 90, CY + 10)
    if inside[y, x]:
        back[y, x] = hexc('fff3c4') if rng.random() < 0.3 else hexc('9fb3ff')
# луна с ореолом
mx, my = CX + 42, CY - 52
md = np.sqrt((xx - mx) ** 2 + (yy - my) ** 2)
for rr, col in [(17, '2f4185'), (13, '3e529a')]:
    m = inside & (md < rr) & (((xx + yy) % 2) == 0)
    back[m] = hexc(col)
moon = (md < 9) & inside
back[moon] = ramp([hexc('fffbe6'), hexc('f2e6b8'), hexc('d9c98f')], (xx - mx + 9) / 18.0)[moon]
crater = moon & (np.sqrt((xx - mx - 3) ** 2 + (yy - my + 2) ** 2) < 2.2)
back[crater] = hexc('d0bf86')

def put(x, y, col):
    if 0 <= x < W and 0 <= y < H and inside[y, x]:
        back[y, x] = hexc(col) if isinstance(col, str) else col

# дальний город: дома со снежными крышами, тёплые окна, шпиль ратуши
base_y = CY + 30
x = CX - 98
while x < CX + 98:
    w = int(rng.integers(10, 17)); h = int(rng.integers(12, 24))
    if abs(x + w / 2 - CX + 20) < 8:
        h = 40
    for yy2 in range(base_y - h, base_y):
        for xx2 in range(x, x + w):
            put(xx2, yy2, '161c3c' if (xx2 + yy2) % 7 else '1a2146')
    roof = w // 2 + 1
    for k in range(roof + 3):
        for xx2 in range(x - 1 + k, x + w + 1 - k):
            put(xx2, base_y - h - k, 'dfe8ff' if k < 2 else '161c3c')
    if h == 40:
        for k in range(14):
            for xx2 in range(x + w // 2 - max(0, 3 - k // 4), x + w // 2 + max(1, 4 - k // 4)):
                put(xx2, base_y - h - roof - k, '161c3c')
        put(x + w // 2, base_y - h - roof - 15, 'ffd56b')
    for wy in range(base_y - h + 4, base_y - 3, 6):
        for wx in range(x + 2, x + w - 2, 4):
            if rng.random() < 0.55:
                col = 'ffcf5a' if rng.random() < 0.7 else 'ff9a3c'
                put(wx, wy, col); put(wx + 1, wy, col); put(wx, wy + 1, col); put(wx + 1, wy + 1, col)
    if rng.random() < 0.6:
        cx2 = x + w - 3
        for k in range(4):
            put(cx2, base_y - h - roof + 2 - k, '12172f')
    x += w + int(rng.integers(0, 3))

# заснеженные холмы и ели
def hill(y0, amp, freq, phase, cols):
    for xx2 in range(W):
        top = int(y0 - amp * np.sin(xx2 * freq + phase) - amp * 0.5 * np.sin(xx2 * freq * 2.3 + phase * 2))
        for yy2 in range(top, H):
            if inside[yy2, xx2]:
                v = (yy2 - top) / 30.0
                i = min(len(cols) - 1, int(v * len(cols) + BAYER[yy2 % 4, xx2 % 4]))
                back[yy2, xx2] = hexc(cols[i])

def fir(x, y, h):
    for k in range(h):
        half = int((k + 2) * 0.42) if k > 1 else 0
        for xx2 in range(x - half, x + half + 1):
            col = '0f3326' if xx2 < x else '17473a'
            if k % 4 == 0 or (k > 0 and abs(xx2 - x) == half and k % 4 == 1):
                col = 'e8f0ff'
            put(xx2, y - h + k, col)
    put(x, y, '3a2618'); put(x, y + 1, '3a2618')

hill(CY + 36, 4, 0.05, 1.0, ['b8c8ea', 'a4b6de', '8ea2cf'])
for fx, fh in [(CX - 82, 16), (CX - 70, 22), (CX - 60, 14), (CX + 56, 18), (CX + 68, 24), (CX + 80, 15)]:
    fir(fx, CY + 38, fh)
hill(CY + 46, 3, 0.07, 2.4, ['dfe8fb', 'c9d6f2', 'b4c4e8'])
# пол шара: снег (код рисует ёлку и щелкунчика поверх на высоте CY+51)
ground = inside & (dy > 51 + np.abs(dx) * 0.025)
back[ground] = ramp([hexc('f4f8ff'), hexc('e2eafa'), hexc('cdd9f2'), hexc('b3c2e4')], (dy - 51) / 40.0)[ground]
for _ in range(40):
    x2, y2 = rng.integers(CX - 80, CX + 80), rng.integers(CY + 55, CY + 95)
    if ground[y2, x2]:
        back[y2, x2] = hexc('ffffff') if rng.random() < 0.5 else hexc('a9bbe0')
# тёплый фонарь слева
for k in range(22):
    put(CX - 30, CY + 52 - k, '2a2230')
for gx in range(-3, 4):
    for gy in range(-3, 3):
        put(CX - 30 + gx, CY + 27 + gy, 'ffd27a' if abs(gx) < 2 and abs(gy) < 2 else '2a2230')
ld = np.sqrt((xx - CX + 30) ** 2 + (yy - CY - 27) ** 2)
for rr, k in [(14, 0.12), (9, 0.14)]:
    lamp = inside & (ld < rr) & ~ground
    back[lamp] = (back[lamp] * (1 - k) + np.array([255, 200, 110, 255]) * k).astype(np.uint8)
Image.fromarray(back).save(OUT + 'globe_back.png')

# ---- стекло и подставка ----
front = np.zeros((H, W, 4), np.uint8)
ang = np.arctan2(dy, dx)
light = (np.cos(ang - (-2.3)) + 1) / 2  # свет сверху слева
# объём стекла: лёгкое затемнение к краю
edge = inside & (dist > R - 14)
a = ((dist - (R - 14)) / 14.0 * 70).clip(0, 70)
dith = a / 255.0 > BAYER[yy % 4, xx % 4] * 0.4
m = edge & dith
front[m] = np.dstack([np.full_like(a, 30), np.full_like(a, 45), np.full_like(a, 110), a.astype(np.uint8)])[m]
# ободок стекла
rim = (dist >= R - 1) & (dist < R + 1.2)
front[rim] = ramp([hexc('5d6f9e'), hexc('8fa4d6'), hexc('c8d8ff'), hexc('f2f7ff')], light)[rim]
out = (dist >= R + 1.2) & (dist < R + 2.2)
front[out] = hexc('1b2140')
# блики
hl = inside & (dist > R - 9) & (dist < R - 5) & (ang > -2.75) & (ang < -1.95)
front[hl] = hexc('ffffff', 200)
hl2 = inside & (dist > R - 14) & (dist < R - 12) & (ang > -2.6) & (ang < -2.35)
front[hl2] = hexc('ffffff', 150)
for (ox, oy) in [(0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)]:
    front[CY - 62 + oy, CX - 52 + ox] = hexc('ffffff', 230 if ox == oy == 0 else 140)
hl3 = inside & (dist > R - 8) & (dist < R - 5) & (ang > 0.35) & (ang < 0.75)
front[hl3] = hexc('dfe9ff', 110)

# подставка: золотой воротник, тёмное дерево, гирлянда из остролиста, табличка, ножки-завитки
def rect(x0, y0, x1, y1, col):
    front[y0:y1, x0:x1] = hexc(col) if isinstance(col, str) else col

top = CY + 80
# воротник
for y in range(top, top + 7):
    half = 68 + (y - top)
    for x in range(CX - half, CX + half):
        v = (x - CX + half) / (2 * half)
        cols = ['7a4a12', 'b9822c', 'e8c060', 'fff0a8', 'd7a744', '9c6820', '6b3e10']
        front[y, x] = hexc(cols[min(6, int(v * 7))]) if y not in (top, top + 6) else hexc('4a2a0a')
# корпус
body_top, body_bot = top + 7, top + 36
for y in range(body_top, body_bot):
    k = (y - body_top) / (body_bot - body_top)
    half = int(76 + k * 14)
    for x in range(CX - half, CX + half):
        v = (x - CX + half) / (2 * half)
        shade = 0.55 + 0.45 * np.sin(v * np.pi) - (0.15 if (x * 3 + y // 3) % 11 == 0 else 0)
        cols = ['2a1208', '3d1c0e', '552915', '6e3a1e', '84492a']
        i = int(np.clip(shade * 4 + BAYER[y % 4, x % 4] * 0.9, 0, 4))
        front[y, x] = hexc(cols[i])
    front[y, CX - half] = hexc('1a0a04'); front[y, CX + half - 1] = hexc('1a0a04')
# золотые полосы
for y, col in [(body_top, 'e8c060'), (body_top + 1, '9c6820'), (body_bot - 2, 'd7a744'), (body_bot - 1, '6b3e10')]:
    k = (y - body_top) / (body_bot - body_top)
    half = int(76 + k * 14)
    rect(CX - half, y, CX + half, y + 1, col)
# гирлянда-провис из остролиста (лампочки рисует код)
swag = []
for seg in range(4):
    x0 = CX - 72 + seg * 36
    for t in range(37):
        x = x0 + t
        y = body_top + 4 + int(6 * np.sin(np.pi * t / 36))
        swag.append((x, y))
for (x, y) in swag:
    for oy in (-1, 0, 1):
        col = '1f5a2c' if (x + oy) % 3 else '2f7a3a'
        if 0 <= x < W:
            front[y + oy, x] = hexc(col)
for seg in range(5):
    x = CX - 72 + seg * 36
    y = body_top + 4
    for (ox, oy, col) in [(0, -1, 'd23a3a'), (1, -1, 'ff6a5a'), (-1, 0, 'b02a2a'), (0, 0, 'd23a3a'), (-2, -2, '2f7a3a'), (2, -2, '2f7a3a'), (-3, -1, '1f5a2c'), (3, -1, '1f5a2c')]:
        front[y + oy, x + ox] = hexc(col)
# табличка под надпись (код пишет «1816» в мировых координатах x -60..60, y 186..216)
px0, py0 = CX - 30, CY + 93
rect(px0 - 1, py0 - 1, px0 + 61, py0 + 16, '3a1c08')
rect(px0, py0, px0 + 60, py0 + 15, 'c99a3c')
rect(px0 + 1, py0 + 1, px0 + 59, py0 + 14, 'f0cf72')
rect(px0 + 2, py0 + 2, px0 + 58, py0 + 13, '5a3010')
for (x, y) in [(px0 + 1, py0 + 1), (px0 + 58, py0 + 1), (px0 + 1, py0 + 13), (px0 + 58, py0 + 13)]:
    front[y, x] = hexc('fff0a8')
# цоколь и ножки-завитки
foot = body_bot
for y in range(foot, foot + 4):
    half = 92 - (y - foot)
    rect(CX - half, y, CX + half, y + 1, ['9c6820', 'e8c060', 'b9822c', '4a2a0a'][y - foot])
for fx in (CX - 80, CX + 66):
    for (ox, oy, col) in [(0, 4, '6b3e10'), (14, 4, '6b3e10')]:
        pass
    rect(fx, foot + 4, fx + 14, foot + 8, 'b9822c')
    rect(fx + 2, foot + 8, fx + 12, foot + 10, '7a4a12')
    rect(fx + 1, foot + 4, fx + 13, foot + 5, 'fff0a8')
Image.fromarray(front).save(OUT + 'globe_front.png')
import json
json.dump([[x - CX, y - CY] for (x, y) in swag[::12]], open('/tmp/globe/swag.json', 'w'))
print('ok', W, H)
