from base import *
# +X forward, Y up, +Z right. The original model has no armature.
joints=[]
def joint(name,parent,*p):
 joints.append((name,parent,np.array(p)))
joint('Hips',-1,0,-.048,0)
joint('Spine',0,0,.076,0)
joint('Chest',1,0,.179,0)
joint('Neck',2,-.009,.312,0)
joint('Head',3,.009,.367,0)
for side,k in [('Left',-1),('Right',1)]:
 a=len(joints)
 joint(side+'UpperArm',2,-.021,.257,k*.122)
 joint(side+'LowerArm',a,-.046,.142,k*.172)
 joint(side+'Hand',a+1,-.004,.033,k*.206)
 joint(side+'UpperLeg',0,.003,-.058,k*.063)
 joint(side+'LowerLeg',a+3,-.008,-.21,k*.095)
 joint(side+'Foot',a+4,-.039,-.449,k*.128)
rest=np.array([p for _,_,p in joints])
def ramp(d,l,h):
 t=max(0,min(1,(d-l)/(h-l)))
 return t*t*(3-2*t)
def weights(p):
 x,y,z=p; a=5 if z<0 else 11
 z=abs(z)
 # Lateral boundaries follow armpits and leg seams, symmetrical on both sides.
 arm=ramp(z,.082+.28*max(0,.24-y),.132+.25*max(0,.24-y))*ramp(y,.034,.09)*(1-ramp(y,.296,.33))
 if .041<y<.194: arm=1 if z>.110 else 0
 elif .194<=y<.216: arm=max(arm,ramp(z,.101,.121)*(1-ramp(y,.197,.216)))
 if y<.035: arm=0
 w=np.zeros(len(joints))
 if y>.27:
  neck=ramp(y,.283,.342)*(1-ramp(z,.039,.098))
  head=ramp(y,.326,.378)
  w[4]=head
  w[3]=(1-head)*neck
  w[2]=(1-head)*(1-neck)
 elif y>.03:
  w[2]=ramp(y,.082,.21);w[1]=(1-w[2])*ramp(y,.02,.09)
  w[0]=1-w.sum()
 else:
  w[1]=ramp(y,.02,.09)
  thigh=ramp(-y,.018,.097)*ramp(z,.002,.046)
  knee=ramp(-y,.174,.247)
  w[a+4]=knee
  w[a+3]=thigh*(1-knee)
  w[0]=max(0,1-w.sum())
 if arm:
  w*=1-arm
  fore=ramp(.142-y+.16*(z-.172),-.035,.039)
  w[a]=arm*(1-fore);w[a+1]=arm*fore
 return w
verts=[]; triangles=[[] for i in range(7)]
def vert(p,n,u,w,mat):
 if isinstance(w,int): w=np.eye(len(joints))[w]
 ix=np.argsort(-w)[:4]; tw=w[ix];tw=tw/tw.sum()
 verts.append((np.array(p),np.array(n)/max(np.linalg.norm(n),1e-9),np.array(u),ix,tw,mat))
 return len(verts)-1
cache={}
def orig(q):
 p,n,u=q; k=tuple(np.round(np.r_[p,u,n],7))
 if k not in cache: cache[k]=vert(p,n,u,weights(p),0)
 return cache[k]
def clip(poly,ycut):
 out=[]
 for i,q in enumerate(poly):
  prev=poly[i-1]
  if (q[0][1]>=ycut)!=(prev[0][1]>=ycut):
   f=(ycut-prev[0][1])/(q[0][1]-prev[0][1])
   out.append(tuple(a+(b-a)*f for a,b in zip(prev,q)))
  if q[0][1]>=ycut: out.append(q)
 return out
for face in F:
 poly=[(P[i],N[i],UV[i]) for i in face]
 x,y,z=P[face].mean(0)
 wrist=abs(z)>.138 and y>-.14
 poly=clip(poly,.082 if wrist else -.313)
 for k in range(2,len(poly)):
  tri=[orig(poly[q]) for q in (0,k-1,k)]
  if len(set(tri))==3: triangles[0].append(tri)
# Reusable shaped sections. Orient each triangle by its outward normal.
def loft(rings,w,mat,count=12,axis=1):
 ids=[]; points=[]; centers=[]
 for y,x,z,rx,rz in rings:
  c=np.array([x,y,z]) if axis==1 else np.array([y,x,z])
  centers.append(c)
  row=[]
  for i in range(count):
   a=i*math.tau/count
   r=[rx*math.cos(a),0,rz*math.sin(a)] if axis==1 else [0,rx*math.cos(a),rz*math.sin(a)]
   row.append(c+r)
  points.append(row)
 for j,row in enumerate(points):
  ix=[]
  for i,p in enumerate(row):
   tangent=row[(i+1)%count]-row[i-1]
   across=points[min(j+1,len(points)-1)][i]-points[max(0,j-1)][i]
   n=np.cross(across,tangent)
   if np.dot(n,p-centers[j])<0:n=-n
   ix.append(vert(p,n,[0.,0.],w(p) if callable(w) else w,mat))
  ids.append(ix)
 def tri(a,b,c):
  x,y,z=[verts[i][0] for i in [a,b,c]]
  if np.dot(np.cross(y-x,z-x),verts[a][1]+verts[b][1]+verts[c][1])<0:b,c=c,b
  triangles[mat].append([a,b,c])
 for j in range(1,len(ids)):
  for i in range(count):
   a,b=ids[j-1][i-1],ids[j-1][i]; c,d=ids[j][i-1],ids[j][i]
   tri(a,b,c);tri(b,d,c)
 for j,sign in [(0,-1),(-1,1)]:
  c=centers[j]; cap=[]
  for p in [c]+points[j]:
   cap.append(vert(p,np.eye(3)[axis]*sign,[0.,0.],w(p) if callable(w) else w,mat))
  for i in range(count):tri(cap[0],cap[i+1],cap[(i+1)%count+1])
def oval(x,y,z,rx,ry,rz,b,m,n=8):
 loft([(x+f*rx,y,z,r*ry,r*rz) for f,r in [(-.992,.14),(-.56,.84),(.12,1),(.71,.704),(.992,.14)]],b,m,n,0)
for k,a in [(-1,5),(1,11)]:
 shin=a+4;foot=a+5;hand=a+2
 def ankle(p):
  w=np.zeros(17);w[foot]=ramp(-p[1],.405,.467);w[shin]=1-w[foot];return w
 # Skin follows the calf taper behind the removed boxing boot.
 loft([(y,x,z*k,rx,rz) for y,x,z,rx,rz in [
 (-.471,-.041,.13,.029,.026),(-.453,-.038,.129,.034,.027),(-.438,-.038,.126,.029,.026),
 (-.402,-.043,.121,.026,.023),(-.378,-.044,.118,.028,.024),(-.342,-.044,.115,.035,.033),
 (-.318,-.044,.114,.038,.037),(-.31,-.044,.114,.039,.0375),(-.304,-.044,.114,.036,.034)]],ankle,1,14)
 loft([(x,y,z*k,h,w) for x,y,z,h,w in [
 (-.081,-.473,.127,.006,.008),(-.071,-.473,.127,.022,.024),(-.05,-.469,.126,.03,.03),
 (-.025,-.464,.127,.035,.031),(.001,-.47,.128,.027,.03),(.032,-.477,.13,.022,.037),
 (.054,-.48,.132,.019,.04),(.071,-.484,.132,.014,.035),(.079,-.486,.13,.009,.028)]],foot,1,14,0)
 for i in range(5):
  oval(.078-.0035*i,-.488,.001*k*(104+14.7*i),.022-.0016*i,.011-.0008*i,.0095-i*.0007,foot,1,7)
 # MMA cuff, knuckle shell, open palm, articulated-looking exposed fingertips.
 def wrist(p):
  w=np.zeros(17);w[hand]=ramp(-p[1],-.062,-.008);w[a+1]=1-w[hand];return w
 def cuff(y1,y2,rx,rz,m):
  loft([(y,.009-.415*y,k*(.216-.32*y),s*rx,s*rz) for y,s in [(y1,.94),(y1+.002,1),(y2-.002,1),(y2,.95)]],wrist,m,14)
 cuff(.052,.091,.044,.041,4)
 cuff(.022,.065,.047,.043,2)
 cuff(.025,.031,.047,.041,3)
 cuff(.057,.062,.047,.041,5)
 oval(.021,.001,k*.212,.046,.038,.032,hand,1,10)
 oval(.023,-.003,k*.225,.051,.043,.031,hand,2,12)
 for i in range(4):
  x=.054-i*.0205
  y=-.024+abs(i-1.3)*.003
  oval(x,y,k*.221,.013,.022,.018,hand,3)
  oval(x,y-.014,k*.203,.011,.016,.014,hand,1)
 oval(.055,-.001,k*.196,.016,.025,.017,hand,2)
 oval(.06,-.017,k*.19,.013,.016,.013,hand,1)
 # contrast patch over wrist
 oval(-.009,.043,k*.242,.023,.01,.006,hand,5,8)
colors=[None,'AA5D2D','BA1027','1C1921','F0DFC8','F7E3A4']
triangles=triangles[:len(colors)]
V=np.array([v[0] for v in verts])
J=np.array([v[3] for v in verts])
W=np.array([v[4] for v in verts])
print('mesh',len(V),'vertices',sum(map(len,triangles)),'triangles',len(triangles[0]),'original faces',V.min(0),V.max(0))
assert np.allclose(W.sum(1),1) and len(np.unique(J[W>0]))==17

T=np.array(sum(triangles,[]),dtype=np.int32)
A=np.column_stack((V,[v[1] for v in verts],[v[2] for v in verts]))
materials=np.array([v[-1] for v in verts],dtype=np.uint8)
def preview(X):
 data=A.copy();data[:,:3]=X
 if X is not V:
  a,b,c=X[T].transpose(1,0,2);nf=np.cross(b-a,c-a)
  normal=np.zeros_like(X)
  for i in T.T:np.add.at(normal,i,nf)
  data[:,3:6]=normal/np.maximum(np.linalg.norm(normal,axis=1,keepdims=True),.000001)
 Path("geom.dat").write_bytes(struct.pack("<II",len(X),len(T))+data.astype('<f4').tobytes()+T.tobytes()+materials.tobytes())
if __name__=='__main__': preview(V)
