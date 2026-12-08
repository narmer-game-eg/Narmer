# The body is only here to give the sheet its shape, and his feet point up out of
# the bed. Cut the mesh at the ankles so the sheet can fall to the mattress in one
# smooth curve instead of tenting over the toes.
LIM = -0.70          # model y; below this is foot
src = 'assets/father/mh_torso.obj'
V = []
F = []
for ln in open(src):
    p = ln.split()
    if not p:
        continue
    if p[0] == 'v':
        V.append((float(p[1]), float(p[2]), float(p[3])))
    elif p[0] == 'f':
        F.append([int(t.split('/')[0]) for t in p[1:]])
keep = [f for f in F if all(V[i - 1][1] > LIM for i in f)]
used = sorted({i for f in keep for i in f})
remap = {old: n + 1 for n, old in enumerate(used)}
out = ['g torso']
for i in used:
    out.append('v %.5f %.5f %.5f' % V[i - 1])
for f in keep:
    out.append('f ' + ' '.join(str(remap[i]) for i in f))
open('assets/father/mh_torso_cut.obj', 'w').write('\n'.join(out) + '\n')
print('torso cut: %d faces of %d, %d verts' % (len(keep), len(F), len(used)))
