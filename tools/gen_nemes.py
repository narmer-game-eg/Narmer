# The father's nemes: cloth over the skull, cut away from the brow down so the
# whole face is open, with a band across the forehead and lappets falling to the
# chest. Parametric rings, no sphere, no shards.
import math

CX, CZ = 0.0, 0.02          # skull axis in head-local coords
OUT = 0.014                 # cloth clearance over the skull
SEG = 28

def ring(y, r, a0, a1, n=SEG):
    pts = []
    for i in range(n + 1):
        a = math.radians(a0 + (a1 - a0) * i / n)
        pts.append((CX + (r + OUT) * math.sin(a), y, CZ + (r + OUT) * math.cos(a)))
    return pts

def strip(rows):
    verts = []
    faces = []
    n = len(rows[0])
    for row in rows:
        verts.extend(row)
    for k in range(len(rows) - 1):
        for i in range(n - 1):
            a = k * n + i + 1
            faces.append((a, a + 1, a + n + 1))
            faces.append((a, a + n + 1, a + n))
    return verts, faces

verts = []
faces = []

def add(rows):
    v, f = strip(rows)
    off = len(verts)
    verts.extend(v)
    faces.extend([(a + off, b + off, c + off) for a, b, c in f])

# cap over the skull, closed all the way round, down to the brow band
add([
    ring(0.924, 0.020, 0, 360),
    ring(0.912, 0.062, 0, 360),
    ring(0.892, 0.086, 0, 360),
    ring(0.868, 0.096, 0, 360),
    ring(0.845, 0.100, 0, 360),
])
# the band across the forehead: a second ring just under the cap edge
add([
    ring(0.845, 0.100, 0, 360),
    ring(0.812, 0.102, 0, 360),
])
# lappets falling past the jaw toward the chest, face left open between them
add([
    ring(0.812, 0.102, 56, 130),
    ring(0.745, 0.118, 56, 130),
    ring(0.672, 0.130, 56, 130),
    ring(0.600, 0.140, 56, 130),
])
add([
    ring(0.812, 0.102, 230, 304),
    ring(0.745, 0.118, 230, 304),
    ring(0.672, 0.130, 230, 304),
    ring(0.600, 0.140, 230, 304),
])
# the back of the cloth, down over the nape
add([
    ring(0.812, 0.102, 130, 230),
    ring(0.750, 0.120, 130, 230),
    ring(0.686, 0.132, 130, 230),
])

nrm = [[0.0, 0.0, 0.0] for _ in verts]
def sub(u, v): return (u[0] - v[0], u[1] - v[1], u[2] - v[2])
def cross(u, v): return (u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0])
for f in faces:
    A, B, C = verts[f[0] - 1], verts[f[1] - 1], verts[f[2] - 1]
    n = cross(sub(B, A), sub(C, A))
    for idx in f:
        nrm[idx - 1][0] += n[0]; nrm[idx - 1][1] += n[1]; nrm[idx - 1][2] += n[2]

# uv: u around the cloth, v along the fall, so stripes follow the cloth
uvs = []
for p in verts:
    u = (math.atan2(p[0] - CX, p[2] - CZ) / (2 * math.pi)) + 0.5
    uvs.append((u * 2.0, (p[1] - 0.58) * 2.6))

out = ['g nemes', 's 1']
for v in verts:
    out.append('v %.5f %.5f %.5f' % v)
for t in uvs:
    out.append('vt %.4f %.4f' % t)
for n_ in nrm:
    l = math.sqrt(sum(c * c for c in n_)) or 1.0
    out.append('vn %.4f %.4f %.4f' % (n_[0] / l, n_[1] / l, n_[2] / l))
for f in faces:
    out.append('f %d/%d/%d %d/%d/%d %d/%d/%d' % (f[0], f[0], f[0], f[1], f[1], f[1], f[2], f[2], f[2]))
open('assets/father/mh_nemes.obj', 'w').write('\n'.join(out) + '\n')
print('nemes verts', len(verts), 'faces', len(faces),
      'y %.3f..%.3f' % (min(v[1] for v in verts), max(v[1] for v in verts)))
