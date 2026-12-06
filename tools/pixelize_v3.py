import sys, json
from PIL import Image, ImageFilter
import numpy as np
C = '/tmp/cut3/a/'; O = '/home/user/141/assets/sprites/'

def L(n):
    im = Image.open(C + n + '.png').convert('RGBA'); return im.crop(im.getbbox())

def split2(n):
    im = L(n); a = np.array(im)[:, :, 3] > 40
    cols = a.any(0); mid = im.width // 2
    gaps = [x for x in range(mid - 40, mid + 40) if not cols[x]]
    cut = gaps[len(gaps) // 2] if gaps else mid
    l, r = im.crop((0, 0, cut, im.height)), im.crop((cut, 0, im.width, im.height))
    return l.crop(l.getbbox()), r.crop(r.getbbox())

def shrink(im, k):
    w, h = max(1, round(im.width * k)), max(1, round(im.height * k))
    a = np.array(im).astype(np.float32) / 255.0
    a[:, :, :3] *= a[:, :, 3:4]
    pm = Image.fromarray((a * 255).astype(np.uint8)).filter(ImageFilter.UnsharpMask(radius=2, percent=80, threshold=2))
    sm = np.array(pm.resize((w, h), Image.BOX)).astype(np.float32) / 255.0
    al = sm[:, :, 3:4]
    rgb = np.where(al > 0.01, sm[:, :, :3] / np.maximum(al, 1e-3), 0)
    return np.dstack([np.clip(rgb, 0, 1), (al > 0.45).astype(np.float32)])

def save(name, im, k, outline=True):
    s = shrink(im, k)
    rgb = Image.fromarray((s[:, :, :3] * 255).astype(np.uint8)); a = s[:, :, 3] > 0
    q = np.array(rgb.quantize(colors=28, method=Image.Quantize.MAXCOVERAGE, dither=Image.Dither.NONE).convert('RGB')).astype(np.float32)
    g = q.mean(2, keepdims=True); q = np.clip(g + (q - g) * 1.2, 0, 255)
    if outline:
        p = np.pad(a, 1)
        edge = a & ~(p[:-2, 1:-1] & p[2:, 1:-1] & p[1:-1, :-2] & p[1:-1, 2:])
        q[edge] *= 0.7
    Image.fromarray(np.dstack([q.astype(np.uint8), (a * 255).astype(np.uint8)])).save(O + name + '.png')

def frames(base, names, ref_h, target):
    k = target / ref_h
    for i, im in enumerate(names):
        save(f'{base}_{i}', im if not isinstance(im, str) else L(im), k)
    return len(names)

meta = {}
qd = split2('ch2_r0_12')
q = [L(f'ch2_r0_{i:02d}') for i in (0, 1, 2, 3, 4, 5, 6, 7, 9, 10, 11)] + list(qd)
meta['queen'] = {'n': frames('queen', q, L('ch2_r0_00').height, 46)}
kt = 22 / L('ch2_r1_00').height
meta['tmouse'] = {'n': frames('tmouse', [L(f'ch2_r1_{i:02d}') for i in range(6)], L('ch2_r1_00').height, 22)}
save('fireball', L('ch2_r1_06'), kt)
meta['bat'] = {'n': frames('bat', [L(f'ch2_r2_{i:02d}') for i in (1, 3, 4, 6, 9)], L('ch2_r2_01').height, 16)}
kc = 48 / L('ch2_r2_08').height
save('chimney_off', L('ch2_r2_08'), kc); save('chimney_on', L('ch2_r2_07'), kc)
for name, src, h in [('lamp_on', 'ch2_r2_11', 40), ('lamp_off', 'ch2_r2_12', 40), ('window2', 'ch2_r2_13', 30),
                     ('balcony', 'ch2_r2_14', 26), ('bench', 'ch2_r2_10', 12),
                     ('banner', 'ch3_r2_07', 30), ('lantern', 'ch3_r2_06', 22), ('throne', 'ch3_r2_08', 36),
                     ('gate_closed', 'ch3_r2_09', 48), ('gate_open', 'ch3_r2_10', 48), ('grate', 'ch3_r2_05', 40),
                     ('brazier_lit', 'ch3_r3_00', 26), ('cauldron', 'ch3_r3_02', 40)]:
    save(name, L(src), h / L(src).height)
kb = 26 / L('ch3_r3_00').height
save('brazier_out', L('ch3_r3_01'), kb)
k7 = 60 / L('ch3_r0_00').height
meta['king7'] = {'n': frames('king7', [L(f'ch3_r0_{i:02d}') for i in range(9)], L('ch3_r0_00').height, 60)}
for i, n in enumerate(['ch3_r1_01', 'ch3_r1_02', 'ch3_r1_04', 'ch3_r1_06', 'ch3_r1_07', 'ch3_r1_09']):
    save(f'head_{i}', L(n), k7)
meta['guard'] = {'n': frames('guard', [L(f'ch3_r1_{i:02d}') for i in (0, 3, 5, 8, 11, 12)], L('ch3_r1_00').height, 24)}
meta['cage'] = {'n': frames('cage', [L(f'ch3_r3_{i:02d}') for i in (5, 6, 7)], L('ch3_r3_05').height, 40)}

def bg(src, box, h, name):
    im = Image.open(src).convert('RGB').crop(box)
    k = h / im.height
    sm = im.resize((round(im.width * k), h), Image.BOX)
    sm = sm.quantize(colors=40, method=Image.Quantize.MAXCOVERAGE, dither=Image.Dither.NONE).convert('RGB')
    sm.save(O + name + '.png')
bg('/tmp/cut3/ch2.png', (575, 736, 1516, 986), 120, 'bg_town')
bg('/tmp/cut3/ch3.png', (32, 806, 1500, 988), 120, 'bg_castle')

old = open('/home/user/141/scripts/sprite_meta.gd').read()
cur = json.loads(old.split('const META := ', 1)[1])
cur.update(meta)
with open('/home/user/141/scripts/sprite_meta.gd', 'w') as f:
    f.write('extends RefCounted\n\nconst META := ' + json.dumps(cur) + '\n')
print(cur)
