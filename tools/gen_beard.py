# The father's beard: a natural white-grey old man's beard.
# A closed loft of 24 ellipse rings from under the chin down to the chest, with
# strand ridges round the form, a centre groove, and vertex colours so the strands
# read in the light without a texture.
import math

SEG = 120
# (y, centre z, half width x, half depth z)
KEY = [
    (0.674, 0.048, 0.058, 0.056),
    (0.656, 0.058, 0.066, 0.068),
    (0.632, 0.070, 0.066, 0.070),
    (0.600, 0.080, 0.062, 0.068),
    (0.572, 0.090, 0.052, 0.058),
    (0.548, 0.098, 0.038, 0.042),
    (0.530, 0.104, 0.022, 0.024),
    (0.516, 0.108, 0.008, 0.008),
]
N = 36

def sample(t):
    # t: 0 at the chin, 1 at the tip
    f = t * (len(KEY) - 1)
    i = min(len(KEY) - 2, int(f))
    u = f - i
    a, b = KEY[i], KEY[i + 1]
    return tuple(a[j] + (b[j] - a[j]) * u for j in range(4))

verts = []
cols = []
uvs = []
for k in range(N):
    t = k / (N - 1.0)
    y, cz, rx, rz = sample(t)
    for i in range(SEG):
        a = 2.0 * math.pi * i / SEG
        ph = 3.1 * y
        ridge = 1.0
        front = math.cos(a)
        groove = 1.0 - 0.20 * math.exp(-(a * a) / 0.014) * max(0.0, front)
        # the beard widens a little as it leaves the jaw, then tapers
        k_ = ridge * groove
        verts.append((rx * k_ * math.sin(a), y, cz + rz * k_ * math.cos(a)))
        # colour: darker in the groove and near the tip, lighter on the ridges
        base = 0.395 - 0.055 * t
        dark = 0.20 * math.exp(-(a * a) / 0.014) * max(0.0, front) + 0.11 * t
        light = (0.022 * max(0.0, math.sin(23.0 * a + ph)) + 0.017 * max(0.0, math.sin(37.0 * a + 2.2 + ph * 1.7))
                 + 0.012 * max(0.0, math.sin(53.0 * a + 4.1 + ph * 0.6)))
        r = base - dark + light
        g = base - 0.006 - dark + light * 0.95
        b = base - 0.030 - dark * 0.95 + light * 0.9
        cols.append((max(0.0, min(1.0, r)), max(0.0, min(1.0, g)), max(0.0, min(1.0, b))))
        uvs.append((i / float(SEG), t))

faces = []
for k in range(N - 1):
    for i in range(SEG):
        a = k * SEG + i + 1
        b = k * SEG + (i + 1) % SEG + 1
        c = (k + 1) * SEG + (i + 1) % SEG + 1
        d = (k + 1) * SEG + i + 1
        faces.append((a, b, c))
        faces.append((a, c, d))

# close the top and the tip
y, cz, rx, rz = KEY[0]
top = len(verts) + 1
verts.append((0.0, y + 0.006, cz))
cols.append((0.42, 0.41, 0.39))
uvs.append((0.5, 0.0))
y, cz, rx, rz = KEY[-1]
bot = len(verts) + 1
verts.append((0.0, y - 0.008, cz + 0.002))
cols.append((0.42, 0.41, 0.39))
uvs.append((0.5, 1.0))
for i in range(SEG):
    faces.append((top, (i + 1) % SEG + 1, i + 1))
base = (N - 1) * SEG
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
for i, v in enumerate(verts):
    c = cols[i]
    out.append('v %.5f %.5f %.5f %.4f %.4f %.4f' % (v[0], v[1], v[2], c[0], c[1], c[2]))
for t_ in uvs:
    out.append('vt %.5f %.5f' % t_)
for n_ in nrm:
    l = math.sqrt(sum(c * c for c in n_)) or 1.0
    out.append('vn %.4f %.4f %.4f' % (n_[0] / l, n_[1] / l, n_[2] / l))
for f in faces:
    out.append('f %d/%d/%d %d/%d/%d %d/%d/%d' % (f[0], f[0], f[0], f[1], f[1], f[1], f[2], f[2], f[2]))
open('assets/father/mh_beard.obj', 'w').write('\n'.join(out) + '\n')
print('beard verts', len(verts), 'faces', len(faces),
      'y %.3f..%.3f' % (min(v[1] for v in verts), max(v[1] for v in verts)))
