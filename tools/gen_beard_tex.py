# The father's beard texture: fine white-grey strands running along V, clumped
# along U, so with cylindrical UVs the strands fall down the beard instead of
# ringing it. Subtle: the shape carries the form, this only breaks the surface.
import math
import struct
import zlib

W, H = 256, 256
BASE = (0.580, 0.572, 0.548)

def png(path, px):
    raw = b''.join(b'\x00' + bytes(row) for row in px)
    def chunk(t, d):
        c = struct.pack('>I', len(d)) + t + d
        return c + struct.pack('>I', zlib.crc32(t + d) & 0xffffffff)
    hdr = struct.pack('>IIBBBBB', W, H, 8, 2, 0, 0, 0)
    open(path, 'wb').write(b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', hdr)
                           + chunk(b'IDAT', zlib.compress(raw, 9)) + chunk(b'IEND', b''))

px = []
for y in range(H):
    v = y / (H - 1.0)
    row = []
    for x in range(W):
        u = x / float(W)
        # strands: a few incommensurate periods, so no stripe repeats
        s = (0.55 * math.sin(2 * math.pi * (u * 34.0) + 1.1 * math.sin(2 * math.pi * u * 5.0))
             + 0.30 * math.sin(2 * math.pi * (u * 61.0) + 0.7)
             + 0.15 * math.sin(2 * math.pi * (u * 97.0) + 2.3 * v))
        # clumps that wander a little down the length
        s += 0.35 * math.sin(2 * math.pi * (u * 11.0 + 0.08 * v))
        # gaps between strands read darker than the strands themselves
        gap = max(0.0, math.sin(2 * math.pi * (u * 34.0) + 1.1 * math.sin(2 * math.pi * u * 5.0)))
        k = 1.0 + 0.085 * s - 0.06 * gap
        # shadow under the chin, slightly lighter and wispier at the tip
        k *= 0.80 + 0.20 * min(1.0, v * 3.0)
        k *= 1.0 + 0.06 * v
        r = BASE[0] * k
        g = BASE[1] * k
        b = BASE[2] * k * 1.01
        row += [max(0, min(255, int(c * 255))) for c in (r, g, b)]
    px.append(row)
png('assets/father/T_BeardStrands.png', px)
print('beard texture', W, H)
