from rig import *
unique={}
lookup=[unique.setdefault(tuple(vec),len(unique)) for vec in np.rint(V*30000)]
with open('motion/sequence.bin','wb') as out:
 for i in range(192):
  x=np.fromstring(Path(f'motion/frame{i}.xyz').read_text(),sep=' ').reshape(-1,3)[lookup]
  assert np.isfinite(x).all()
  if i in [0,51,84,97,117,150,174]:
   print(i,x.min(0),x.max(0))
  a,b,c=x[T].transpose(1,0,2);nf=np.cross(b-a,c-a)
  n=np.zeros_like(x)
  for ix in T.T:np.add.at(n,ix,nf)
  n/=np.maximum(np.linalg.norm(n,axis=1,keepdims=True),1e-6)
  out.write(np.column_stack((x,n,A[:,6:])).astype('<f4').tobytes())
preview(V)
