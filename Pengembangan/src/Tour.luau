-- Shot list and replay buffer shared by solo and server matches.
local cf,rot=CFrame.new,CFrame.Angles
local function ease(x) x=math.clamp(x,0,1) return x*x*(3-2*x) end
local front=-math.pi/2
return function(hero,rival,wing,ref,M,menu,stage)
 local display=M.new()
 local official=M.new()
 local t,bank,focus=0,0,0
 local history={}
 local function reset()
  table.clear(history)
  bank=0
 end
 local function record(s,time,dt)
  bank+=dt
  if bank<1/48 and not s.result then return end
  bank=0
  table.insert(history,{time=time,pose=M.snap(s),at=t})
  while #history>1 and t-history[1].at>1.37 do table.remove(history,1) end
 end
 local function pose(phase,age,s,dt,cam,clock,shake)
  t+=dt
  local ratio=math.clamp(cam.ViewportSize.X/math.max(1,cam.ViewportSize.Y),.37,2.5)
  local function camera(x,y,z,target,yaw)
   cam.CFrame=cf(x,target,0)*rot(0,yaw or 0,0)*cf(0,y-target,z)*rot(-math.atan2(y-target,z),0,0)
  end
  local shown={}
  local function put(rig,x,yaw,z,opts)
   local q=opts or {}
   q.x=x q.yaw=yaw q.z=z or 0
   shown[rig]=true
   if rig==ref then rig.pose(official,official.a,t,q)
   else rig.pose(display,rig==hero and display.a or display.b,t,q) end
  end
  local function attack(key,elapsed)
   local m=M.moves[key]
   if elapsed<m[1]+m[2] then
    display.a.action=key
    display.a.lock=m[1]+m[2]-elapsed
   end
  end
  display.a.action=nil
  display.a.lock=0
  local rest={rest=true}
  if phase=="live" or phase=="finish" or phase=="replay" then
   local frame=s
   local time=clock
   local replay=phase=="replay"
   if phase=="live" then record(s,time,dt) end
   if replay and #history>0 then
    local last=history[#history]
    local desired=last.at-1.25+math.min(age,2.5)*.5
    local row=last
    for _,entry in ipairs(history) do if entry.at>=desired then row=entry break end end
    frame=M.restore(table.clone(row.pose))
    time=row.time
    if age>=2.5 then frame=M.restore(table.clone(last.pose)) frame.fall=ease((age-2.5)/.83) end
   elseif phase=="finish" and s.ground==0 then s.fall=ease((age-.09)/.54) end
   shown[hero],shown[rival]=true,true
   hero.pose(frame,frame.a,time)
   rival.pose(frame,frame.b,time)
   local mid=(frame.a.x+frame.b.x)/2
   put(ref,math.clamp(mid-6.642+math.sin(t*.8)*.48,-9.3,9.3),front,-3.8,{rest=true,both=phase=="finish"})
   local gap=frame.b.x-frame.a.x
   if replay then
    local cut=ease((age-2.35)/.52)
    camera(mid,3.02+2.12*cut,math.max(8.75,(gap+4.1)/(.66*ratio)),3.32-(frame.fall or 0)*1.24,-.325+age*.155+.36*cut)
   else
    local dist=math.max(13.14,(gap+5.45)/(ratio*.67))
    local close=frame.ground>0 and 1 or 0
    camera(mid+shake,3.42+shake*.34+close*1.55,dist-close,2.31-close*.925,.042*math.sin(t*.79))
   end
  elseif phase=="rest" then
   put(hero,0,front-.34,0,{rest=true,seat=true})
   put(ref,-.65,front+.38,-1.25,{rest=true,open=true})
   camera(-.92,2.8,math.max(7.7,7/ratio),2.19,.045*age)
  elseif phase=="gym" then
   local tall=ratio<1.12
   local d=math.max(11.5,7.4/ratio)
   local x=tall and -1.4 or d*.71*ratio*.185
   local exercise=menu.gymExercise
   local beat=age%(exercise==2 and .57 or .95)
   if exercise then attack(({"U","J","Q"})[exercise],beat) end
   put(hero,x+(exercise==3 and .32*math.sin(age*4) or 0),-.28,0,{rest=not exercise,march=exercise==3})
   stage.train(x+3.08,exercise and exercise~=3 and math.sin(beat*6.3)*.14 or 0)
   camera(0,3.1,d,tall and 1.38 or 2.64)
  elseif phase=="vip" then
   local tall=ratio<1.12
   local d=math.max(10.2,6/ratio)
   local x=tall and 0 or d*.71*ratio*.22
   put(hero,x,front-.24+.15*math.sin(age*.8),0,{rest=true})
   camera(0,2.77,d,tall and 1.05 or 2.53)
  elseif phase=="roster" then
   local d=math.max(9.8,7.9/ratio)
   local mid=d*.71*ratio*.24
   put(hero,mid,front-.39+.12*math.sin(age),0,{portrait=true})
   -- Keep the live model clear of the roster cards.
   camera(0,2.32,d,ratio<1.12 and 1.05 or 2.62)
  elseif phase=="arena" or phase=="venue" then
   local u=phase=="arena" and .3+.08*math.sin(t) or ease(age/2)
   camera(phase=="arena" and -4 or 0,16.2-u*11,22-u*9.2,1.88,.32-u*.38)
  elseif phase=="red" or phase=="blue" then
   local u=ease(age/1.81)
   put(phase=="red" and hero or rival,0,front-.09,-3.23+u*5.91,{rest=true,march=true})
   camera(0,2.29+u*.52,7.56+u*.94,3.12+u*.43)
  elseif phase=="tape" or phase=="draw" then
   local d=math.max(9.82,9.32/ratio)
   local x=d*.71*ratio*.302
   put(hero,-x,front+.35,0,rest)
   put(rival,x,front-.33,0,rest)
   camera(0,2.96,d,2.61)
  elseif phase=="podium" or phase=="summary" then
   local draw=not s.winner
   put(s.winner==s.b and rival or hero,-1.08,front,0,{rest=true,lift=not draw and -1 or nil})
   if draw then put(rival,1.09,front,0,rest) else put(ref,1.09,front,0,{rest=true,lift=1}) end
   camera(0,1.75,math.max(8.9,6.9/ratio),3.45,.14*math.cos(age))
  elseif phase=="corners" then
   local u=ease(age/1.28)
   put(hero,-1.57-1.43*u,0,0,{march=true,rest=true})
   put(rival,1.57+1.43*u,math.pi,0,{march=true,rest=true})
   put(ref,-u*5.8,front,-1.22-u*2.58,{rest=true,open=true})
   camera(0,3.16+3.2*math.sin(u*math.pi),math.max(6.56+6.58*u,(6.89+9*u)/ratio),3.58-1.27*u)
  elseif phase=="face" then
   put(hero,-1.57,0,0,rest)
   put(rival,1.57,math.pi,0,rest)
   put(ref,0,front,-1.22,{rest=true,open=true})
   camera(0,3.16,math.max(7.29-age*.47,6.89/ratio),3.58)
  elseif phase=="guide" then
   local key=menu.preview
   local m=M.moves[key]
   local d=math.max(10.6,10.7/ratio)
   local x=d*.71*ratio*.098
   menu.previewTime=(menu.previewTime+dt)%(m[1]+m[2]+.85)
   attack(key,menu.previewTime)
   put(hero,x,0,0)
   local since=math.max(0,menu.previewTime-m[1])
   stage.train(x+3.39,math.sin(since*9)*math.exp(-since*3)*.29)
   camera(0,3.21,d,2.58)
  else
   local home=phase=="home" or phase=="splash"
   focus+=((phase=="style" and menu.zoom or 0)-focus)*(1-math.exp(-dt*10))
   local zoom=phase=="style" and focus or 0
   local d=math.max(home and (7.58+.16*math.cos(t*.68)) or 9.94-6.33*zoom,(home and 6 or 8.42-4.55*zoom)/ratio)
   local offset=d*.71*ratio*(home and (ratio<1.12 and .04 or .19) or .241)
   local yaw=front-.39+.074*math.sin(t*.66)
   if phase=="style" then yaw=front+menu.angle end
   if home then
    local beat=age%10
    if beat>=6 then attack("I",beat-6)
    elseif beat>=3.5 then attack("U",beat-3.5)
    elseif beat>=3 then attack("J",beat-3) end
   end
   if home then yaw-=.94*math.max(ease(math.min(age%10-2.3,4.65-age%10)/.68),ease(math.min(age%10-5.3,7.54-age%10)/.68)) end
   put(hero,offset,yaw,0,{rest=not home,portrait=home})
   camera(0,home and 3.83 or 3.17+zoom*1.53,d,home and (ratio<1.12 and 1.74 or 3.73) or 2.55+zoom*2.02)
  end
  for i,rig in ipairs({hero,rival,wing,ref}) do
   if not shown[rig] then
    if rig.model.Parent then rig.model.Parent=nil end
   elseif not rig.model.Parent then rig.model.Parent=rig.container end
  end
 end
 return {pose=pose,reset=reset}
end
