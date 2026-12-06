# Король выходит из норы, идёт и хватает Мари (заставка) — из листа пользователя.
# Сначала лист режется на кадры в /tmp/cut8/a (kingx_r0_00..03, r1_00..05, r2_00..02).
# Каждый кадр ставится на холст так, чтобы точка опоры (центр ног или низ арки норы)
# была в центре низа: тогда в игре кадры не дёргаются при смене.
import sys
sys.argv = sys.argv[:1]
exec(open('/home/user/141/tools/pixelize_v3.py').read().split('meta = {}')[0].replace("C = '/tmp/cut3/a/'", "C = '/tmp/cut8/a/'"))

def feet_x(im, skip_left=0):
    a = np.array(im)[:, :, 3] > 40
    h = a.shape[0]
    band = a[int(h * 0.95):, skip_left:]
    xs = np.nonzero(band)[1]
    return skip_left + xs.mean()

def place(im, ax, w=420):
    # ax — x опоры в кадре; кладём её в центр холста шириной w, низ к низу
    c = Image.new('RGBA', (w, im.height), (0, 0, 0, 0))
    c.paste(im, (int(round(w / 2 - ax)), 0), im)
    return c

k = 50 / 255
# арка норы: центр арки (x=100 в первом кадре) — опора кадров выхода
arch_ax = [100, 101, 127]
for i in range(3):
    save('kingx_out_%d' % i, place(L('kingx_r0_0%d' % i), arch_ax[i], 520), k)
# четвёртый кадр: ноги чуть правее центра арки, как в третьем кадре
f2 = L('kingx_r0_02')
dx = feet_x(f2, 27 + 200) - 127
f3 = L('kingx_r0_03')
save('kingx_out_3', place(f3, feet_x(f3) - dx, 520), k)
print('out3 feet offset from arch', dx * k)
for i in range(6):
    im = L('kingx_r1_%02d' % i)
    save('kingx_walk_%d' % i, place(im, feet_x(im)), k)
for i in range(3):
    im = L('kingx_r2_%02d' % i)
    save('kingx_grab_%d' % i, place(im, feet_x(im), 520), k)
# сама нора (кадр 0 с закрашенным проёмом) — рисуется под Королём весь эпизод
a = Image.open('/tmp/cut8/arch.png')
save('kingx_hole', a, k)
print('ok')
