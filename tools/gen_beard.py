# Builds the father's beard as one closed shell that follows the head surface.
# Landmarks measured off assets/father/mh_head.obj (see FATHER_PLAN.md):
# crown 0.911, eyes 0.795, nose tip 0.741, mouth 0.705, chin 0.655, widest 0.660-0.670.
import math, random
random.seed(17)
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
COLS=95
A=[-112.0 + 224.0*i/(COLS-1) for i in range(COLS)]
OUT, IN = 0.0075, 0.0006
def profile(a):
    # y for each of the 8 rows at this angle; the mouth line stays clear
    side=abs(a)
    if side < 20.0:
        return [0.690, 0.684, 0.678, 0.672, 0.666, 0.661, 0.656, 0.650 - 0.008*random.random()]
    top = 0.782 - 0.018*math.sin(math.radians(side))
    ys=[top, 0.762, 0.742, 0.722, 0.702, 0.684, 0.670]
    ys.append(0.652 - 0.010*random.random() - 0.006*abs(math.sin(math.radians(a*3.7))))
    return ys
ROWS=8
verts=[]; faces=[]
def add_row(k, off, groove):
    row=[]
    for i,a in enumerate(A):
        ar=math.radians(a); y=profile(a)[k] if False else YS[i][k]
        r=surf_r(a, y) + off*(0.55 if abs(a) > 88.0 else 1.0) + (0.0012*math.sin(13.0*ar) if groove else 0.0)
        row.append((CX+r*math.sin(ar), y, CZ+r*math.cos(ar)))
    verts.extend(row); return len(verts)//COLS - 1
YS=[profile(a) for a in A]
outer=[add_row(k, OUT, True) for k in range(ROWS)]
inner=[add_row(k, IN, False) for k in range(ROWS)]
def vi(r,i): return r*COLS+i+1
for k in range(ROWS-1):
    for i in range(COLS-1):
        faces.append((vi(outer[k],i),vi(outer[k],i+1),vi(outer[k+1],i+1)))
        faces.append((vi(outer[k],i),vi(outer[k+1],i+1),vi(outer[k+1],i)))
        faces.append((vi(inner[k],i+1),vi(inner[k],i),vi(inner[k+1],i)))
        faces.append((vi(inner[k],i+1),vi(inner[k+1],i),vi(inner[k+1],i+1)))
for i in range(COLS-1):
    faces.append((vi(outer[ROWS-1],i),vi(outer[ROWS-1],i+1),vi(inner[ROWS-1],i+1)))
    faces.append((vi(outer[ROWS-1],i),vi(inner[ROWS-1],i+1),vi(inner[ROWS-1],i)))
    faces.append((vi(inner[0],i),vi(inner[0],i+1),vi(outer[0],i+1)))
    faces.append((vi(inner[0],i),vi(outer[0],i+1),vi(outer[0],i)))
for c in (0, COLS-1):
    for k in range(ROWS-1):
        faces.append((vi(outer[k],c),vi(inner[k],c),vi(inner[k+1],c)))
        faces.append((vi(outer[k],c),vi(inner[k+1],c),vi(outer[k+1],c)))
# moustache: two tapered lobes, dip at the centre, mouth line left visible
mcols=[a for a in A if 6.0 <= abs(a) <= 42.0]
base=len(verts); mv=[]
for a in mcols:
    ar=math.radians(a)
    dip=0.010*math.exp(-((abs(a)-6.0)/14.0)**2)
    for y in (0.726-dip, 0.714-dip*0.6, 0.703):
        r=surf_r(a,y)+0.0085
        mv.append((CX+r*math.sin(ar), y, CZ+r*math.cos(ar)))
verts.extend(mv); n=len(mcols)
for i in range(n-1):
    if abs(mcols[i]) < 6.0 or abs(mcols[i+1]) < 6.0: continue
    for k in range(2):
        a0=base+3*i+k; a1=base+3*i+k+1; b0=base+3*(i+1)+k; b1=base+3*(i+1)+k+1
        faces.append((a0,a1,b1)); faces.append((a0,b1,b0))
# smooth normals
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
open('assets/father/mh_beard.obj','w').write('g beard\n'+'\n'.join(out)+'\n')
print('beard verts',len(verts),'faces',len(faces))
