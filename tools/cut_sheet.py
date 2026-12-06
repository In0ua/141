import sys, os
from PIL import Image
import numpy as np
from scipy import ndimage

src_path, out_dir, prefix = sys.argv[1], sys.argv[2], sys.argv[3]
os.makedirs(out_dir, exist_ok=True)
src = np.array(Image.open(src_path).convert('RGB')).astype(np.int32)
H, W, _ = src.shape
mn = src.min(2)
lab, n = ndimage.label(mn > 236)
border = set(np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))) - {0}
bg = np.isin(lab, list(border))
pl, pn = ndimage.label((mn > 248) & ~bg)
areas = ndimage.sum(np.ones_like(mn), pl, range(1, pn + 1))
bg |= np.isin(pl, [i + 1 for i in range(pn) if areas[i] >= 60])
alpha = np.where(bg, 0, 255).astype(np.float32)
edge = ndimage.binary_dilation(bg) & ~bg
alpha[edge] = np.clip((255 - mn[edge]) * 3.0, 0, 255)
rgba = np.dstack([src, alpha]).astype(np.uint8)
solid = alpha > 40
rows = solid.any(1)
bands, y = [], 0
while y < H:
    if rows[y]:
        y0 = y
        while y < H and rows[y]: y += 1
        if y - y0 > 12: bands.append((y0, y))
    y += 1
for bi, (y0, y1) in enumerate(bands):
    m = solid[y0:y1]
    l2, _ = ndimage.label(ndimage.binary_dilation(m, iterations=3))
    items = []
    for i, sl in enumerate(ndimage.find_objects(l2)):
        a = (l2[sl] == i + 1).sum()
        if a < 150: continue
        items.append((sl[1].start, sl, i + 1))
    items.sort()
    for k, (x, sl, lid) in enumerate(items):
        crop = rgba[sl[0].start + y0:sl[0].stop + y0, sl[1]].copy()
        crop[:, :, 3] = np.where(l2[sl] == lid, crop[:, :, 3], 0)
        name = f'{prefix}_r{bi}_{k:02d}'
        Image.fromarray(crop).save(f'{out_dir}/{name}.png')
        print(name, sl[1].start, sl[0].start + y0, sl[1].stop - sl[1].start, sl[0].stop - sl[0].start)
