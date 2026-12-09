# Linen sheet over the father where he lies on the bed.
# Built as a lofted cloth: each cross-section runs from the mattress edge up over
# the body and back down to the mattress on the other side, so the surface has its
# own topology and never stretches a triangle across a gap.
import math

Y0, Z0 = 0.605, -0.10          # lying transform offset (world y = 0.635 + z_local, z = -0.10 - y_local)
MT = 0.50                      # mattress top
THICK = 0.014                  # cloth clearance over the body

V = []
for ln in open('assets/father/mh_torso_cut.obj'):
    p = ln.split()
    if p and p[0] == 'v':
        V.append((float(p[1]), float(p[2]), float(p[3])))
# world lying coords: x = x_local, y = z_local + Y0, z = -y_local + Z0
LY = [(v[0], v[2] + Y0, -v[1] + Z0) for v in V]
zs = [p[2] for p in LY]
xs = [p[0] for p in LY]
ys = [p[1] for p in LY]
ZMIN, ZMAX = min(zs), max(zs)
XMIN, XMAX = min(xs), max(xs)
print('body bbox x %.3f..%.3f y %.3f..%.3f z %.3f..%.3f' % (XMIN, XMAX, min(ys), max(ys), ZMIN, ZMAX))

# keep the sheet off the head: it starts below the chin, so the face stays out
ZTOP = ZMIN + 0.34
ZBOT = ZMAX + 0.12

NS = 96                        # slices along the body
NC = 5                         # points on each drape flank
HALF = 0.56                    # cloth reaches the mattress edge

XS = 21                        # samples across the body, so the cloth follows
                               # the body's own contour instead of tenting from
                               # one centre point (arms and feet poked through)
bandw = (ZBOT - ZTOP) / NS * 2.8
tops = []
halfs = []
for s in range(NS):
    z = ZTOP + (ZBOT - ZTOP) * s / (NS - 1)
    band = [p for p in LY if abs(p[2] - z) < bandw]
    if band:
        a = max(abs(p[0]) for p in band) + 0.012
    else:
        a = 0.10
    a = min(a, 0.53)
    row_h = []
    for i in range(XS):
        x = -a + 2.0 * a * i / (XS - 1.0)
        near = [p[1] for p in band if abs(p[0] - x) < 0.09]
        h = max(near) if near else MT
        row_h.append(min(max(h + THICK, MT + 0.010), MT + 0.46))
    tops.append(row_h)
    halfs.append(a)

raw = [list(r) for r in tops]

# smooth along the body and across it, so a step in the body never becomes a fold
for _ in range(2):
    sm = []
    for s in range(NS):
        lo, hi = max(0, s - 2), min(NS - 1, s + 2)
        n = hi - lo + 1
        sm.append([sum(tops[k][i] for k in range(lo, hi + 1)) / n for i in range(XS)])
    tops = sm
for s in range(NS):
    for _ in range(2):
        h = tops[s]
        tops[s] = [h[0]] + [(h[i - 1] + 2.0 * h[i] + h[i + 1]) / 4.0 for i in range(1, XS - 1)] + [h[XS - 1]]
rawhalfs = list(halfs)
dil = []
for s in range(NS):
    lo, hi = max(0, s - 5), min(NS - 1, s + 5)
    dil.append(max(halfs[lo:hi + 1]))
halfs = dil
for _ in range(3):
    sm = []
    for s in range(NS):
        lo, hi = max(0, s - 4), min(NS - 1, s + 4)
        n = hi - lo + 1
        sm.append(sum(halfs[lo:hi + 1]) / n)
    halfs = sm
halfs = [max(a, b) for a, b in zip(halfs, rawhalfs)]
halfs = [min(a, 0.53) for a in halfs]

# the shape of his feet under the cloth at the foot end: two low lobes, so the
# silhouette says feet without any geometry poking through
for s in range(NS):
    z = ZTOP + (ZBOT - ZTOP) * s / (NS - 1)
    f = (z - (ZBOT - 0.22)) / 0.22
    if 0.0 < f < 1.0:
        bump = 0.022 * math.sin(math.pi * f)
        for i in range(XS):
            x = -0.50 + 1.0 * i / (XS - 1.0)
            tops[s][i] += bump * (math.exp(-((x - 0.085) ** 2) / 0.012) + math.exp(-((x + 0.085) ** 2) / 0.012))

# the cloth may never sink below the body: the smoothed surface is raised to the
# body's own height wherever the body is higher
for s in range(NS):
    for i in range(XS):
        if raw[s][i] > tops[s][i]:
            tops[s][i] = raw[s][i]

# one last smoothing across the foot end, so the silhouette falls as one curve
# instead of carrying the two foot lobes as ridges
for s in range(max(0, NS - 5), NS):
    h = tops[s]
    tops[s] = [h[0]] + [(h[i - 1] + 2.0 * h[i] + h[i + 1]) / 4.0 for i in range(1, XS - 1)] + [h[XS - 1]]

rows = []
for s in range(NS):
    z = ZTOP + (ZBOT - ZTOP) * s / (NS - 1)
    h = tops[s]
    a = halfs[s]
    row = []
    # left flank: mattress edge up to the body side
    for i in range(NC):
        f = i / (NC - 1.0)
        x = -HALF + (HALF - a) * f
        ease = 0.5 - 0.5 * math.cos(math.pi * f)
        y = MT + 0.004 + (h[0] - MT - 0.004) * ease
        row.append((x, y, z))
    # across the body, following the body's contour
    for i in range(XS):
        x = -a + 2.0 * a * i / (XS - 1.0)
        row.append((x, h[i] + 0.004, z))
    # right flank: body side down to the mattress edge
    for i in range(NC):
        f = i / (NC - 1.0)
        x = a + (HALF - a) * f
        ease = 0.5 + 0.5 * math.cos(math.pi * f)
        y = MT + 0.004 + (h[XS - 1] - MT - 0.004) * ease
        row.append((x, y, z))
    rows.append(row)

NX = len(rows[0])
verts = []
for row in rows:
    verts.extend(row)
faces = []
for k in range(NS - 1):
    for i in range(NX - 1):
        a = k * NX + i + 1
        b = a + 1
        c = a + NX + 1
        d = a + NX
        faces.append((a, b, c))
        faces.append((a, c, d))

nrm = [[0.0, 0.0, 0.0] for _ in verts]
def sub(u, v): return (u[0] - v[0], u[1] - v[1], u[2] - v[2])
def cross(u, v): return (u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0])
for f in faces:
    A, B, C = verts[f[0] - 1], verts[f[1] - 1], verts[f[2] - 1]
    n = cross(sub(B, A), sub(C, A))
    for idx in f:
        nrm[idx - 1][0] += n[0]; nrm[idx - 1][1] += n[1]; nrm[idx - 1][2] += n[2]

# self check: no body point may sit above the cloth, or he shows through it
def cloth_y(x, z):
    s = (z - ZTOP) / (ZBOT - ZTOP) * (NS - 1)
    s0 = max(0, min(NS - 2, int(math.floor(s))))
    u = s - s0
    out = 0.0
    for k, w in ((s0, 1.0 - u), (s0 + 1, u)):
        row = rows[k]
        if x <= row[0][0]:
            y = row[0][1]
        elif x >= row[-1][0]:
            y = row[-1][1]
        else:
            for i in range(len(row) - 1):
                if row[i][0] <= x <= row[i + 1][0]:
                    span = row[i + 1][0] - row[i][0]
                    f = 0.0 if span < 1e-9 else (x - row[i][0]) / span
                    y = row[i][1] + (row[i + 1][1] - row[i][1]) * f
                    break
        out += y * w
    return out
bad = 0
worst = 0.0
for (x, y, z) in LY:
    if z < ZTOP or z > ZBOT or abs(x) > HALF - 0.01:
        continue
    d = y - cloth_y(x, z)
    if d > 0.002:
        bad += 1
        if d > worst:
            worst = d
            who = (x, y, z, d)
if bad:
    print('worst at x %.3f y %.3f z %.3f by %.3f' % who)
print('poke-through: %d body points above the cloth, worst %.3f' % (bad, worst))

out = ['g cloth', 's 1']
for v in verts:
    out.append('v %.5f %.5f %.5f' % v)
for n_ in nrm:
    l = math.sqrt(sum(c * c for c in n_)) or 1.0
    out.append('vn %.4f %.4f %.4f' % (n_[0] / l, n_[1] / l, n_[2] / l))
for f in faces:
    out.append('f %d//%d %d//%d %d//%d' % (f[0], f[0], f[1], f[1], f[2], f[2]))
open('assets/father/bed_cloth.obj', 'w').write('\n'.join(out) + '\n')
print('cloth verts', len(verts), 'faces', len(faces), 'z %.3f..%.3f' % (ZTOP, ZBOT), 'peak %.3f' % max(v[1] for v in verts))
