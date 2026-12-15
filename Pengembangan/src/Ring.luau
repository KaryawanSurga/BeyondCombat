-- Geometry and type for the square ring and overhead four-face display.
local cf,rot,v=CFrame.new,CFrame.Angles,Vector3.new
local rgb=Color3.fromHex
local function build(block)
 
 local function part(name,color,x,y,z,w,h,d,angle,neon)
  local p=block(name,v(w,h,d),color)
  p.CFrame=cf(x,y,z)*rot(0,angle or 0,0)
  if neon then p.Material=Enum.Material.Neon end
  return p
 end
 local function front(p,word,color,width,height,top)
  local surface=Instance.new("SurfaceGui",p)
  surface.Face=top and Enum.NormalId.Top or Enum.NormalId.Back
  surface.CanvasSize=Vector2.new(width,height)
  surface.LightInfluence=0
  local l=Instance.new("TextLabel",surface)
  l.Size=UDim2.fromScale(1,1)
  l.BackgroundTransparency=1
  l.TextColor3=rgb(color)
  l.Text=word
  l.TextScaled=true
  l.RichText=true
  l.Font=Enum.Font.GothamBlack
  return l
 end
 local padZ=-6.85
 for _,side in ipairs({-1,1}) do
  local tone=side==1 and "164DB2" or "B50B25"
  local x=side*10.97
  part("Post",tone,x,2.1,padZ+.22,1.23,4.22,.684)
  do
   local pad=part("CornerPad",tone,x,2.1,padZ+.29,1.36,4.25,.77)
   local mesh=Instance.new("SpecialMesh",pad)
   mesh.MeshType=Enum.MeshType.Sphere
   mesh.Scale=v(1.1,1.09,1.1)
   local label=part("Brand",tone,x,pad.Position.Y,padZ+.73,.81,.30,.035)
   label.Transparency=1
   front(label,"<i>BEYOND COMBAT</i>","FFFFFF",420,135)
  end
  for i=1,4 do
   local y=.93+(i-1)*1.026
   local sideRope=part("Side","F4F3FA",x,y,-.30,13.1,.09,.09,math.pi*.5)
   sideRope.Shape=Enum.PartType.Cylinder
   part("Tie",tone,x,y,padZ+1,.116,.118,.72)
  end
 end
 for i=0,3 do
  local y=.93+i*1.026
  local rope=part("Rope","FAF7FF",0,y,padZ,21.94,.1,.1)
  rope.Shape=Enum.PartType.Cylinder
  for _,x in ipairs({-7.4,-3.9,0,3.9,7.4}) do
   local band=part("Band","252430",x,y,padZ,.29,.111,.111)
   band.Shape=Enum.PartType.Cylinder
  end
 end
 for _,x in ipairs({-7.4,7.4}) do
  part("Strap","2D2C38",x,2.47,padZ,.105,3.15,.06)
 end
 local floor=part("CanvasType","F4EFE7",0,.017,-1.32,10.4,.009,2.82)
 floor.Transparency=1
 front(floor,"<i>BEYOND COMBAT</i>","28252D",1280,395,true)
 -- Recessed display, ribbon boards and lighting grids can switch off outdoors.
 local indoor=Instance.new("Folder",workspace)
 indoor.Name="ShowLights"
 local function stage(...)
  local p=part(...)
  p.Parent=indoor
  return p
 end
 local screen=stage("Cube","14121F",0,8.27,-9.5,6.6,3.68,4)
 for i=0,3 do
  local yaw=i*math.pi/2
  local w=i%2==0 and 6.38 or 3.92
  local d=i%2==0 and 2.025 or 3.325
  local face=stage("Screen","251221",math.sin(yaw)*d,8.25,-9.5+math.cos(yaw)*d,w,3.27,.041,yaw)
  local name=front(face,"<i>BEYOND COMBAT</i>","F5F2F0",860,355)
  name.Size=UDim2.fromScale(.8,.18)
  name.Position=UDim2.fromScale(.10,.18)
  for j=-1,1,2 do
   for n=1,3 do
    local dx=j*(w*.34+n*.16)
    local q=stage("Slash","D20F30",0,0,0,.175,1.75,.04,0,true)
    q.CFrame=cf(0,8.25,-9.5)*rot(0,yaw,0)*cf(dx,-.37,d+.055)*rot(0,0,math.rad(-42*j))
   end
  end
  for _,dy in ipairs({-1.44,1.44}) do
   stage("Edge","FC163A",math.sin(yaw)*(d+.05),8.25+dy,-9.5+math.cos(yaw)*(d+.05),w,.055,.052,yaw,true)
  end
 end
 for _,side in ipairs({-1,1}) do
  local x=side*7.55
  for row=0,1 do
   local y=7.63+row*.63
   stage("Truss","252335",x,y,-10,7.55,.14,.36)
   for i=-3,3 do
    local dx=x+i*.97
    stage("Fixture","201E2C",dx,y,-9.71,.74,.54,.57)
    local light=stage("Spot","FFF6F0",dx,y,-9.36,.40,.4,.28,nil,true)
    light.Shape=Enum.PartType.Ball
   end
  end
  for _,dx in ipairs({-.26,.26}) do
   stage("Upright","611322",side*12+dx,6.2,-12,.13,9,.2)
  end
  for n=0,13 do
   stage("Brace","8C1025",side*12,2+n*.62,-12,.084,.84,.11).CFrame=cf(side*12,2+n*.62,-12)*rot(0,0,(-1)^n*.7)
  end
  local led=stage("Ribbon","98102B",side*12.52,6.79,-18,10.72,.90,.18)
  front(led,"INDONESIA ARENA   |   JAKARTA","F5E5EA",1270,102)
  for _,dy in ipairs({-.54,.54}) do stage("Strip","F50B35",side*12.52,6.79+dy,-17.88,10.72,.06,.07,nil,true) end
 end
 for i=-3,3 do stage("Downlight","F4F5FF",i*.79,6.36,-7.88,.29,.11,.24,nil,true) end
 return function(outside)
  if outside then indoor.Parent=nil else indoor.Parent=workspace end
 end
end
return build