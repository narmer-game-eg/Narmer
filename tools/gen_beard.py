# Father's beard: one continuous closed shell that hugs the jaw, plus a closed
# moustache band above the lip. Landmarks measured off assets/father/mh_head.obj
# (crown 0.911, eyes 0.795, nose tip 0.741, mouth 0.705, chin 0.655).
import math, random
random.seed(23)
V=[]
for ln in open('assets/father/mh_head.obj'):
    p=ln.split()
    if p and p[0]=='v': V.append((float(p[1]),float(p[2]),float(p[3])))
CX, CZ = 0.0, 0.045
CYL=[]
for v in V:
    if v[1] > 0.630:
        dx=v[0]-CX; dz=v[2]-CZ
        CYL.append((math.degrees(math.atan2(dx,dz)), v[1], math.sqrt(dx*dx+dz*dz)))
def surf_r(a, y):
    best=0.0
    for (va, vy, vr) in CYL:
        if abs(((va-a+180)%360)-180) < 3.0 and abs(vy-y) < 0.008 and vr > best:
            best=vr
    return best if best > 0 else 0.09
verts=[]; faces=[]
def band(A, rows, top_fn, bot_fn, out_off, in_off, groove, pinch_last=0.45):
    """A closed shell over the given angles: outer skin, inner skin, sealed rim.
    The radius is taken from the head surface on a grid and then smoothed, so the
    shell follows the jaw instead of jumping between vertices."""
    global verts, faces
    n=len(A); base=len(verts)
    tops=[top_fn(a) for a in A]; bots=[bot_fn(a) for a in A]
    R=[[0.0]*n for _ in range(rows)]
    for k in range(rows):
        f=k/(rows-1)
        for i,a in enumerate(A):
            y=tops[i] + (bots[i]-tops[i])*f
            R[k][i]=surf_r(a, y)
    for _ in range(3):                      # smooth across columns
        for k in range(rows):
            row=R[k]
            R[k]=[(row[max(0,i-1)] + row[i] + row[min(n-1,i+1)])/3.0 for i in range(n)]
    for _ in range(2):                      # and across rows
        for k in range(1, rows-1):
            R[k]=[(R[k-1][i] + R[k][i] + R[k+1][i])/3.0 for i in range(n)]
    def surf(k, off, grooved, side):
        row=[]
        for i,a in enumerate(A):
            f=k/(rows-1)
            y=tops[i] + (bots[i]-tops[i])*f
            ar=math.radians(a)
            o=off*pinch_last if k==rows-1 else off
            bulge=0.0022*math.cos(ar)**2          # thicker at the chin
            ridge=0.0
            if grooved:
                ridge = (0.0026 if i % 2 == 0 else -0.0013) + 0.0010*math.sin(math.radians(a*37.0))
            r=R[k][i]+o+bulge+ridge
            row.append((CX+r*math.sin(ar), y, CZ+r*math.cos(ar)))
        verts.extend(row)
    for k in range(rows): surf(k, out_off, groove, 0)
    for k in range(rows): surf(k, in_off, False, 1)
    def vi(side,i,k): return base + side*n*rows + k*n + i + 1
    for k in range(rows-1):
        for i in range(n-1):
            faces.append((vi(0,i,k),vi(0,i+1,k),vi(0,i+1,k+1)))
            faces.append((vi(0,i,k),vi(0,i+1,k+1),vi(0,i,k+1)))
            faces.append((vi(1,i+1,k),vi(1,i,k),vi(1,i,k+1)))
            faces.append((vi(1,i+1,k),vi(1,i,k+1),vi(1,i+1,k+1)))
    for i in range(n-1):
        faces.append((vi(1,i,0),vi(1,i+1,0),vi(0,i+1,0)))
        faces.append((vi(1,i,0),vi(0,i+1,0),vi(0,i,0)))
        faces.append((vi(0,i,rows-1),vi(0,i+1,rows-1),vi(1,i+1,rows-1)))
        faces.append((vi(0,i,rows-1),vi(1,i+1,rows-1),vi(1,i,rows-1)))
    for c in (0, n-1):
        for k in range(rows-1):
            faces.append((vi(0,c,k),vi(1,c,k),vi(1,c,k+1)))
            faces.append((vi(0,c,k),vi(1,c,k+1),vi(0,c,k+1)))


# --- jaw beard: continuous, top edge high at the cheeks and dipping under the lip
COLS=97
A=[-116.0 + 232.0*i/(COLS-1) for i in range(COLS)]
def top_jaw(a):
    t=min(1.0, max(0.0, (62.0-abs(a))/62.0))
    return 0.784 - 0.098*(t**1.4)
def _hash(a):
    x=math.sin(a*12.9898)*43758.5453
    return x - math.floor(x)
def bot_jaw(a):
    return (0.660 - 0.008*abs(math.sin(math.radians(a*1.7)))
            - 0.004*abs(math.sin(math.radians(a*5.3)))
            - 0.013*_hash(a) - 0.008*abs(math.sin(math.radians(a*9.0))))
band(A, 9, top_jaw, bot_jaw, 0.0052, 0.0008, True)
# --- moustache: two lobes above the lip, dipping at the centre, mouth line clear
for sgn in (-1.0, 1.0):
    MA=[sgn*(7.0 + 33.0*i/23.0) for i in range(24)]
    def top_m(a, s=sgn):
        t=(abs(a)-7.0)/33.0
        return 0.727 - 0.013*(1.0-t) - 0.004*math.sin(math.radians(abs(a)*4.0))
    def bot_m(a, s=sgn):
        return 0.7005 + 0.004*t_ if False else 0.7005 + 0.004*((abs(a)-7.0)/33.0)
    band(MA, 4, top_m, bot_m, 0.0042, 0.0012, True, 0.5)
# --- smooth normals and write
nrm=[[0.0,0.0,0.0] for _ in verts]
def sub(a,b): return (a[0]-b[0],a[1]-b[1],a[2]-b[2])
def cross(u,v): return (u[1]*v[2]-u[2]*v[1], u[2]*v[0]-u[0]*v[2], u[0]*v[1]-u[1]*v[0])
for f in faces:
    a,b,c=verts[f[0]-1],verts[f[1]-1],verts[f[2]-1]
    n=cross(sub(b,a),sub(c,a))
    for idx in f:
        nrm[idx-1][0]+=n[0]; nrm[idx-1][1]+=n[1]; nrm[idx-1][2]+=n[2]
out=[]
for v in verts: out.append('v %.5f %.5f %.5f'%v)
for n_ in nrm:
    l=math.sqrt(sum(c*c for c in n_)) or 1.0
    out.append('vn %.4f %.4f %.4f'%(n_[0]/l,n_[1]/l,n_[2]/l))
for f in faces: out.append('f %d//%d %d//%d %d//%d'%(f[0],f[0],f[1],f[1],f[2],f[2]))
open('assets/father/mh_beard.obj','w').write('g beard\ns 1\n'+'\n'.join(out)+'\n')
print('beard verts',len(verts),'faces',len(faces))
