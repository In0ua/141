# Панорама замка для катсцены «Санки по крышам»: уменьшаем до 640x360 (1 пиксель арта = 2 пикселя экрана)
# и переделываем круглые «уши» на башнях в острые шпили, чтобы силуэт не напоминал чужой логотип.
import sys
import numpy as np
from PIL import Image

src, out = sys.argv[1], sys.argv[2]
r = Image.open(src).convert('RGB').resize((640, 360), Image.BOX)
a = np.array(r).astype(np.float32)

# (x0, y0, x1, y1) области ушей и круглых верхушек; (cx, base_y, half_w, tip_y) шпиль, который рисуем вместо них
TOWERS = [((438, 30, 480, 59), (458, 60, 11, 30)),
          ((391, 66, 419, 86), (404, 87, 8, 62)),
          ((492, 65, 521, 86), (506, 86, 8, 62))]

for (x0, y0, x1, y1), _ in TOWERS:
    box = a[y0:y1, x0:x1]
    lum = box.sum(2)
    mask = np.zeros(a.shape[:2], bool)
    m = lum < 230
    m = m | np.roll(m, 1, 0) | np.roll(m, -1, 0) | np.roll(m, 1, 1) | np.roll(m, -1, 1)
    mask[y0:y1, x0:x1] = m
    # «луковая» заливка: дырку закрываем средним по известным соседям
    for _ in range(60):
        if not mask.any():
            break
        known = ~mask
        acc = np.zeros_like(a); cnt = np.zeros(a.shape[:2])
        for dy, dx in ((-1, 0), (1, 0), (0, -1), (0, 1)):
            sh = np.roll(np.roll(a, dy, 0), dx, 1)
            kn = np.roll(np.roll(known, dy, 0), dx, 1)
            acc += sh * kn[..., None]; cnt += kn
        fill = mask & (cnt > 0)
        a[fill] = acc[fill] / cnt[fill][:, None]
        mask &= ~fill

DARK = np.array([18, 16, 34], np.float32)
EDGE = np.array([40, 44, 80], np.float32)
GOLD = np.array([235, 190, 90], np.float32)
for _, (cx, by, hw, ty) in TOWERS:
    for y in range(ty, by + 1):
        k = (y - ty) / max(1, by - ty)
        w = max(0, int(round(hw * k)))
        for x in range(cx - w, cx + w + 1):
            a[y, x] = EDGE if x == cx - w else DARK
    a[ty - 1, cx] = GOLD
    a[ty - 2, cx] = GOLD

im = Image.fromarray(a.clip(0, 255).astype(np.uint8))
im = im.quantize(colors=96, method=Image.Quantize.MAXCOVERAGE, dither=Image.Dither.NONE).convert('RGB')
im.save(out)
print('ok', im.size)
