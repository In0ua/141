# Глава 2: крыши Нюрнберга. python3 tools/mkmap2.py > /tmp/map2.txt
# T мышь с факелом, B летучая мышь, C фонарь, F дымящая труба, W вода, K Мышильда
W, H = 200, 20
g = [[' '] * W for _ in range(H)]
def fill(x0, x1, y0, y1, ch):
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            g[y][x] = ch
def roof(x0, x1, top, surf='#'):
    fill(x0, x1, top, H - 1, '#'); fill(x0, x1, top, top, surf)
def put(x, y, ch): g[y][x] = ch
def nuts(x0, x1, y, step=1):
    for x in range(x0, x1 + 1, step):
        if g[y][x] == ' ': g[y][x] = 'o'
def arc(x0, x1, y, h=2):
    n = x1 - x0
    for i in range(n + 1):
        f = i / max(1, n); yy = y - round(4 * h * f * (1 - f))
        if g[yy][x0 + i] == ' ': g[yy][x0 + i] = 'o'

fill(0, 0, 0, H - 1, '#')
roof(1, 18, 14); fill(1, 8, 14, 14, 'S'); put(3, 13, 'P'); put(6, 13, '1'); put(15, 13, 'T'); nuts(4, 12, 13)
arc(17, 23, 11, 2)
roof(22, 35, 12); fill(22, 27, 12, 12, 'S'); put(23, 11, '2'); put(30, 9, 'B'); nuts(26, 34, 11)
fill(36, 41, 12, H - 1, 'W'); put(34, 11, '3'); arc(35, 42, 9, 2)
roof(42, 60, 12); fill(42, 46, 12, 12, 'S'); put(44, 11, 'X'); put(47, 11, '4')
put(52, 9, 'F'); nuts(55, 59, 11)
arc(60, 65, 10, 2)
roof(65, 90, 14); fill(65, 70, 14, 14, 'S'); put(72, 13, 'T'); put(84, 13, 'T'); put(80, 11, 'B')
fill(75, 77, 11, 11, '#'); put(76, 10, 'Q'); nuts(66, 71, 13); nuts(79, 83, 13); put(88, 13, 'C')
fill(91, 96, 14, H - 1, 'W'); arc(90, 97, 11, 2)
roof(97, 120, 13); fill(97, 102, 13, 13, 'S'); put(99, 12, 'X'); fill(104, 106, 10, 10, '#'); put(105, 9, 'Q')
put(112, 12, 'T'); put(116, 12, 'C'); nuts(107, 111, 12); put(109, 8, '*')
arc(120, 124, 10, 2)
roof(124, 140, 11); fill(124, 128, 11, 11, 'S'); put(130, 8, 'B'); fill(134, 136, 8, 8, '#'); put(135, 7, 'Q'); nuts(125, 133, 10)
fill(141, 145, 11, H - 1, 'W'); arc(140, 146, 8, 2)
roof(146, 158, 13); fill(146, 150, 13, 13, 'S'); put(155, 12, 'X'); nuts(148, 154, 12)
roof(159, 198, 14, 'S'); fill(199, 199, 0, H - 1, '#'); put(162, 13, '5'); put(182, 13, 'K'); put(170, 9, '*')
nuts(160, 168, 13)
for row in g:
    print('\t"' + ''.join(row) + '",')
