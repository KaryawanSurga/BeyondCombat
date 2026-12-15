from rig import *
# Binary glTF. Keep the source's three PBR images embedded with no re-encoding.
data=bytearray();views=[];accessors=[]
def view(raw,target=None):
 data.extend(bytes(-len(data)%4))
 item=dict(buffer=0,byteOffset=len(data),byteLength=len(raw))
 if target: item['target']=target
 views.append(item); data.extend(raw)
 return len(views)-1
def acc(a,typ,dt='<f4',target=None,bounds=False):
 a=np.array(a,dtype=dt)
 info=dict(bufferView=view(a.tobytes(),target),componentType={'<f4':5126,'<u2':5123,'u1':5121}[dt],count=len(a),type=typ)
 if bounds: info.update(min=np.atleast_1d(a.min(0)).tolist(),max=np.atleast_1d(a.max(0)).tolist())
 accessors.append(info)
 return len(accessors)-1
nodes=[]
for i,(name,parent,x) in enumerate(joints):
 node=dict(name=name,translation=(x if parent<0 else x-rest[parent]).tolist())
 children=[k for k,j in enumerate(joints) if j[1]==i]
 if children: node['children']=children
 nodes.append(node)
nodes.append(dict(name="Raka_MMA",mesh=0,skin=0))
prims=[];mats=[dict(g['materials'][0],name='Raka original')]
for m,tr in enumerate(triangles):
 ix,indices=np.unique(np.ravel(tr),return_inverse=True)
 # No nonzero joint reads from zero-weight influences.
 j=np.where(W[ix]>0,J[ix],0)
 attrs=dict(POSITION=acc(V[ix],'VEC3','<f4',34962,True),NORMAL=acc(A[ix,3:6],'VEC3','<f4',34962),
   JOINTS_0=acc(j,'VEC4','u1',34962),WEIGHTS_0=acc(W[ix],'VEC4','<f4',34962))
 if not m: attrs['TEXCOORD_0']=acc(A[ix,6:],'VEC2','<f4',34962)
 else:
  c=(np.array(list(bytes.fromhex(colors[m])))/255.)**2.2
  mats.append(dict(name=['','Skin','Glove','Grip','Tape','Trim'][m],pbrMetallicRoughness=dict(baseColorFactor=c.tolist()+[1],metallicFactor=0,roughnessFactor=.72)))
 prims.append(dict(attributes=attrs,material=m,indices=acc(indices.ravel(),'SCALAR','<u2',34963)))
inverse=np.tile(np.eye(4),(17,1,1))
inverse[:,3,:3]=-rest
skin=dict(name='Raka_17',skeleton=0,joints=list(range(17)),inverseBindMatrices=acc(inverse,'MAT4'))
imgs=[dict(mimeType=im['mimeType'],bufferView=view(chunk(i+4))) for i,im in enumerate(g['images'])]
# Optional portable FK actions. In the place the live motion controller drives the skeleton.
def quat(x=0,y=0,z=0):
 sx,sy,sz=np.sin(np.radians([x,y,z])/2);cx,cy,cz=np.cos(np.radians([x,y,z])/2)
 return [sx*cy*cz-cx*sy*sz,cx*sy*cz+sx*cy*sz,cx*cy*sz-sx*sy*cz,cx*cy*cz+sx*sy*sz]
animations=[]
def clip(name,times,frames):
 inp=acc(times,'SCALAR',bounds=True);s=[];ch=[]
 for bone in sorted(set.union(*[set(f) for f in frames])):
  keys=[quat(*f.get(bone,(0,0,0))) for f in frames]
  for i in range(1,len(keys)):
   if np.dot(keys[i-1],keys[i])<0:keys[i]=(-np.array(keys[i])).tolist()
  ch.append(dict(sampler=len(s),target=dict(node=bone,path='rotation')))
  s.append(dict(input=inp,output=acc(keys,'VEC4')))
 animations.append(dict(name=name,samplers=s,channels=ch))
guard={2:(0,-12,-6),4:(0,12,-3),5:(-3,-14,37),6:(11,3,106),11:(3,12,31),12:(-8,2,110),8:(0,0,19),9:(0,0,-12),14:(0,0,-8),15:(0,0,-11)}
clip('Guard',[0,.65,1.3],[guard,{**guard,2:(0,-11,-4),6:(10,3,112),12:(-8,2,106)},guard])
for name,time,mid in [('Jab',.44,{2:(0,-27,-12),5:(10,29,104),6:(0,0,3)}),('Cross',.54,{2:(0,24,-14),11:(-12,-27,107),12:(0,0,4)}),('Kick',.85,{2:(0,-11,19),14:(0,0,104),15:(0,0,-6),16:(0,0,-42)}),('Recoil',.47,{1:(0,-7,6),2:(0,10,5),4:(0,18,22)})]:
 lift={**guard,14:(0,0,81),15:(0,0,-89)} if name=='Kick' else {**guard,2:(0,-10,-3)}
 clip(name,[0,time*.24,time*.51,time*.62,time],[guard,lift,{**guard,**mid},{**guard,**mid},guard])
walk=lambda k:{2:(0,k*6,-3),5:(0,0,-k*20),6:(0,0,23),11:(0,0,k*20),12:(0,0,23),8:(0,0,7+k*23),9:(0,0,-13),14:(0,0,7-k*23),15:(0,0,-13)}
clip('Entrance',[0,.25,.5,.75,1],[walk(1),{**walk(0),15:(0,0,-31)},walk(-1),{**walk(0),9:(0,0,-31)},walk(1)])
doc=dict(asset={'version':'2.0','generator':'Beyond Combat - Raka'},scene=0,scenes=[dict(nodes=[0,17])],nodes=nodes,meshes=[dict(name='Raka_MMA',primitives=prims)],materials=mats,skins=[skin],animations=animations,images=imgs,textures=g['textures'],bufferViews=views,accessors=accessors,buffers=[dict(byteLength=len(data))])
js=json.dumps(doc,separators=(',',':'),allow_nan=False).encode()
js+=b' '*(-len(js)%4); data.extend(bytes(-len(data)%4))
out=struct.pack('<4sIII4s',b'glTF',2,28+len(js)+len(data),len(js),b'JSON')+js+struct.pack('<I4s',len(data),b'BIN\0')+data
Path('Raka-MMA.glb').write_bytes(out)
print(len(out),'bytes',len(joints),'bones',len(animations),'actions')
