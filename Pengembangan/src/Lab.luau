local Pose=require(script.Parent:WaitForChild("Pose"))
local function create(gui,a,b,ref,show,M)
 local lab={open=false}
 local state=M.new()
 local id,t,paused,speed=1,0,false,1
 local samples={{},{}}
 local count
 local function capture(_,p,q)
  local side=count<57 and 1 or 2
  local i=1+count%57
  local row=samples[side][i] or {}
  row.a,row.b,row.c=p,q,(p+q)*.5
  samples[side][i]=row
  count+=1
 end
 local panel=Instance.new("Frame",gui)
 panel.Position=UDim2.fromScale(.024,.015)
 panel.Size=UDim2.fromScale(.285,.106)
 panel.BackgroundTransparency=1
 panel.Visible=false
 local function button(id,x,w,y)
  local btn=Instance.new("TextButton",panel)
  btn.Name=id
  btn.Position=UDim2.fromScale(x,y)
  btn.Size=UDim2.fromScale(w,.44)
  btn.BackgroundColor3=Color3.fromHex("14141D")
  btn.BackgroundTransparency=.12
  btn.TextColor3=Color3.fromHex("FAFAFF")
  btn.TextScaled=true
  btn.Font=Enum.Font.GothamBold
  btn.BorderSizePixel=0
  btn.Text=id
  local limit=Instance.new("UITextSizeConstraint",btn)
  limit.MaxTextSize=15
  btn.Activated:Connect(function() lab.action(id) end)
  return btn
 end
 local title=button("R",0,1,0)
 local rate=button("S",0,.24,.48)
 button("KONTAK",.25,.416,.48)
 button("MENU",.675,.325,.48)
 function lab.begin()
  lab.open=true
  for _,rig in ipairs({a,b,ref}) do rig.model.Parent=rig.container end
  id,t,paused,speed=1,0,false,1
  state.a.name,state.b.name=show.hide()
  panel.Visible=true
 end
 show.labBtn.Activated:Connect(lab.begin)
 local keys={One=1,Two=2,Three=3,Four=4,J=1,F=2,K=3}
 function lab.action(key)
  if key=="MENU" or key=="Return" or key=="A" then
   panel.Visible=false
   lab.open=false
   show.home()
  elseif key=="L" then id,t,paused=4,0,false
  elseif keys[key] then
   id,t,paused=keys[key],0,false
  elseif key=="Space" or key=="P" then paused=not paused
  elseif key=="S" then speed=speed==1 and .5 or speed==.5 and .25 or 1
  elseif key=="C" or key=="KONTAK" then
   t,paused=Pose.impact[id],true
  elseif key=="R" then t,paused=0,false
  elseif key=="Right" or key=="Left" then
   paused=true
   t=math.clamp(t+(key=="Left" and -1 or 1)/60,0,Pose.duration)
  end
 end
 function lab.render(dt,update)
  if not paused then
   t+=math.min(dt,.08)*speed
   if t>=Pose.duration then id,t=id%4+1,0 end
  end
  count=0
  local offset=Pose.sample(id,t,capture)
  a.pose(state,state.a,t,nil,samples[1])
  b.pose(state,state.b,t,nil,samples[2])
  ref.pose(state,state.a,t,{x=-5.58,z=-3.57,rest=true,yaw=-1.35})
  local cam=workspace.CurrentCamera
  cam.CameraType=Enum.CameraType.Scriptable
  cam.FieldOfView=39
  local ratio=cam.ViewportSize.X/math.max(cam.ViewportSize.Y,1)
  local dist=math.max(12.36,14/math.max(.35,ratio))
  cam.CFrame=CFrame.new(0,3.36,dist)*CFrame.Angles(-math.atan2(1.04,dist),0,0)
  title.Text="DEMO    "..id.."  /  "..Pose.title[id]
  rate.Text=tostring(speed).."×"
  state.a.hp=78
  state.b.hp=86+(offset<0 and ({7,1,14,10})[id] or 0)
  state.a.energy=58+math.clamp(math.abs(offset)*29-6,0,18)
  state.b.energy=74
  state.a.action=math.abs(offset)<.26 and (id<3 and "J" or "K") or nil
  state.demo=true
  state.time=42
  update(state,false,false,paused)
 end
 return lab
end
return create