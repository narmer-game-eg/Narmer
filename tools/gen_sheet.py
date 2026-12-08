# Linen sheet draped over the father's body where it lies on the bed.
# The height comes from the body mesh itself, offset outward, so the sheet follows
# the shoulders, the chest and the legs instead of sitting on the bed as a slab.
import math
Y0, Z0 = 0.635, -0.10
MT = 0.50
V=[]
for ln in open('assets/father/mh_torso.obj'):
    p=ln.split()
    if p and p[0]=='v': V.append((float(p[1]),float(p[2]),float(p[3])))
LY=[(v[0], v[2]+Y0, -v[1]+Z0) for v in V]
NX, NZ = 72, 92
X0,X1 = -0.44, 0.44
ZA,ZB = -0.80, 0.45
grid=[[MT+0.015]*NX for _ in range(NZ)]
for (x,y,z) in LY:
    i=int((x-X0)/(X1-X0)*(NX-1)); k=int((z-ZA)/(ZB-ZA)*(NZ-1))
    if 0<=i<NX and 0<=k<NZ:
        if y+0.012 > grid[k][i]: grid[k][i]=y+0.012
for _ in range(3):
    for k in range(1,NZ-1):
        for i in range(1,NX-1):
            n=(grid[k][i-1]+grid[k][i+1]+grid[k-1][i]+grid[k+1][i])/4.0
            if grid[k][i] < n-0.02: grid[k][i]=(grid[k][i]+n)/2.0
for _ in range(4):
    g2=[row[:] for row in grid]
    for k in range(1,NZ-1):
        for i in range(1,NX-1):
            grid[k][i]=(g2[k][i]*2 + g2[k][i-1]+g2[k][i+1]+g2[k-1][i]+g2[k+1][i])/6.0
# kill single-vertex spikes: no cell may stand more than one step above a neighbour
DX = (X1-X0)/(NX-1); DZ = (ZB-ZA)/(NZ-1)
STEP = 0.012
for _ in range(40):
    ch = False
    for k in range(1,NZ-1):
        for i in range(1,NX-1):
            lim = min(grid[k][i-1]+STEP*(DX/DZ), grid[k][i+1]+STEP*(DX/DZ), grid[k-1][i]+STEP, grid[k+1][i]+STEP)
            if grid[k][i] > lim:
                grid[k][i] = lim; ch = True
    if not ch: break
verts=[]; faces=[]
for k in range(NZ):
    z=ZA+(ZB-ZA)*k/(NZ-1)
    for i in range(NX):
        x=X0+(X1-X0)*i/(NX-1)
        edge=min(1.0, (1.0-abs(x)/0.42)*2.2)
        y=MT+0.015+(grid[k][i]-MT-0.015)*min(1.0, edge)
        verts.append((x, y, z))
def vi(k,i): return k*NX+i+1
for k in range(NZ-1):
    for i in range(NX-1):
        faces.append((vi(k,i),vi(k,i+1),vi(k+1,i+1)))
        faces.append((vi(k,i),vi(k+1,i+1),vi(k+1,i)))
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
open('assets/father/bed_sheet.obj','w').write('g sheet\ns 1\n'+'\n'.join(out)+'\n')
print('sheet verts',len(verts),'faces',len(faces),'max height %.3f'%max(max(r) for r in grid))
