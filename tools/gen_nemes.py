# The father's nemes.
# The cap is the skull itself: every vertex of the head is pushed out along its
# own normal by 15 mm and the faces inside the face opening are dropped, so the
# cloth cannot float, cannot be too big and cannot leave a gap.
# The lappets are lofted rings falling past the jaw onto the chest.
# UVs are cylindrical (U around the head, V up it), so the bands in the texture
# wrap the cloth as rings instead of checking.
import math

CX, CZ = 0.0, 0.02
PUSH = 0.015
V0, VSPAN = 0.50, 0.42

def uv_of(p):
    u = (math.atan2(p[0] - CX, p[2] - CZ) / (2 * math.pi) + 0.5) * 2.0
    v = (p[1] - V0) / VSPAN
    return (u, v)

# ---- the head mesh ----
V = []
F = []
for ln in open('assets/father/mh_head.obj'):
    q = ln.split()
    if not q:
        continue
    if q[0] == 'v':
        V.append((float(q[1]), float(q[2]), float(q[3])))
    elif q[0] == 'f':
        F.append([int(t.split('/')[0]) - 1 for t in q[1:]])

nrm = [[0.0, 0.0, 0.0] for _ in V]
for f in F:
    for i in range(1, len(f) - 1):
        a, b, c = V[f[0]], V[f[i]], V[f[i + 1]]
        u1 = (b[0] - a[0], b[1] - a[1], b[2] - a[2])
        u2 = (c[0] - a[0], c[1] - a[1], c[2] - a[2])
        n = (u1[1] * u2[2] - u1[2] * u2[1], u1[2] * u2[0] - u1[0] * u2[2], u1[0] * u2[1] - u1[1] * u2[0])
        for idx in f:
            nrm[idx][0] += n[0]; nrm[idx][1] += n[1]; nrm[idx][2] += n[2]

def norm(v):
    l = math.sqrt(sum(c * c for c in v)) or 1.0
    return (v[0] / l, v[1] / l, v[2] / l)

N = [norm(n) for n in nrm]
P = [(V[i][0] + N[i][0] * PUSH, V[i][1] + N[i][1] * PUSH, V[i][2] + N[i][2] * PUSH) for i in range(len(V))]

def centroid(f):
    n = len(f)
    return (sum(V[i][0] for i in f) / n, sum(V[i][1] for i in f) / n, sum(V[i][2] for i in f) / n)

def in_opening(c):
    # the face opening: front of the head from the hairline down, between the temples
    if c[1] >= 0.868:
        return False
    if c[2] <= 0.030:
        return False
    return abs(c[0]) < 0.090

cap_faces = [f for f in F if centroid(f)[1] > 0.700 and not in_opening(centroid(f))]

# ---- emit ----
out_v = []
out_vt = []
out_vn = []
out_f = []

def emit_face(f, pos, uv, no):
    base = len(out_v) + 1
    for i in f:
        out_v.append(pos[i])
        out_vt.append(uv[i])
        out_vn.append(no[i])
    idx = list(range(base, base + len(f)))
    out_f.append('f ' + ' '.join('%d/%d/%d' % (i, i, i) for i in idx))

for f in cap_faces:
    emit_face(f, P, [uv_of(P[i]) for i in range(len(P))], N)
cap_verts = len(out_v)

# ---- lappets: rings falling past the jaw onto the chest ----
SEG = 28

def ring(y, r, a0, a1, n=SEG, dz=0.0):
    pts = []
    for i in range(n + 1):
        a = math.radians(a0 + (a1 - a0) * i / n)
        pts.append((CX + (r + PUSH) * math.sin(a), y, CZ + dz + (r + PUSH) * math.cos(a)))
    return pts

def skull_r(y, tol=0.010):
    rr = [math.hypot(v[0] - CX, v[2] - CZ) for v in V if abs(v[1] - y) < tol]
    return (max(rr) if rr else 0.05) + 0.002

def add_strip(rows):
    n = len(rows[0])
    base = len(out_v)
    flat = [p for row in rows for p in row]
    for p in flat:
        out_v.append(p)
        out_vt.append(uv_of(p))
    # normals from the strip itself
    acc = [[0.0, 0.0, 0.0] for _ in flat]
    for k in range(len(rows) - 1):
        for i in range(n - 1):
            a = k * n + i
            b, c, d = a + 1, a + n + 1, a + n
            tri = [(a, b, c), (a, c, d)]
            for t in tri:
                A, B, C = flat[t[0]], flat[t[1]], flat[t[2]]
                u1 = (B[0] - A[0], B[1] - A[1], B[2] - A[2])
                u2 = (C[0] - A[0], C[1] - A[1], C[2] - A[2])
                nn = (u1[1] * u2[2] - u1[2] * u2[1], u1[2] * u2[0] - u1[0] * u2[2], u1[0] * u2[1] - u1[1] * u2[0])
                for idx in t:
                    acc[idx][0] += nn[0]; acc[idx][1] += nn[1]; acc[idx][2] += nn[2]
    for a in acc:
        out_vn.append(norm(a))
    for k in range(len(rows) - 1):
        for i in range(n - 1):
            a = base + k * n + i + 1
            b = a + 1
            c = a + n + 1
            d = a + n
            out_f.append('f %d/%d/%d %d/%d/%d %d/%d/%d' % (a, a, a, b, b, b, c, c, c))
            out_f.append('f %d/%d/%d %d/%d/%d %d/%d/%d' % (a, a, a, c, c, c, d, d, d))

# Each lappet follows the head's own surface from the temple down the jaw, so it
# touches the jaw instead of standing off it.
SURF = [(v[1], math.atan2(v[0] - CX, v[2] - CZ), math.hypot(v[0] - CX, v[2] - CZ)) for v in V]

def surf_r(y, a, dy=0.012, da=0.09):
    best = 0.0
    for (vy, va, vr) in SURF:
        if abs(vy - y) > dy:
            continue
        d = abs(va - a)
        if d > math.pi:
            d = 2 * math.pi - d
        if d < da and vr > best:
            best = vr
    return best if best > 0.0 else skull_r(y)

def lappet(a0, a1, ys, n=10):
    rows = []
    for y in ys:
        mid = math.radians((a0 + a1) / 2.0)
        r = surf_r(y, mid) + 0.008
        if rows:
            prev = math.hypot(rows[-1][0][0], rows[-1][0][2] - CZ)
            r = min(r, prev * 1.10)
        row = []
        for i in range(n + 1):
            a = math.radians(a0 + (a1 - a0) * i / n)
            row.append((r * math.sin(a), y, CZ + r * math.cos(a)))
        rows.append(row)
        print('  lappet y %.3f r %.4f' % (y, r))
    return rows

YS = [0.872, 0.834, 0.796, 0.758, 0.720, 0.682, 0.644, 0.606]
add_strip(lappet(56, 102, YS))
add_strip(lappet(258, 304, YS))

lines = ['g nemes', 's 1']
lines += ['v %.5f %.5f %.5f' % p for p in out_v]
lines += ['vt %.4f %.4f' % t for t in out_vt]
lines += ['vn %.4f %.4f %.4f' % n for n in out_vn]
lines += out_f
open('assets/father/mh_nemes.obj', 'w').write('\n'.join(lines) + '\n')
print('nemes verts', len(out_v), 'faces', len(out_f), 'cap faces', len(cap_faces),
      'y %.3f..%.3f' % (min(p[1] for p in out_v), max(p[1] for p in out_v)))
