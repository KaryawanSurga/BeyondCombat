-- Local stage dressing. Only the selected set is in Workspace.
local cf,ang,v=CFrame.new,CFrame.Angles,Vector3.new
return function(block,lighting,switch)
 local function group(name)
  local f=Instance.new("Folder")
  f.Name=name
  return f
 end
 local function box(parent,color,x,y,z,w,h,d,neon)
  local p=block("StageDetail",v(w,h,d),color)
  p.CFrame=cf(x,y,z)
  p.Parent=parent
  if neon then p.Material=Enum.Material.Neon end
  return p
 end
 local tunnel=group("Walkout")
 local rails={}
 box(tunnel,"13121D",0,3.5,-4.74,14,8,.28)
 box(tunnel,"11121B",0,.018,-.12,7,.065,9.8)
 for j=0,3 do
  local z=-4.48+j*1.78
  box(tunnel,"21222E",0,6.65,z,7,.52,.52)
  for _,side in ipairs({-1,1}) do
   box(tunnel,"1A1A27",side*3.25,3.1,z,.52,6.7,.52)
   table.insert(rails,box(tunnel,"FF142A",side*3,3.18,z+.295,.121,6.32,.08,true))
   table.insert(rails,box(tunnel,"FF142A",side*2.48,.061,z+.73,.091,.02,1.34,true))
   box(tunnel,"FFF2D9",side*2.35,5.9,z,.23,.35,.36,true)
  end
  table.insert(rails,box(tunnel,"FF142A",0,6.32,z+.295,6.11,.13,.083,true))
 end
 local seat=group("Corner")
 box(seat,"A50E28",0,.964,0,1.6,.205,1.38)
 for i=-1,1,2 do for j=-1,1,2 do box(seat,"31333D",.59*i,.48,.54*j,.103,.95,.103) end end
 local bag=group("Training")
 local sack=box(bag,"20212A",0,2.51,0,4.46,1.28,1.28)
 sack.Shape=Enum.PartType.Cylinder
 local bands={}
 for j=1,3 do
  local a=box(bag,j==2 and "E21734" or "EEE4CF",0,0,0,.16,1.31,1.31)
  a.Shape=Enum.PartType.Cylinder
  bands[j]=a
 end
 local tether=box(bag,"52515A",0,0,0,.08,4,.08)
 local gym=group("BeyondGym")
 box(gym,"181C25",0,3.15,-6.4,15,6.3,.48)
 box(gym,"252C39",0,.085,.2,12,.16,7.4)
 box(gym,"303D4F",0,.177,.2,11.2,.028,6.68)
 for i=-1,1 do
  box(gym,"3C8792",i*3.6,.199,.2,.08,.013,5.4,true)
  box(gym,"2D3848",i*4.2,3.3,-6.08,.16,6,.13)
 end
 box(gym,"5CAEB9",0,4.87,-6.094,10,.075,.14,true)
 local sets={}
 local function build(n)
  local set=group("Venue"..n)
  if n==3 then
   for i=-13,13 do
    local h=7+(i*47)%11
    local z=-25-math.abs(i%3)*2
    box(set,"111932",i*3.1,h*.5,z,3,h,3)
    box(set,"1B7AC6",i*3.1,h,z,3.04,.08,3.07,true)
    for j=1,8 do
     box(set,j%3==0 and "FBC97E" or "569ED4",i*3.1,h-j*.81,z+1.529,2.4,.158,.07,true)
    end
   end
  else
   local gold=n==5
   local tone=gold and "FFBA37" or "FF521B"
   box(set,gold and "14101D" or "241F23",0,6,-19.2,52,20,.4)
   for i=-9,9 do
    local x=i*2.4
    local y=gold and 9+2*math.cos(i*.7) or 11.4
    box(set,"35323B",x,y*.5,-17,.38,y,.42)
    box(set,tone,x,y*.5,-16.76,.12,y,.097,true)
    if not gold then
     local q=box(set,"855C47",x,8,-16.6,.13,5.3,.2)
     q.CFrame=q.CFrame*ang(0,0,(-1)^i*.456)
    end
   end
   for i=1,6 do box(set,tone,0,5+i*.69,-18.7,44,.053,.19,true) end
   for _,i in ipairs({-1,1}) do
    local q=box(set,tone,i*8,1,-7.5,.68,1.87,.68,true)
    local light=Instance.new("PointLight",q)
    light.Range=13 light.Brightness=2.2 light.Color=q.Color
   end
  end
  return set
 end
 local last=0
 local function venue(n)
  if last==n then return end
  if sets[last] then sets[last].Parent=nil end
  switch(n==2,n)
  if n>=3 then
   sets[n]=sets[n] or build(n)
   sets[n].Parent=workspace
   lighting.ClockTime=n==3 and 19.13 or 0
   lighting.Ambient=Color3.fromHex(({"","","576299","A16651","A49573"})[n])
  end
  last=n
 end
 local function scene(phase)
  tunnel.Parent=(phase=="red" or phase=="blue") and workspace or nil
  if tunnel.Parent then
   for _,p in ipairs(rails) do p.Color=Color3.fromHex(phase=="red" and "FF1431" or "3289FF") end
  end
  seat.Parent=phase=="rest" and workspace or nil
  gym.Parent=phase=="gym" and workspace or nil
  bag.Parent=(phase=="guide" or phase=="gym") and workspace or nil
 end
 local function train(x,a)
  local frame=cf(x,4.86,0)*ang(0,0,a)*cf(0,-2.32,0)
  sack.CFrame=frame*ang(0,0,math.pi*.5)
  for i,b in ipairs(bands) do b.CFrame=frame*cf(0,(i-2)*1.71,0)*ang(0,0,math.pi*.5) end
  tether.CFrame=cf(x,6.7,0)
 end
 return {venue=venue,scene=scene,train=train}
end
