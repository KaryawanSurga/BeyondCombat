local Pose=require("./Pose")
for id=1,4 do
 local function positions(t)
  local out={}
  local _,tip,zone=Pose.sample(id,t,function(color,a,b,r,h)
   assert(r>0 and h>0 and vector.magnitude(b-a)>0)
   table.insert(out,(a+b)*.5)
  end)
  assert(#out==114)
  return out,vector.magnitude(tip-zone)
 end
 local start=Pose.impact[id]
 local a,err=positions(start)
 assert(err<.15)
 local b=positions(start+Pose.hold[id]*.9)
 for i=1,#a do assert(vector.magnitude(a[i]-b[i])<.0001) end
 local previous=positions(0)
 local peak=0
 for k=1,144 do
  local frame=positions(k/60)
  for i,v in ipairs(frame) do peak=math.max(peak,vector.magnitude(previous[i]-v)) end
  previous=frame
 end
 print(id,"contact delta",err,"max step at 60 Hz",peak)
end