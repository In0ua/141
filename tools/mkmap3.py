# Глава 3: замок Мышиного короля. python3 tools/mkmap3.py > /tmp/map3.txt
# M стражник, C жаровня, F кипящий котёл, W ров, K семиглавый король, R Мари в клетке
W, H = 180, 20
g = [[' '] * W for _ in range(H)]
def fill(x0, x1, y0, y1, ch):
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            g[y][x] = ch
def floor(x0, x1, top, surf='#'):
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

fill(0, 0, 0, H - 1, '#'); fill(0, W - 1, 0, 1, '#')
floor(1, 20, 15); fill(1, 8, 15, 15, 'S'); put(4, 14, 'P'); put(7, 14, '1'); put(15, 14, 'M'); nuts(9, 13, 14)
fill(21, 24, 15, H - 1, 'W'); arc(20, 25, 12, 2)
floor(25, 45, 15); fill(25, 29, 15, 15, 'S'); put(27, 14, '2'); put(32, 14, 'C'); put(39, 14, 'M')
fill(35, 37, 12, 12, '#'); put(36, 11, 'Q'); nuts(40, 44, 14)
arc(45, 50, 12, 2)
floor(50, 75, 13); fill(50, 55, 13, 13, 'S'); put(52, 12, 'X'); put(60, 12, '3')
fill(66, 67, 2, 9, '#'); put(66, 10, 'F'); nuts(56, 64, 12); nuts(69, 74, 12)
floor(76, 100, 15); fill(76, 80, 15, 15, 'S'); put(82, 14, 'M'); put(92, 14, 'M'); put(97, 14, 'C')
fill(86, 88, 12, 12, '#'); put(87, 11, 'Q'); nuts(83, 91, 14); put(80, 10, '*')
fill(101, 105, 15, H - 1, 'W'); arc(100, 106, 12, 2)
floor(106, 130, 14); fill(106, 110, 14, 14, 'S'); put(108, 13, 'X'); put(115, 13, 'M'); put(123, 13, 'M')
fill(117, 119, 11, 11, '#'); put(118, 10, 'Q'); put(127, 13, 'C'); nuts(111, 114, 13)
floor(131, 178, 15, 'S'); fill(179, 179, 0, H - 1, '#'); put(134, 14, '4'); put(156, 14, 'K'); put(174, 14, 'R')
put(140, 10, '*'); put(165, 10, '*'); nuts(135, 145, 14)
for row in g:
    print('\t"' + ''.join(row) + '",')
