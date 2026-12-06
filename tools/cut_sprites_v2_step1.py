import sys, json
from PIL import Image
import numpy as np
from scipy import ndimage
src = np.array(Image.open(sys.argv[1]).convert('RGB')).astype(np.int32)
H, W, _ = src.shape
mn = src.min(2)
# 1) background = near-white connected to the image border
cand = mn > 238
lab, n = ndimage.label(cand)
border = set(np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))) - {0}
bg = np.isin(lab, list(border))
# 2) enclosed pure-white pockets (inside cages, between legs)
pock = (mn > 248) & ~bg
pl, pn = ndimage.label(pock)
areas = ndimage.sum(np.ones_like(mn), pl, range(1, pn + 1))
big = [i + 1 for i in range(pn) if areas[i] >= 60]
bg |= np.isin(pl, big)
# soft edge: fringe pixels next to bg get alpha by darkness
alpha = np.where(bg, 0, 255).astype(np.float32)
edge = ndimage.binary_dilation(bg, iterations=1) & ~bg
alpha[edge] = np.clip((255 - mn[edge]) * 3.0, 0, 255)
rgba = np.dstack([src, alpha]).astype(np.uint8)
Image.fromarray(rgba).save('/tmp/cut2/sheet_alpha.png')
rows = {'nut': (10, 170), 'marie': (172, 335), 'king': (338, 520), 'mouse': (528, 648), 'decor': (648, 802)}
solid = alpha > 40
for name, (y0, y1) in rows.items():
    m = solid[y0:y1, 125:]
    l2, n2 = ndimage.label(ndimage.binary_dilation(m, iterations=2))
    objs = ndimage.find_objects(l2)
    items = []
    for i, sl in enumerate(objs):
        a = (l2[sl] == i + 1).sum()
        if a < 120: continue
        items.append((sl[1].start, sl, i + 1, a))
    items.sort()
    for k, (x, sl, lid, a) in enumerate(items):
        box = (sl[1].start + 125, sl[0].start + y0, sl[1].stop + 125, sl[0].stop + y0)
        crop = rgba[box[1]:box[3], box[0]:box[2]].copy()
        keep = (l2[sl] == lid)
        crop[:, :, 3] = np.where(keep, crop[:, :, 3], 0)
        Image.fromarray(crop).save(f'/tmp/cut2/{name}_{k:02d}.png')
        print(name, k, box, int(a))
Image.fromarray(src[808:994, 120:884].astype(np.uint8)).save('/tmp/cut2/ending.png')
