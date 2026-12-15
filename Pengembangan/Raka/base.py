import numpy as np, struct, json, math, pathlib, base64, subprocess, os
from pathlib import Path
src=Path.home()/'Downloads'/'Community 3D Game Asset.glb'
blob=src.read_bytes()
n=struct.unpack_from('<I',blob,12)[0]
g=json.loads(blob[20:20+n]);binary=blob[28+n:]
def chunk(i):
 v=g['bufferViews'][i]; a=v.get('byteOffset',0)
 return binary[a:a+v['byteLength']]
P=np.frombuffer(chunk(1),'<f4').reshape(-1,3).astype(float)
UV=np.frombuffer(chunk(2),'<f4').reshape(-1,2).astype(float)
F=np.frombuffer(chunk(0),'<u4').reshape(-1,3)
N=np.frombuffer(chunk(3),'<f4').reshape(-1,3)
def texels(r):
 return np.frombuffer(subprocess.run(['ffmpeg','-loglevel','error','-i','pipe:0','-vf','scale=%d:%d:flags=lanczos'%(r,r),'-pix_fmt','rgb24','-f','rawvideo','pipe:1'],input=chunk(4),capture_output=True,check=True).stdout,'u1').reshape(r,r,3)
