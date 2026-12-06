# Пиксельные рождественские банты и еловый свод (для замка и гирлянд)
from PIL import Image

PAL = {'.': None, 'k': (58, 8, 16), 'd': (128, 18, 30), 'r': (196, 34, 44), 'l': (240, 84, 80),
       'h': (255, 176, 160), 'g': (232, 184, 72), 'y': (255, 232, 140)}
BOW = [
    "..kk..........kk..",
    ".kdrk........krdk.",
    "kdrrlk......klrrdk",
    "kdrlhlk....klhlrdk",
    "kdrrllrkkkkrllrrdk",
    "kddrrrrkggkrrrrddk",
    ".kddrrkgyygkrrddk.",
    ".kddrrkgyygkrrddk.",
    "kddrrrrkggkrrrrddk",
    "kdrrrrkdrrdkrrrrdk",
    ".kkkkkdrkkrdkkkkk.",
    ".....kdrk.krdk....",
    "....kdrk...krdk...",
    "...kdrk.....krdk..",
    "...kdk.......kdk..",
    "...kk.........kk..",
]

def save(rows, name):
    im = Image.new('RGBA', (len(rows[0]), len(rows)), (0, 0, 0, 0))
    for y, row in enumerate(rows):
        for x, ch in enumerate(row):
            if PAL.get(ch):
                im.putpixel((x, y), PAL[ch] + (255,))
    im.save('assets/sprites/' + name + '.png')

save(BOW, 'bow_big')
print('ok')
