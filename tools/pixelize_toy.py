import sys
sys.argv = sys.argv[:1]
from PIL import Image
exec(open('/home/user/141/tools/pixelize_v3.py').read().split('meta = {}')[0].replace("C = '/tmp/cut3/a/'", "C = '/tmp/cut5/a/'"))
items = [('toy_books', 'toy_r0_00', 40), ('toy_openbook', 'toy_r0_01', 22), ('toy_blocks', 'toy_r1_01', 34),
         ('toy_gift', 'toy_r1_03', 36), ('toy_drum', 'toy_r1_06', 28), ('toy_train', 'toy_r1_08', 30),
         ('candle_big_on', 'toy_r1_00', 58), ('toy_spool', 'toy_r1_04', 26), ('toy_cup', 'toy_r1_05', 18),
         ('toy_ornament', 'toy_r1_07', 28), ('toy_soldier', 'toy_r1_09', 11), ('toy_horse', 'toy_r1_10', 50)]
for name, src, h in items:
    save(name, L(src), h / L(src).height)
k = 58 / L('toy_r1_00').height
save('candle_big_off', L('toy_r1_02'), 58 * L('toy_r1_02').height / L('toy_r1_00').height / L('toy_r1_02').height)
sh = L('toy_r0_02')
ks = 18 / sh.height
save('shelf_full', sh, ks)
full = Image.open(O + 'shelf_full.png')
w, h = full.size
full.crop((0, 0, 16, h)).save(O + 'shelf_l.png')
full.crop((w // 2 - 8, 0, w // 2 + 8, h)).save(O + 'shelf_m.png')
full.crop((w - 16, 0, w, h)).save(O + 'shelf_r.png')
room = Image.open('/tmp/cut5/room.png').convert('RGB')
small = room.resize((360, 120), Image.BOX)
q = small.quantize(colors=48, method=Image.Quantize.MAXCOVERAGE, dither=Image.Dither.NONE).convert('RGB')
q.save(O + 'bg_room.png')
print('ok', full.size)
from PIL import ImageEnhance
fp = ImageEnhance.Contrast(ImageEnhance.Brightness(room.crop((965, 322, 1315, 570))).enhance(1.8)).enhance(1.3)
W2, H2 = 68, 48
sm = fp.resize((W2, H2), Image.BOX).quantize(colors=40, method=Image.Quantize.MAXCOVERAGE, dither=Image.Dither.NONE).convert('RGBA')
sm.save(O + 'hearth_on.png')
px = sm.load()
ox0, ox1 = round(93 / 350 * W2) + 1, round(257 / 350 * W2) - 1
oy0, oy1 = round(73 / 248 * H2), round(240 / 248 * H2)
for y in range(oy0 + (oy1 - oy0) // 3, oy1):
    for x in range(ox0, ox1):
        r, g, b, a = px[x, y]
        if r > g + 40 and r > 120:
            px[x, y] = (40, 32, 38, 255)
sm.save(O + 'hearth_off.png')
print('hearth', ox0, ox1, oy0, oy1)
