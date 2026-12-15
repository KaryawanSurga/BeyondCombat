from rig import *
for path in Path('.').glob("*.xyz"):
 x=np.fromstring(path.read_text(),sep=" ").reshape(-1,3)
 if len(x)!=len(A):
  unique={}
  lookup=[unique.setdefault(tuple(vec),len(unique)) for vec in np.rint(V*30000)]
  x=x[lookup]
 print(path.stem, np.round(x.min(0),2),np.round(x.max(0),2))
 low=x.min(0);high=x.max(0)
 x-=(low+high)*.5
 preview(x/max(5.32,(high[0]-low[0])*1.21))
 Path('geom.dat').replace(path.with_suffix('.dat'))
preview(V)
