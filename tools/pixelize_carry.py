# Король уносит Мари (king_carry_0..2) и Щелкунчик на санках (sled_0..1) из листов пользователя.
# Сначала: tools/cut_sheet.py <лист> /tmp/cut7/a king|sled
import sys
sys.argv = sys.argv[:1]
exec(open('/home/user/141/tools/pixelize_v3.py').read().split('meta = {}')[0].replace("C = '/tmp/cut3/a/'", "C = '/tmp/cut7/a/'"))
k = 60 / L('king_r0_00').height
for i, n in enumerate(['king_r0_00', 'king_r0_01', 'king_r0_03']):
    save('king_carry_%d' % i, L(n), k)
ks = 46 / L('sled_r0_00').height
save('sled_0', L('sled_r0_00'), ks)
save('sled_1', L('sled_r0_12'), ks)
save('snow_puff', L('sled_r1_17'), ks)
print('ok')
