"""Turns the AI-cut frames into clean pixel art: box-downscale to a target pixel height,
hard alpha, shared palette, 1px dark outline. Saved at 1 art-pixel = 1 texel (drawn at 2x)."""
from PIL import Image, ImageFilter
import numpy as np, glob, os, json
C = '/tmp/cut2/'; O = '/home/user/141/assets/sprites/'
def L(n):
    im = Image.open(C + n + '.png').convert('RGBA'); return im.crop(im.getbbox())
frames = []   # (outname, image, scale)
def add_set(prefix, names, ref, target_h):
    k = target_h / L(ref).height
    for i, n in enumerate(names):
        frames.append((f'{prefix}_{i}', L(n), k))
    return len(names)
meta = {}
meta['nut'] = {'n': add_set('nut', [f'nut_{i:02d}' for i in range(12)], 'nut_00', 36)}
meta['marie'] = {'n': add_set('marie', [f'marie_{i:02d}' for i in range(8)], 'marie_03', 30)}
meta['king'] = {'n': add_set('king', [f'king_{i:02d}' for i in (0, 1, 2, 3, 4, 5, 6, 7, 8, 10)], 'king_00', 50)}
kk = 50 / L('king_00').height
frames.append(('crown', L('king_09'), kk))
meta['mouse'] = {'n': add_set('mouse', [f'mouse_{i:02d}' for i in range(8)], 'mouse_00', 18)}
for name, src, h in [('tree', 'decor_00', 80), ('gifts_a', 'decor_01', 26), ('gifts_b', 'decor_02', 22), ('bow', 'decor_03', 13),
                     ('orn_star', 'decor_04', 10), ('orn_red', 'decor_05', 10), ('orn_gold', 'decor_06', 10), ('wreath', 'decor_07', 28),
                     ('candle_lit', 'decor_09', 27), ('ball_small', 'nut_13', 6)]:
    frames.append((name, L(src), h / L(src).height))
big = Image.open('/home/user/141/assets/sprites/ball_big.png').convert('RGBA')
frames.append(('ball_big', big.crop(big.getbbox()), 24 / big.crop(big.getbbox()).height))

def shrink(im, k):
    w, h = max(1, round(im.width * k)), max(1, round(im.height * k))
    # premultiply to avoid dark/white fringes, then box filter
    a = np.array(im).astype(np.float32) / 255.0
    a[:, :, :3] *= a[:, :, 3:4]
    pm = Image.fromarray((a * 255).astype(np.uint8))
    pm = pm.filter(ImageFilter.UnsharpMask(radius=2, percent=80, threshold=2))
    sm = np.array(pm.resize((w, h), Image.BOX)).astype(np.float32) / 255.0
    alpha = sm[:, :, 3:4]
    rgb = np.where(alpha > 0.01, sm[:, :, :3] / np.maximum(alpha, 1e-3), 0)
    out = np.dstack([np.clip(rgb, 0, 1), (alpha > 0.45).astype(np.float32)])
    return out
small = [(n, shrink(im, k)) for n, im, k in frames]
for n, s in small:
    rgb = Image.fromarray((s[:, :, :3] * 255).astype(np.uint8))
    a = s[:, :, 3] > 0
    # per-sprite palette keeps each sprite's hues (no global muddy palette)
    q = np.array(rgb.quantize(colors=28, method=Image.Quantize.MAXCOVERAGE, dither=Image.Dither.NONE).convert('RGB')).astype(np.float32)
    # a touch more saturation/contrast so it reads at small size
    grey = q.mean(2, keepdims=True)
    q = np.clip(grey + (q - grey) * 1.2, 0, 255)
    pad = np.pad(a, 1)
    edge = a & ~(pad[:-2, 1:-1] & pad[2:, 1:-1] & pad[1:-1, :-2] & pad[1:-1, 2:])
    q[edge] *= 0.7
    outa = np.dstack([q.astype(np.uint8), (a * 255).astype(np.uint8)])
    Image.fromarray(outa).save(O + n + '.png')
# extinguished candle from the pixel candle: remove flame colours in top part
c = np.array(Image.open(O + 'candle_lit.png'))
top = int(c.shape[0] * 0.4)
r, g, b = c[:top, :, 0].astype(int), c[:top, :, 1].astype(int), c[:top, :, 2].astype(int)
c[:top, :, 3][(r > 140) & (r - b > 50)] = 0
Image.fromarray(c).save(O + 'candle_out.png')
for f in ['stocking.png', 'ending.png', 'drift_pile.png']:
    if os.path.exists(O + f): os.remove(O + f)
with open('/home/user/141/scripts/sprite_meta.gd', 'w') as f:
    f.write('extends RefCounted\n\nconst META := ' + json.dumps(meta) + '\n')
print(meta, len(frames))
