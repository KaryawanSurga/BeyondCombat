local cf,rot,v=CFrame.new,CFrame.Angles,Vector3.new
local rgb=Color3.fromHex
local function audience()
 local fans,parts,frames={},{},{}
 local tribune=workspace:WaitForChild("Arena"):WaitForChild("Tribune")
 for index,model in ipairs(tribune:GetChildren()) do
  local fan={phase=index*2.41,items={}}
  for _,a in ipairs(model:GetChildren()) do
   local name=a.Name
   if name=="Head" or name=="Hair" or name=="Body" then
    local mesh=Instance.new("SpecialMesh",a)
    mesh.MeshType=Enum.MeshType.Sphere
   end
   if name=="Sign" then
    local panel=Instance.new("SurfaceGui",a)
    panel.CanvasSize=Vector2.new(220,92)
    local text=Instance.new("TextLabel",panel)
    text.Size=UDim2.fromScale(1,1)
    text.BackgroundTransparency=1
    text.Font=Enum.Font.GothamBlack
    text.TextScaled=true
    text.TextColor3=rgb("FFFFFF")
    text.Text=index%2==0 and "AYO!" or "JUARA"
   end
   if name~="RFoot" and name~="LFoot" then
    local dir=name=="Left" and -1 or name=="Right" and 1 or 0
    table.insert(parts,a)
    table.insert(fan.items,{id=#parts,dir=dir,home=a.CFrame})
   end
  end
  fan.sign=model:FindFirstChild("Sign")~=nil
  table.insert(fans,fan)
 end
 local nextTick=0
 return function(t,cheering)
  if t<nextTick then return end
  nextTick=t+(cheering and .05 or .125)
  for _,fan in ipairs(fans) do
   local wave=math.sin(t*(cheering and 11 or 3)+fan.phase)
   local lift=cheering and .16*(1+wave) or .025*wave
   local arm=fan.sign and 2.78 or cheering and 2.36+.45*wave or .24+.15*wave
   for _,item in ipairs(fan.items) do
    local frame=item.home*cf(0,lift,0)
    if item.dir~=0 then
     frame=frame*cf(0,.36,0)*rot(0,0,item.dir*arm)*cf(0,-.36,0)
    end
    frames[item.id]=frame
   end
  end
  if #parts>0 then workspace:BulkMoveTo(parts,frames,Enum.BulkMoveMode.FireCFrameChanged) end
 end
end
local function setup(block)
 local audienceStep=audience()
 local flash=block("Impact",v(.36,.36,.36),"FFFFFF")
 flash.Shape=Enum.PartType.Ball
 flash.Material=Enum.Material.Neon
 flash.Transparency=1
 local glow=Instance.new("PointLight",flash)
 glow.Range=4
 glow.Brightness=0
 local rays={}
 for i=1,9 do
  local a=block("Spark",v(.05,.05,.05),"FFFFFF")
  a.Material=Enum.Material.Neon
  a.Transparency=1
  rays[i]=a
 end
 local gui=Instance.new("BillboardGui",flash)
 gui.Size=UDim2.fromOffset(88,42)
 gui.AlwaysOnTop=true
 gui.Enabled=false
 local tag=Instance.new("TextLabel",gui)
 tag.Size=UDim2.fromScale(1,1)
 tag.Font=Enum.Font.LuckiestGuy
 tag.TextScaled=true
 tag.TextStrokeTransparency=.2
 tag.BackgroundTransparency=1
 local rings={}
 for i=1,26 do
  local arc=block("ImpactArc",v(.12,.018,.025),"FFF8D8")
  arc.Transparency=1
  arc.Material=Enum.Material.Neon
  rings[i]=arc
 end
 local blur=Instance.new("BlurEffect",game:GetService("Lighting"))
 blur.Name="BeyondImpact"
 blur.Size=0
 local punch=0
 local time,age,cheer,shake=0,1,0,0
 local function hit(event,target)
  age=0
  local heavy=event.damage>=12 or event.target.hp<=0
  local tone=rgb(event.blocked and "9CEBFF" or heavy and "FFD65D" or "FFFFFF")
  local location=event.zone=="legs" and target.knee1 or event.zone=="body" and target.chest or target.head
  punch=event.rocked and 7 or event.blocked and 0 or 1.25
  flash.CFrame=location.CFrame+v(event.target.d*.26,0,.54)
  flash.Color=tone
  glow.Color=tone
  tag.TextColor3=tone
  tag.Text=event.blocked and "BLOK" or "-"..event.damage
  for _,a in ipairs(rays) do a.Color=tone end
  shake=(event.target.d==1 and .14 or .08)*(heavy and 1.5 or event.blocked and .25 or 1)
  if not event.blocked then cheer=heavy and 1.45 or .68 end
 end
 local function step(dt)
  time+=dt
  cheer-=dt
  audienceStep(time,cheer>0)
  if age>=.52 then return 0 end
  age+=dt
  local fade=math.min(1,age/.19)
  blur.Size=punch*math.max(0,1-age/.29)
  for j,p in ipairs(rings) do
   local radius=.29+fade*.96
   p.Transparency=math.min(1,.18+fade)
   p.Size=v(radius*.245,.022,.017)
   p.CFrame=cf(flash.Position)*rot(0,0,j*math.pi*2/#rings)*cf(0,radius,0)
  end
  flash.Transparency=math.min(1,fade*1.7)
  glow.Brightness=2.6*(1-fade)
  for i,a in ipairs(rays) do
   a.Transparency=fade
   a.Size=v((1-fade)*(.25+i%3*.08)+.02,.042,.042)
   a.CFrame=cf(flash.Position)*rot(0,0,i*math.pi*2/#rays)*cf(.2+fade*(.85+.18*(i%3)),0,0)
  end
  gui.Enabled=age<.52
  gui.StudsOffsetWorldSpace=v(0,.5+age*1.85,0)
  local factor=.72+.28*math.min(1,age/.08)
  gui.Size=UDim2.fromOffset(88*factor,42*factor)
  tag.TextTransparency=math.clamp((age-.31)/.21,0,1)
  tag.TextStrokeTransparency=.2+.8*tag.TextTransparency
  return math.sin(105*age)*shake*(1-fade)
 end
 return hit,step
end
return setup