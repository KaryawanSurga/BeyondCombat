import xml.etree.ElementTree as et
from pathlib import Path
import hashlib,json,struct,base64
import numpy as np
def scripts(doc):
 return {i.find("Properties/string[@name='Name']").text:i.find("Properties/*[@name='Source']").text for i in doc.iter('Item') if i.find("Properties/*[@name='Source']") is not None}
place=Path('../../BeyondCombat.rbxlx')
assert hashlib.sha256(place.read_bytes()).hexdigest()==Path("../raka-build.sha256").read_text().strip().lower()
original=et.parse('../Arsip/Pre-Raka-MMA/Studio.bak')
final=et.parse(place)
before,after=scripts(original),scripts(final)
assert set(before)-set(after)==set()
assert set(n for n in before if before[n]!=after[n])=={'Fighter'}
def normalize(doc):
 for i in doc.iter('Item'):
  if i.get('class')=='StarterPlayerScripts':
   for ch in list(i.findall('Item')):
    name=ch.find("Properties/string[@name='Name']").text
    if name.startswith('Raka'): i.remove(ch)
    if name=='Fighter': ch.find("Properties/*[@name='Source']").text='Fighter'
 for e in doc.iter():
  if e.text and not e.text.strip():e.text=None
  if e.tail and not e.tail.strip():e.tail=None
 return et.tostring(doc.getroot())
assert normalize(original)==normalize(final),'An unrelated XML element changed'
print('Verified Studio XML:',len(before)-1,'old scripts unchanged. Workspace and service settings match. Updated Fighter plus',len(after)-len(before),'new modules.')
for n in set(after)-set(before)|{'Fighter'}:
 assert n.startswith("Raka") or n=="Fighter"
 assert after[n].strip()==Path('../src/'+n+'.luau').read_text(encoding='utf8').strip()
for tag,n,size in [('RakaGeo',2,185074),('RakaTex',10,1064960)]:
 b=base64.b64decode(''.join(after[tag+str(i+1)].strip().split('"')[1] for i in range(n)),validate=True)
 assert len(b)==size
print('Verified embedded rig data and texture')
blob=Path('Raka-MMA.glb').read_bytes()
magic,ver,total,jlen,jtag=struct.unpack_from('<4sIII4s',blob)
assert (magic,ver,total,jtag)==(b'glTF',2,len(blob),b'JSON')
model=json.loads(blob[20:20+jlen]);data=blob[28+jlen:]
assert len(data)==struct.unpack_from('<I',blob,20+jlen)[0]
def read(i):
 a=model['accessors'][i];bv=model['bufferViews'][a['bufferView']]
 off=bv['byteOffset'];n=bv['byteLength']
 assert off%4==0 and off+n<=len(data)
 x=np.frombuffer(data[off:off+n],{5121:'u1',5123:'<u2',5126:'<f4'}[a['componentType']])
 assert np.isfinite(x).all()
 return x.reshape(a['count'],-1)
bones=model['skins'][0]['joints']
parents={c:i for i,n in enumerate(model['nodes']) for c in n.get('children',[])}
world=np.zeros((17,3));ibm=read(model['skins'][0]['inverseBindMatrices']).reshape(17,4,4)
for j in bones:
 world[j]=model['nodes'][j]['translation']
 if j in parents:world[j]+=world[parents[j]]
assert np.allclose(ibm[:,3,:3],-world)
count=0;seen=set()
for prim in model['meshes'][0]['primitives']:
 a={k:read(i) for k,i in prim['attributes'].items()}
 indices=read(prim['indices']).ravel()
 assert indices.max()<len(a['POSITION']) and len(indices)%3==0
 count+=len(indices)//3
 assert np.allclose(a['WEIGHTS_0'].sum(1),1)
 assert np.allclose(np.linalg.norm(a['NORMAL'],axis=1),1)
 seen.update(a['JOINTS_0'][a['WEIGHTS_0']>0].tolist())
assert count==8360 and sorted(seen)==bones
for clip in model['animations']:
 for sampler in clip['samplers']:
  times=read(sampler['input']).ravel();quats=read(sampler['output'])
  assert len(quats)==len(times) and (np.diff(times)>0).all() and np.allclose(np.linalg.norm(quats,axis=1),1)
  assert np.allclose(quats[0],quats[-1])
print('Verified GLB:',len(seen),'weighted bones,',count,'triangles,',len(model['animations']),'clips with normalized rotations')
