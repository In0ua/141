import sys
sys.argv = sys.argv[:1]
import numpy as np
from PIL import Image
sys.path.insert(0, '/home/user/141/tools')
import importlib.util
spec = importlib.util.spec_from_file_location('pv', '/home/user/141/tools/pixelize_v3.py')
src = '/tmp/cut4/a/joy_r0_00.png'
im = Image.open(src).convert('RGBA')
a = np.array(im)[:, :, 3] > 40
cols = a.any(0)
runs, x = [], 0
while x < im.width:
    if cols[x]:
        x0 = x
        while x < im.width and cols[x]: x += 1
        if x - x0 > 60: runs.append((x0, x))
    x += 1
rows = [np.where(a[:, x0:x1].any(1))[0] for x0, x1 in runs]
top = min(r[0] for r in rows); bot = max(r[-1] for r in rows) + 1
ref = rows[0][-1] + 1 - rows[0][0]
print(runs, top, bot, ref)
exec(open('/home/user/141/tools/pixelize_v3.py').read().split('meta = {}')[0])
k = 32 / ref
for i, (x0, x1) in enumerate(runs):
    save(f'marie_joy_{i}', im.crop((x0, top, x1, bot)), k, True)
