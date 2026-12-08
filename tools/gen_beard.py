# The father's beard: one clean tapered form from the jaw down to the chest.
# A closed loft of ellipse rings with capped ends. No shards, no strand cones.
import math

SEG = 24
# (y, centre z, half width x, half depth z)
ROWS = [
    (0.688, 0.098, 0.076, 0.058),
    (0.672, 0.104, 0.081, 0.062),
    (0.648, 0.109, 0.079, 0.060),
    (0.620, 0.116, 0.071, 0.053),
    (0.594, 0.122, 0.059, 0.043),
    (0.572, 0.127, 0.044, 0.031),
    (0.556, 0.130, 0.024, 0.017),
]

verts = []
for (y, cz, rx, rz) in ROWS:
    for i in range(SEG):
        a = 2.0 * math.pi * i / SEG
        # vertical strands: a shallow ridge per lobe, and a centre groove down the front
        ridge = 1.0 + 0.035 * math.cos(9.0 * a)
        front = math.cos(a)
        groove = 1.0 - 0.10 * math.exp(-((a - 0.0) ** 2) / 0.02) * max(0.0, front)
        k = ridge * groove
        verts.append((rx * k * math.sin(a), y, cz + rz * k * math.cos(a)))

faces = []
for k in range(len(ROWS) - 1):
    for i in range(SEG):
        a = k * SEG + i + 1
        b = k * SEG + (i + 1) % SEG + 1
        c = (k + 1) * SEG + (i + 1) % SEG + 1
        d = (k + 1) * SEG + i + 1
        faces.append((a, b, c))
        faces.append((a, c, d))

# cap the top and the bottom so the form is closed
top = len(verts) + 1
y, cz, rx, rz = ROWS[0]
verts.append((0.0, y + 0.004, cz))
bot = len(verts) + 1
y, cz, rx, rz = ROWS[-1]
verts.append((0.0, y - 0.006, cz))
for i in range(SEG):
    faces.append((top, (i + 1) % SEG + 1, i + 1))
base = (len(ROWS) - 1) * SEG
for i in range(SEG):
    faces.append((bot, base + i + 1, base + (i + 1) % SEG + 1))

nrm = [[0.0, 0.0, 0.0] for _ in verts]
def sub(u, v): return (u[0] - v[0], u[1] - v[1], u[2] - v[2])
def cross(u, v): return (u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0])
for f in faces:
    A, B, C = verts[f[0] - 1], verts[f[1] - 1], verts[f[2] - 1]
    n = cross(sub(B, A), sub(C, A))
    for idx in f:
        nrm[idx - 1][0] += n[0]; nrm[idx - 1][1] += n[1]; nrm[idx - 1][2] += n[2]

out = ['g beard', 's 1']
for v in verts:
    out.append('v %.5f %.5f %.5f' % v)
for n_ in nrm:
    l = math.sqrt(sum(c * c for c in n_)) or 1.0
    out.append('vn %.4f %.4f %.4f' % (n_[0] / l, n_[1] / l, n_[2] / l))
for f in faces:
    out.append('f %d//%d %d//%d %d//%d' % (f[0], f[0], f[1], f[1], f[2], f[2]))
open('assets/father/mh_beard.obj', 'w').write('\n'.join(out) + '\n')
print('beard verts', len(verts), 'faces', len(faces),
      'y %.3f..%.3f' % (min(v[1] for v in verts), max(v[1] for v in verts)))
