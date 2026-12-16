local Venue=require(script.Parent:WaitForChild("Venue"))
local Shape=require(script.Parent:WaitForChild("Shape"))
local HUD=require(script.Parent:WaitForChild("HUD"))
local Ring=require(script.Parent:WaitForChild("Ring"))
local Lab=require(script.Parent:WaitForChild("Lab"))
local Show=require(script.Parent:WaitForChild("Show"))
local M=require(script.Parent:WaitForChild("Bout"))
local Motion=require(script.Parent:WaitForChild("Motion"))
local model=require(script.Parent:WaitForChild("Fighter"))
local ringside=require(script.Parent:WaitForChild("Ringside"))
local players=game:GetService("Players")
local input=game:GetService("UserInputService")
local run=game:GetService("RunService")
local light=game:GetService("Lighting")
local starter=game:GetService("StarterGui")
local rgb=Color3.fromHex
local cf,rot,v=CFrame.new,CFrame.Angles,Vector3.new
local red,blue,ink,white,gold="FF415C","35D1FF","0C1324","F6FAFF","FFD472"
light.GlobalShadows=false
light.ClockTime=0
light.Ambient=rgb("686375")
light.OutdoorAmbient=rgb("7A8092")
light.Brightness=1.5
local bloom=Instance.new("BloomEffect",light)
bloom.Name="ArenaLights"
bloom.Intensity=.235
bloom.Size=19
bloom.Threshold=1.37
local grade=Instance.new("ColorCorrectionEffect",light)
grade.Name="FightNight"
grade.Contrast=.067
grade.Saturation=.058
local focus=Instance.new("DepthOfFieldEffect",light)
focus.Name="RingsideFocus"
focus.FarIntensity=.28
focus.NearIntensity=0
focus.InFocusRadius=4.5
focus.FocusDistance=7
local scene=Instance.new("Folder",workspace)
scene.Name="Ringside"
local function block(name,size,c)
 local p=Instance.new("Part")
 p.Name=name
 p.Size=size
 p.Color=rgb(c)
 p.Anchored=true
 p.CanCollide=false
 p.CanQuery=false
 p.CanTouch=false
 p.CastShadow=false
 p.Material=Enum.Material.SmoothPlastic
 p.Parent=scene
 return p
end
local lamps={}
local function lamp(x,y,z,tone,power,radius)
 local bulb=block("Lamp",v(.1,.1,.1),tone)
 bulb.CFrame=cf(x,y,z)
 bulb.Transparency=1
 local source=Instance.new("PointLight",bulb)
 source.Color=rgb(tone)
 source.Brightness=power
 source.Range=radius
 table.insert(lamps,source)
end
lamp(1,6,4,"FFE2C8",1.08,16)
lamp(4,5.9,3,"FFF0E1",1.16,8)
lamp(-6,5,-3,"FF805E",1.05,10)
lamp(6,5,-3,"69BEFF",1.26,10)
local setRing=Ring(block)
local board=block("Jakarta",v(11,1.46,.22),ink)
board.CFrame=cf(0,9.7,-21)*rot(0,math.pi,0)
local panel=Instance.new("SurfaceGui",board)
panel.Face=Enum.NormalId.Front
panel.CanvasSize=Vector2.new(1100,146)
panel.LightInfluence=0
local logo=Instance.new("TextLabel",panel)
logo.Size=UDim2.fromScale(1,1)
logo.RichText=true
logo.Text='<font color="#FF415C">///</font>   BEYOND COMBAT   <font color="#35D1FF">///</font>'
logo.Font=Enum.Font.GothamBlack
logo.TextScaled=true
logo.TextColor3=rgb(white)
logo.BackgroundTransparency=1
local gui=Instance.new("ScreenGui")
gui.Name="BeyondCombat"
gui.ResetOnSpawn=false
gui.Parent=players.LocalPlayer:WaitForChild("PlayerGui")
local mobile=input.TouchEnabled and not input.KeyboardEnabled
local splash=Show.loading(gui)
local Stage=require(script.Parent:WaitForChild("Stage"))
local ok,err=pcall(Shape.load)
if not ok then warn("Beyond Combat | Model cadangan: "..tostring(err)) end
local hero=model(scene,red,"CA8057",1)
local rival=model(scene,"225DCD","B67247",-1)
local wing=model(scene,"CB8F36","8A5230",1)
local ref=model(scene,"4B6379","AA7251",1,true)
local hit,effects=ringside(block)
local audio={}
local ids={bell="135309651997361",cheer="9112766176",win="9112766203",hit="75771399170221",hard="70841195817565",guard="82947349478563"}
for k,id in pairs(ids) do
 local sound=Instance.new("Sound",game:GetService("SoundService"))
 sound.Name="BC_"..k
 sound.Volume=(k=="cheer" or k=="win") and .21 or .44
 sound.SoundId="rbxassetid://"..id
 audio[k]=sound
end
local options
local function play(k)
 if options and not options.audio then return end
 local sound=audio[k]
 sound.TimePosition=0
 sound:Play()
end
local s=M.new()
local setVenue=Venue(light,logo,lamps)
local function switchVenue(outside,n)
 setVenue(outside)
 setRing(outside or n>=3)
end
local stage=Stage(block,light,switchVenue)
local remote=game:GetService("ReplicatedStorage"):WaitForChild("BeyondMatch",5)
local show=Show.new(gui,hero,rival,wing,ref,M,starter,mobile,stage,splash,remote)
options=show.settings
local held={}
local paused=false
local lab
local pending=nil
local clock={time=0,bank=0,pause=0}
local active=false
local studioPortrait=false
local packet,drag
local sent=0
local lastPhase,bellRound
if remote then remote.OnClientEvent:Connect(function(event,data,gear,format,cornerSet)
 if event=="frame" then
  if show.online() then packet=data end
 else
  if event=="left" and show.online() then
   active=false paused=false packet=nil
   table.clear(held)
  end
  show.network(event,data,gear,format,cornerSet)
 end
end) end
if remote then remote:FireServer("profile") end
local function press(k,obj)
 if lab and lab.open then lab.action(k) return end
 if not active or paused then return end
 if k=="A" or k=="F" or k=="G" or k=="D" then held[obj]=k
 elseif M.allows(s.format,k) and s.wait<=0 then pending=k end
end
local function pause()
 if lab and lab.open then lab.action("Space") return end
 if not active then return end
 paused=not paused
 table.clear(held)
 pending=nil
end
local function leaveMatch()
 if not active or not paused then return end
 if show.online() then show.leave() packet=nil end
 active,paused,pending=false,false,nil
 table.clear(held)
 s=M.new()
 show.home()
end
local hud,update=HUD(gui.Parent,mobile,press,pause,leaveMatch,M)
lab=Lab(gui,hero,rival,ref,show,M)
input.InputBegan:Connect(function(obj,used)
 if used then return end
 if not active and (obj.UserInputType==Enum.UserInputType.MouseButton1 or obj.UserInputType==Enum.UserInputType.Touch) then drag=obj end
 if lab.open then lab.action(obj.KeyCode.Name) return end
 if obj.KeyCode==Enum.KeyCode.P then pause() return end
 if obj.KeyCode==Enum.KeyCode.Return then show.enter()
 elseif obj.UserInputType==Enum.UserInputType.Keyboard then
  local k=obj.KeyCode.Name
  press(({Space="I",E="K",LeftShift="F",RightShift="F",LeftControl="G",RightControl="G",W="D",S="A"})[k] or k,obj)
 elseif obj.UserInputType==Enum.UserInputType.MouseButton1 then press("J",obj)
 elseif obj.UserInputType==Enum.UserInputType.MouseButton2 then press("U",obj) end
end)
input.InputChanged:Connect(function(obj)
 if drag and (obj==drag or obj.UserInputType==Enum.UserInputType.MouseMovement) then show.drag(obj.Delta.X) end
end)
input.InputEnded:Connect(function(obj) held[obj]=nil if obj==drag then drag=nil end end)
input.WindowFocusReleased:Connect(function()
 drag=nil
 table.clear(held)
 pending=nil
end)
local function render(dt)
 if lab.open then
  hud.Visible=true
  lab.render(dt,update)
  effects(dt)
  return
 end
 if paused and not show.online() then dt=0 end
 local phase=show.step(dt)
 local portrait=phase=="style" or phase=="home" or phase=="settings" or phase=="roster" or phase=="vip"
 if portrait~=studioPortrait then
  studioPortrait=portrait
  light.Ambient=rgb(portrait and "948686" or "686375")
  light.OutdoorAmbient=rgb(portrait and "AAA3A7" or "7A8092")
  lamps[1].Brightness=portrait and .59 or .72
  lamps[2].Brightness=portrait and .65 or .36
 end
 if phase~=lastPhase then
  if phase=="red" or phase=="blue" then play("cheer") elseif phase=="podium" then play("win") end
  lastPhase=phase
 end
 if phase=="live" and not active then
  s=show.newBout()
  bellRound=0
  s.wait=s.online and 4 or 1.15
  sent=0
  active=true
  clock={time=0,bank=0,pause=0}
  pending=nil
  table.clear(held)
 end
 local back,guard,forward=false,false,false
 for _,k in pairs(held) do
  if k=="A" then back=true elseif k=="D" then forward=true elseif k=="G" then guard="low" elseif not guard then guard=true end
 end
 local previous=s.serial
 local dir=back and -1 or forward and 1 or (not options.auto and 0 or nil)
 if active and s.online then
  sent+=dt
  if sent>=.08 or pending then
   remote:FireServer("input",pending or "",guard,dir)
   pending=nil sent=0
  end
  if packet then
   s=M.restore(packet)
   packet=nil
   s.a.name,s.b.name=show.names()
   s.online=true
  end
  clock.time+=dt
 elseif active and not paused then
  Motion.tick(clock,dt,function()
   local beforeStep=s.impact
   M.step(s,1/60,pending,guard,dir)
   pending=nil
   if s.impact and s.impact~=beforeStep then return s.impact.pause end
   return nil
  end)

 end
 if active and s.wait<=0 and s.round~=bellRound then play("bell") bellRound=s.round end
 local camera=workspace.CurrentCamera
 camera.CameraType=Enum.CameraType.Scriptable
 camera.FieldOfView=39
 local shake=effects(dt)
 show.pose(s,dt,camera,clock.time,options.shake and shake or 0)
 focus.Enabled=phase=="home" or phase=="style" or phase=="podium" or phase=="replay" or phase=="face" or phase=="roster"
 if s.impact and s.serial~=previous then
  play(s.impact.blocked and "guard" or s.impact.damage>=12 and "hard" or "hit")
  hit(s.impact,s.impact.target==s.a and hero.parts or rival.parts)
 end
 if active and s.result then
  active=false paused=false
  show.finish(s)
 end
 hud.Visible=active
 if active then update(s,back,guard,paused) end
end
run:BindToRenderStep("BeyondCombat",Enum.RenderPriority.Camera.Value+1,render)
