from rig import *
root=Path('../src')
manifest=root/'default.project.json'
project=json.loads(manifest.read_text(encoding='utf-8-sig'))
tree=project['tree']['StarterPlayer']['StarterPlayerScripts']
def register(name):
 tree[name]={'$path':name+'.luau'}
def save(tag,raw):
 b64=base64.b64encode(raw).decode()
 n=156000
 names=[]
 for i in range(0,len(b64),n):
  name=tag+str(1+i//n)
  register(name)
  (root/(name+'.luau')).write_text('return "'+b64[i:i+n]+'"\n',encoding='ascii')
  names.append(name)
 print(tag,len(raw),'bytes',len(names),'modules')
 return len(names)
register('RakaSkin')
tex=texels(512)
pixels=np.full((520,512,4),255,dtype='u1')
pixels[:512,:,:3]=tex
pixels[512:514,:,:3]=tex[-1]
raw=bytearray(struct.pack('<HH',len(V),len(T))+rest.astype('<f4').tobytes())
for i,(pos,n,uv,j,w,m) in enumerate(verts):
 x,y,z=pos
 u,v=np.clip(uv,0,1)
 color=bytes(tex[round(v*511),round(u*511)]) if m==0 else bytes.fromhex(colors[m])
 # Body/shorts/hair zones preserve the texture's painted highlights.
 r,gg,b=color
 if m==0:
  if -.16<y<.102 and r>gg*1.7 and gg<80 and r>b*1.45: m=6
  elif y>.35 and max(color)<78: m=7
  elif r>b*1.25 and gg>42 and r>gg*1.1: m=8
 q=np.rint(w*255).astype(int);q[0]+=255-q.sum()
 assert min(q)>=0 and max(q)<=255
 raw.extend(struct.pack('<hhhHHB3s8B',*np.rint(pos*30000).astype(int),round(u*65535),round(v*65535),m,color,*sum(([int(a),int(b)] for a,b in zip(j,q)),[])))
raw.extend(T.astype('<u2').tobytes())
a=save('RakaGeo',raw)
b=save('RakaTex',pixels.tobytes())
manifest.write_text(json.dumps(project,indent=2)+'\n',encoding='utf-8')
print('chunks',a,b)
