# Nemes cloth: wide gold and deep blue bands, running along V so that with
# cylindrical UVs (U around the head, V up it) the bands wrap the cloth as rings.
import math
import struct
import zlib

W, H = 256, 256
BANDS = 7                      # band pairs over the height of the cloth
GOLD = (0.66, 0.60, 0.47)
BLUE = (0.33, 0.37, 0.45)

def lerp(a, b, t):
    return tuple(a[i] + (b[i] - a[i]) * t for i in range(3))

def colour(v):
    # v: 0 at the nape, 1 at the crown
    x = v * BANDS * 2.0
    f = x % 2.0
    edge = 0.12
    if f < edge:
        t = 0.5 + 0.5 * (f / edge)
    elif f > 2.0 - edge:
        t = 0.5 * ((2.0 - f) / edge)
    else:
        t = 0.0 if f < 1.0 else 1.0
    base = lerp(GOLD, BLUE, t)
    # cloth grain: a faint weave, deterministic so the file is stable
    grain = 0.012 * math.sin(v * 900.0) + 0.010 * math.sin(v * 233.0 + 1.7)
    return tuple(max(0.0, min(1.0, c + grain)) for c in base)

rows = []
for y in range(H):
    v = y / (H - 1.0)
    r, g, b = colour(v)
    px = bytes([int(r * 255), int(g * 255), int(b * 255)] * W)
    rows.append(b'\x00' + px)
raw = b''.join(rows)

def chunk(tag, data):
    return (struct.pack('>I', len(data)) + tag + data +
            struct.pack('>I', zlib.crc32(tag + data) & 0xffffffff))

png = b'\x89PNG\r\n\x1a\n'
png += chunk(b'IHDR', struct.pack('>IIBBBBB', W, H, 8, 2, 0, 0, 0))
png += chunk(b'IDAT', zlib.compress(raw, 9))
png += chunk(b'IEND', b'')
open('assets/father/T_NemesBands.png', 'wb').write(png)
print('wrote T_NemesBands.png', W, H, len(png), 'bytes')
