# Paints the face as vertex colours on the head and body meshes.
# Vertex colours avoid UV islands entirely: every vertex gets its colour from its
# own position, so there are no seams and no mosaic.
import math
import sys

BASE = (0.648, 0.478, 0.356)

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

def paint(x, y, z):
    r, g, b = BASE
    ax = abs(x)
    front = z > 0.055
    shade = 0.0
    shade -= 0.24 * band(ax, 0.058, 0.108, 0.012) * band(y, 0.795, 0.878, 0.02)
    shade -= 0.20 * band(y, 0.598, 0.678, 0.02)
    shade += 0.15 * band(ax, 0.030, 0.064, 0.012) * band(y, 0.735, 0.775, 0.012)
    shade += 0.10 * band(ax, 0.0, 0.024, 0.008) * band(y, 0.745, 0.792, 0.012)
    shade -= 0.14 * band(ax, 0.014, 0.058, 0.010) * band(y, 0.758, 0.783, 0.006)
    for cy in (0.836, 0.852, 0.868):
        shade -= 0.10 * band(ax, 0.0, 0.070, 0.010) * band(y, cy, cy + 0.004, 0.0025)
    for cy in (0.775, 0.784, 0.793):
        shade -= 0.11 * band(ax, 0.050, 0.072, 0.006) * band(y, cy, cy + 0.003, 0.002)
    r += shade * 0.55; g += shade * 0.42; b += shade * 0.34
    brow = 0.0
    t = (ax - 0.014) / (0.062 - 0.014)
    if 0.0 < t < 1.0:
        yc = 0.8038 + 0.0088 * math.sin(math.pi * min(1.0, t * 0.92))
        half = 0.0016 + 0.0026 * math.sin(math.pi * min(1.0, t * 0.95))
        d = abs(y - yc) / half
        if d < 1.0:
            along = min(1.0, min(t, 1.0 - t) / 0.16)
            brow = (1.0 - d * d) * along
    if front and brow > 0:
        k = 0.84 * brow * (0.42 + 0.58 * min(1.0, t / 0.5))
        r = r * (1 - k) + 0.16 * k
        g = g * (1 - k) + 0.12 * k
        b = b * (1 - k) + 0.09 * k
    lash = band(ax, 0.013, 0.060, 0.005) * band(y, 0.7805, 0.7835, 0.0018)
    lid = band(ax, 0.013, 0.060, 0.006) * band(y, 0.784, 0.796, 0.003)
    if front:
        r -= 0.20 * lid; g -= 0.16 * lid; b -= 0.13 * lid
        k = 0.80 * lash
        r = r * (1 - k) + 0.12 * k
        g = g * (1 - k) + 0.09 * k
        b = b * (1 - k) + 0.08 * k
    corner = band(ax, 0.024, 0.034, 0.004) * band(y, 0.697, 0.705, 0.003)
    if front:
        shade -= 0.20 * corner
    lip = band(ax, 0.0, 0.027, 0.006) * band(y, 0.700, 0.714, 0.004)
    if front and lip > 0:
        lipk = 0.34 * lip
        r = r * (1 - lipk) + 0.47 * lipk
        g = g * (1 - lipk) + 0.33 * lipk
        b = b * (1 - lipk) + 0.30 * lipk
        part = band(ax, 0.0, 0.027, 0.005) * band(y, 0.7072, 0.7082, 0.0007)
        r -= 0.17 * part; g -= 0.14 * part; b -= 0.12 * part
    # soften the folds the old-man mesh carries, so he reads still rather than grinning
    fold = band(ax, 0.016, 0.046, 0.010) * band(y, 0.704, 0.746, 0.008)
    shade += 0.13 * fold
    hollow = band(ax, 0.044, 0.072, 0.010) * band(y, 0.712, 0.748, 0.008)
    shade += 0.08 * hollow
    warm = band(ax, 0.020, 0.060, 0.014) * band(y, 0.735, 0.775, 0.014)
    r += 0.05 * warm; b += 0.02 * warm
    return (max(0.0, min(1.0, r)), max(0.0, min(1.0, g)), max(0.0, min(1.0, b)))

def convert(src, dst):
    out = []
    n = 0
    for ln in open(src):
        p = ln.split()
        if p and p[0] == 'v' and len(p) >= 4:
            x, y, z = float(p[1]), float(p[2]), float(p[3])
            r, g, b = paint(x, y, z)
            out.append('v %.5f %.5f %.5f %.4f %.4f %.4f' % (x, y, z, r, g, b))
            n += 1
        else:
            out.append(ln.rstrip('\n'))
    open(dst, 'w').write('\n'.join(out) + '\n')
    print(dst, 'verts painted', n)

convert('assets/father/mh_head.obj', 'assets/father/mh_head_vc.obj')
convert('assets/father/mh_torso.obj', 'assets/father/mh_torso_vc.obj')
