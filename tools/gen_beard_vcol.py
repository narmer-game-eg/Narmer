# Vertex-colour detail for the beard: darker in the centre groove and at the
# bottom edge, lighter at the outer strands, with a strand rhythm along the fall.
import math

SRC = 'assets/father/mh_beard.obj'
DST = 'assets/father/mh_beard_vc.obj'
out = []
n = 0
for ln in open(SRC):
    p = ln.split()
    if p and p[0] == 'v' and len(p) >= 4:
        x, y, z = float(p[1]), float(p[2]), float(p[3])
        ax = abs(x)
        r, g, b = 0.70, 0.68, 0.64
        groove = max(0.0, 1.0 - ax / 0.014)
        drop = 0.0
        if y < 0.600:
            drop = (0.600 - y) / 0.050
        strand = 0.06 * math.sin(ax * 900.0) + 0.04 * math.sin(y * 260.0)
        k = 0.34 * groove + 0.22 * min(1.0, drop) - strand
        r -= k * 0.9; g -= k * 0.9; b -= k * 0.85
        out.append('v %.5f %.5f %.5f %.4f %.4f %.4f' % (x, y, z, max(0.0, min(1.0, r)), max(0.0, min(1.0, g)), max(0.0, min(1.0, b))))
        n += 1
    else:
        out.append(ln.rstrip('\n'))
open(DST, 'w').write('\n'.join(out) + '\n')
print('beard painted', n)
