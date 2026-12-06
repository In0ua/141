import sys
sys.argv = sys.argv[:1]
import numpy as np
from PIL import Image
exec(open('/home/user/141/tools/pixelize_v3.py').read().split('meta = {}')[0].replace("C = '/tmp/cut3/a/'", "C = '/tmp/cut6/a/'"))
k = 31 / L('marie_r0_01').height
save('marie_sit', L('marie_r0_00'), k)
save('marie_scared', L('marie_r0_01'), k)
save('marie_reach', L('marie_r0_02'), k)
kt = 16 / L('marie_r0_03').height
save('toy_nut', L('marie_r0_03'), kt)
src = np.array(Image.open('/tmp/cut6/marie.png').convert('RGB')).astype(np.int32)
crop = src[290:775, 1425:1665]
mn = crop.min(2); mx = crop.max(2)
alpha = np.where((mn > 238) & (mx - mn < 14), 0, 255).astype(np.uint8)
g = Image.fromarray(np.dstack([crop.astype(np.uint8), alpha]))
save('toy_nut_glow', g.crop(g.getbbox()), kt)
kw = 80 / L('win_r0_00').height
save('window_big', L('win_r0_00'), kw)
save('window_broken', L('win_r0_01'), kw)
for i, n in enumerate(['win_r0_02', 'win_r0_03', 'win_r0_04', 'win_r0_05', 'win_r0_06', 'win_r0_07']):
    save('shard_%d' % i, L(n), kw)
room = Image.open('/tmp/cut6/room.png').convert('RGB')
q = room.resize((320, 180), Image.BOX).quantize(colors=56, method=Image.Quantize.MAXCOVERAGE, dither=Image.Dither.NONE).convert('RGB')
q.save(O + 'intro_room.png')
print('ok')
# Вариант комнаты с погасшими свечами и камином: интро подставляет его кусками
a = np.array(q).astype(np.int32)
d = a.copy()
for (x0, y0, x1, y1) in [(28, 38, 42, 54), (79, 40, 93, 54)]:
    box = d[y0:y1, x0:x1]
    core = (box[..., 0] > 190) & (box[..., 1] > 140)
    halo = (box[..., 0] > 90) & (box[..., 0] > box[..., 2] + 40) & ~core
    box[halo] = (box[halo] * [0.62, 0.55, 0.6]).astype(np.int32)
    box[core] = [52, 38, 30]
fire = d[96:127, 42:70]
d[96:127, 42:70] = (fire * 0.16).astype(np.int32)
rng = np.random.default_rng(7)
for _ in range(14):
    x = rng.integers(46, 66); y = rng.integers(121, 126)
    d[y, x] = [150 + rng.integers(0, 70), 40 + rng.integers(0, 30), 10]
fl = d[128:152, 40:72]
fl[fl[..., 0] > 140] = (fl[fl[..., 0] > 140] * 0.45).astype(np.int32)
Image.fromarray(d.clip(0, 255).astype(np.uint8)).save(O + 'intro_room_out.png')
print('room_out')
