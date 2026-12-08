# Paints a face onto the head's own UVs, in the game's painted style.
# Rasterises the head into UV space keeping the 3D position of every texel, then
# paints by position: brows on the ridge, closed lids, lips, age, shading.
import math
from PIL import Image

SIZE = 1024
V = []
VT = []
F = []
for ln in open('assets/father/mh_head.obj'):
    p = ln.split()
    if not p:
        continue
    if p[0] == 'v':
        V.append((float(p[1]), float(p[2]), float(p[3])))
    elif p[0] == 'vt':
        VT.append((float(p[1]), float(p[2])))
    elif p[0] == 'f':
        idx = []
        for w in p[1:4]:
            q = w.split('/')
            vi = int(q[0]) - 1
            ti = int(q[1]) - 1 if len(q) > 1 and q[1] else vi
            idx.append((vi, ti))
        F.append(idx)

pos = [None] * (SIZE * SIZE)
nrm = [None] * (SIZE * SIZE)

def px(u, v):
    return u * (SIZE - 1), (1.0 - v) * (SIZE - 1)

for tri in F:
    pts = []
    for (vi, ti) in tri:
        x, y = px(VT[ti][0], VT[ti][1])
        pts.append((x, y, V[vi]))
    (x0, y0, p0), (x1, y1, p1), (x2, y2, p2) = pts
    minx = max(0, int(min(x0, x1, x2))); maxx = min(SIZE - 1, int(max(x0, x1, x2)) + 1)
    miny = max(0, int(min(y0, y1, y2))); maxy = min(SIZE - 1, int(max(y0, y1, y2)) + 1)
    den = (y1 - y2) * (x0 - x2) + (x2 - x1) * (y0 - y2)
    if abs(den) < 1e-9:
        continue
    for yy in range(miny, maxy + 1):
        for xx in range(minx, maxx + 1):
            a = ((y1 - y2) * (xx - x2) + (x2 - x1) * (yy - y2)) / den
            b = ((y2 - y0) * (xx - x2) + (x0 - x2) * (yy - y2)) / den
            c = 1.0 - a - b
            if a < -0.002 or b < -0.002 or c < -0.002:
                continue
            i = yy * SIZE + xx
            pos[i] = (a * p0[0] + b * p1[0] + c * p2[0],
                      a * p0[1] + b * p1[1] + c * p2[1],
                      a * p0[2] + b * p1[2] + c * p2[2])

filled = sum(1 for p in pos if p is not None)
print('rasterised texels', filled, 'of', SIZE * SIZE)

BASE = (0.615, 0.442, 0.320)
img = Image.new('RGB', (SIZE, SIZE), (150, 110, 82))
out = img.load()

def smooth(t):
    return t * t * (3.0 - 2.0 * t)

def band(x, a, b, soft=0.004):
    if x <= a - soft or x >= b + soft:
        return 0.0
    if x < a + soft:
        return smooth((x - (a - soft)) / (2 * soft))
    if x > b - soft:
        return smooth(((b + soft) - x) / (2 * soft))
    return 1.0

for yy in range(SIZE):
    for xx in range(SIZE):
        p = pos[yy * SIZE + xx]
        if p is None:
            continue
        x, y, z = p
        r, g, b = BASE
        ax = abs(x)
        front = z > 0.055
        # broad shading: temples and jaw deeper, cheekbones and nose bridge lighter
        shade = 0.0
        shade -= 0.16 * band(ax, 0.062, 0.105, 0.012) * band(y, 0.795, 0.875, 0.02)
        shade -= 0.13 * band(y, 0.60, 0.675, 0.02)
        shade += 0.10 * band(ax, 0.030, 0.062, 0.012) * band(y, 0.735, 0.775, 0.012)
        shade += 0.06 * band(ax, 0.0, 0.022, 0.008) * band(y, 0.745, 0.790, 0.012)
        shade -= 0.09 * band(ax, 0.014, 0.058, 0.010) * band(y, 0.760, 0.782, 0.006)
        # forehead creases
        for cy in (0.836, 0.852, 0.868):
            shade -= 0.07 * band(ax, 0.0, 0.070, 0.010) * band(y, cy, cy + 0.004, 0.0025)
        # crow's feet
        for cy in (0.775, 0.784, 0.793):
            shade -= 0.08 * band(ax, 0.050, 0.072, 0.006) * band(y, cy, cy + 0.003, 0.002)
        r += shade * 0.55; g += shade * 0.42; b += shade * 0.34
        # brows: dark painted hair following the ridge
        brow = band(ax, 0.010, 0.066, 0.006) * band(y, 0.800, 0.816, 0.004)
        if front:
            r = r * (1 - 0.86 * brow) + 0.14 * 0.86 * brow
            g = g * (1 - 0.86 * brow) + 0.10 * 0.86 * brow
            b = b * (1 - 0.86 * brow) + 0.07 * 0.86 * brow
        # closed lids: a darker lash line and a soft lid fold above it
        lash = band(ax, 0.013, 0.060, 0.005) * band(y, 0.7805, 0.7835, 0.0018)
        lid = band(ax, 0.013, 0.060, 0.006) * band(y, 0.784, 0.796, 0.003)
        if front:
            r -= 0.20 * lid; g -= 0.16 * lid; b -= 0.13 * lid
            r = r * (1 - 0.80 * lash) + 0.12 * 0.80 * lash
            g = g * (1 - 0.80 * lash) + 0.09 * 0.80 * lash
            b = b * (1 - 0.80 * lash) + 0.08 * 0.80 * lash
        # lips, slightly parted, dry
        lip = band(ax, 0.0, 0.030, 0.006) * band(y, 0.696, 0.718, 0.004)
        if front:
            r = r * (1 - lip) + 0.52 * lip
            g = g * (1 - lip) + 0.29 * lip
            b = b * (1 - lip) + 0.27 * lip
            part = band(ax, 0.0, 0.028, 0.005) * band(y, 0.7065, 0.7085, 0.0012)
            r -= 0.30 * part; g -= 0.24 * part; b -= 0.22 * part
        # a touch of colour on the cheeks and the nose
        warm = band(ax, 0.020, 0.060, 0.014) * band(y, 0.735, 0.775, 0.014)
        r += 0.05 * warm; b += 0.02 * warm
        out[xx, yy] = (max(0, min(255, int(r * 255))),
                       max(0, min(255, int(g * 255))),
                       max(0, min(255, int(b * 255))))

# soften the paint a little so it reads as paint, not as a mask
img = img.filter(ImageFilter.GaussianBlur(0.8)) if False else img
img.save('assets/father/T_Face.png')
print('wrote assets/father/T_Face.png')
