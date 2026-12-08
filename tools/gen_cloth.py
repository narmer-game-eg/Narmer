# Linen sheet over the father where he lies on the bed.
# Built as a lofted cloth: each cross-section runs from the mattress edge up over
# the body and back down to the mattress on the other side, so the surface has its
# own topology and never stretches a triangle across a gap.
import math

Y0, Z0 = 0.635, -0.10          # lying transform offset (world y = 0.635 + z_local, z = -0.10 - y_local)
MT = 0.50                      # mattress top
THICK = 0.014                  # cloth clearance over the body

V = []
for ln in open('assets/father/mh_torso.obj'):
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
ZBOT = ZMAX + 0.18

NS = 96                        # slices along the body
NC = 5                         # points on each drape flank
HALF = 0.50                    # cloth reaches the mattress edge

tops = []
halfs = []
for s in range(NS):
    z = ZTOP + (ZBOT - ZTOP) * s / (NS - 1)
    band = [p for p in LY if abs(p[2] - z) < (ZBOT - ZTOP) / NS * 1.6]
    if band:
        top = max(p[1] for p in band) + THICK
        a = max(abs(p[0]) for p in band) + 0.012
    else:
        top = MT + 0.006
        a = 0.10
    tops.append(min(max(top, MT + 0.010), MT + 0.30))
    halfs.append(min(a, 0.46))

# the sheet lies on the body: a step in the body's own silhouette must not
# become a fold in the cloth, so the height is smoothed along the body
for _ in range(4):
    sm = []
    for s in range(NS):
        lo, hi = max(0, s - 3), min(NS - 1, s + 3)
        sm.append(sum(tops[lo:hi + 1]) / (hi - lo + 1))
    tops = sm
for _ in range(2):
    sm = []
    for s in range(NS):
        lo, hi = max(0, s - 3), min(NS - 1, s + 3)
        sm.append(sum(halfs[lo:hi + 1]) / (hi - lo + 1))
    halfs = sm

rows = []
for s in range(NS):
    z = ZTOP + (ZBOT - ZTOP) * s / (NS - 1)
    top = tops[s]
    a = halfs[s]
    row = []
    # left flank: mattress edge up to the body side
    for i in range(NC):
        f = i / (NC - 1.0)
        x = -HALF + (HALF - a) * f
        ease = 0.5 - 0.5 * math.cos(math.pi * f)
        y = MT + 0.004 + (top - MT - 0.004) * ease
        row.append((x, y, z))
    # across the top of the body
    row.append((0.0, top + 0.004, z))
    # right flank: body side down to the mattress edge
    for i in range(NC):
        f = i / (NC - 1.0)
        x = a + (HALF - a) * f
        ease = 0.5 + 0.5 * math.cos(math.pi * f)
        y = MT + 0.004 + (top - MT - 0.004) * ease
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
