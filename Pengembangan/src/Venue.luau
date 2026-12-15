-- The cage, spectators and all fight coordinates are shared between venues.
local cf,rot,v=CFrame.new,CFrame.Angles,Vector3.new
local rgb=Color3.fromHex
local function build()
 local yard=Instance.new("Folder")
 yard.Name="Lapangan Sore"
 local function part(name,color,x,y,z,w,h,d,angle,ball)
  local p=Instance.new("Part")
  p.Name=name
  p.Size=v(w,h,d)
  p.CFrame=cf(x,y,z)*rot(0,0,angle or 0)
  p.Anchored=true
  p.CanCollide=false
  p.CanTouch=false
  p.CanQuery=false
  p.Color=rgb(color)
  p.Material=Enum.Material.SmoothPlastic
  if ball then
   local mesh=Instance.new("SpecialMesh",p)
   mesh.MeshType=Enum.MeshType.Sphere
  end
  p.Parent=yard
  return p
 end
 local walls={"EBC785","84A5A8","F4D8BD","B7CA9D","DD9674"}
 local roofs={"994B3C","AE573C","733F3B"}
 -- Distant blocks beyond the rooftops
 for i=-7,7 do
  local x=i*10
  local h=15+(i*19)%15
  part("Tower","90ABB6",x,h/2-1,-57,8,h,8)
  part("Crown","738C9C",x,h-1,-57,8.3,.45,8.3)
  for n=1,4 do part("Glazing","607D91",x,h-1.9*n,-52.94,6.2,.84,.12) end
 end
 for i=-3,3 do
  local x,z=i*11,-32-(i%3)*1.3
  local y=8.9+((i+2)%3)*1.33
  local roof=roofs[(i%3)+1]
  part("Rumah",walls[(i%5)+1],x,(y-1)/2,z,10.56,y+1,8)
  part("Lis","FBE5B4",x,y-.1,z+4.1,10.8,.29,.32)
  for _,side in ipairs({-1,1}) do
   part("Genteng",roof,x+side*2.85,y+1.15,z,6.32,.43,9.5,-side*.41)
   local dx=x+side*2.33
   part("Kusen","FFF2D1",dx,y-2.2,z+4.07,2.56,2.52,.18)
   part("Kaca","365B68",dx,y-2.2,z+4.18,2.18,2.18,.1)
   part("Palang","EAD9BC",dx,y-2.2,z+4.26,.14,2.22,.06)
   part("Pot","A05139",dx,y-3.65,z+4.27,2.75,.43,.61)
   part("Daun","528654",dx,y-3.29,z+4.32,2.5,.56,.61,0,true)
  end
  part("Bubungan","803E30",x,y+2.43,z,.54,.48,9.62)
 end
 for i,x in ipairs({-32,-25,-16,-7,9,18,26,34}) do
  local z=-26.5+(i%2)*.94
  local y=9+(i*7)%5
  part("Batang","755244",x,(y-1)/2,z,.89,y+1,.9)
  for n=-1,1 do
   part("Tajuk",({"2F7055","679A52","458657"})[n+2],x+n*2.03,y-math.abs(n)*1.35,z+.7*n,5.3,6.4,5.6,0,true)
  end
 end
 -- Small flags hang along a shallow arc between bamboo poles.
 for _,x in ipairs({-24,-8,8,24}) do
  part("Bambu","94673E",x,6,-19.6,.17,13,.17)
  part("Merah","CC2639",x+.97,12.1,-19.6,1.92,.56,.07)
  part("Putih","FFF6DE",x+.97,11.54,-19.6,1.92,.56,.07)
 end
 for span=-1,1 do
  for j=1,16 do
   local u=j-8.5
   local y=9.1+.028*u*u
   local x=span*16+u
   local tilt=math.atan(.056*u)
   part("Tali","4C4B40",x,y,-19.56,1.14,.05,.05,tilt)
   part("Panji",j%2==0 and "CD2639" or "FFF9E8",x,y-.39,-19.57,.61,.78,.064,tilt*.6)
  end
 end
 return yard
end
local colors={Floor="699358",Canvas="EACB94",Tier="776A59",Apron="774430",Line="874630",Trim="F5EFE4",Rim="EDAA58",Tick="874630",Post="185054",Rail="1D5757",Padding="194C51"}
local indoorOnly={Gantry=true,Light=true,Ribbon=true}
return function(lighting,board,lights)
 local arena=workspace:WaitForChild("Arena")
 local yard
 local hidden,swatches={},{}
 for _,p in ipairs(arena:GetChildren()) do
  if indoorOnly[p.Name] then table.insert(hidden,p) end
  if colors[p.Name] then table.insert(swatches,{part=p,original=p.Color}) end
 end
 local nightLogo=board.Text
 local defaults={ClockTime=lighting.ClockTime,Ambient=lighting.Ambient,OutdoorAmbient=lighting.OutdoorAmbient,Brightness=lighting.Brightness}
 local afternoon={ClockTime=15.65,Ambient=rgb("938E86"),OutdoorAmbient=rgb("C9C5B3"),Brightness=2}
 return function(outside)
  if outside and not yard then yard=build() end
  if yard then yard.Parent=outside and workspace or nil end
  for _,p in ipairs(hidden) do p.LocalTransparencyModifier=outside and 1 or 0 end
  for _,swatch in ipairs(swatches) do
   local p=swatch.part
   p.Color=outside and rgb(colors[p.Name]) or swatch.original
  end
  for _,light in ipairs(lights) do light.Enabled=not outside end
  for key,value in pairs(outside and afternoon or defaults) do lighting[key]=value end
  board.Text=outside and '<font color="#FF665A">///</font>   LAPANGAN SORE   <font color="#F8C25A">///</font>' or nightLogo
 end
end