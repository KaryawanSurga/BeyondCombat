-- Layout coordinates follow the 1672 x 941 match reference.
local rgb,scale=Color3.fromHex,UDim2.fromScale
local paper,coal,red,blue,yellow="FAFAFD","1C1C22","E41432","1868DE","FFD000"
local function frame(parent,name,x,y,w,h,tone)
 local o=Instance.new("Frame")
 o.Name=name
 o.Position=scale(x,y)
 o.Size=scale(w,h)
 o.BorderSizePixel=0
 o.BackgroundTransparency=tone and 0 or 1
 if tone then o.BackgroundColor3=rgb(tone) end
 o.Parent=parent
 return o
end
local function corner(o,r)
 Instance.new("UICorner",o).CornerRadius=UDim.new(r,0)
end
local function text(parent,name,str,x,y,w,h,align,action)
 local o=Instance.new(action and "TextButton" or "TextLabel")
 o.Name=name
 o.Position=scale(x,y)
 o.Size=scale(w,h)
 o.Text=str
 o.Font=Enum.Font.GothamBlack
 o.TextScaled=true
 o.BackgroundTransparency=1
 o.BorderSizePixel=0
 o.TextXAlignment=align or Enum.TextXAlignment.Center
 o.TextColor3=rgb(paper)
 o.Parent=parent
 return o
end
local function flag(parent,x,malaysia)
 local f=frame(parent,"Flag",x,.087,.044,.258,"FFFFFF")
 if malaysia then
  for n=0,6 do frame(f,"Stripe",0,n/7,1,1/14,"CF0A2C") end
  frame(f,"Canton",0,0,.53,.57,"072560")
  local a=frame(f,"Moon",.07,.082,.224,.402,yellow)
  corner(a,.5)
  corner(frame(f,"Cut",.116,.064,.21,.38,"072560"),.5)
  text(f,"Star","✹",.245,.071,.23,.41).TextColor3=rgb(yellow)
 else frame(f,"Band",0,0,1,.5,"E51425") end
end
local function meter(panel,x,y,name,tone,right)
 local labelW=right and .066 or .064
 text(panel,name.."Label",name,x,y,labelW,.15,Enum.TextXAlignment.Left)
 local tr=frame(panel,name.."Track",x+(right and .070 or .068),y+.018,.222,.125,"46464D")
 corner(tr,.2)
 local fill=frame(tr,"Fill",0,0,1,1,tone)
 corner(fill,.19)
 local pct=text(panel,name.."Percent","100%",x+(right and .304 or .298),y,.038,.145,Enum.TextXAlignment.Right)
 return function(n)
  local num=math.clamp(n,0,100)
  fill.Size=scale(num/100,1)
  fill.Visible=num>0
  pct.Text=tostring(math.floor(num+.5)).."%"
 end
end
local function create(parent,mobile,press,onPause,onLeave,Bout)
 local layer=Instance.new("ScreenGui")
 layer.Name="MatchHUD"
 layer.ResetOnSpawn=false
 layer.ScreenInsets=Enum.ScreenInsets.DeviceSafeInsets
 layer.Parent=parent
 local root=frame(layer,"Fight",0,0,1,1)
 root.Visible=false
 local box=frame(root,"Scoreboard",mobile and .037 or .121,mobile and .75 or .815,mobile and .926 or .758,mobile and .124 or .109)
 -- Clipped corners and a continuous matte graphite backplate.
 local cuts=12
 for j=0,cuts-1 do
  local inset=.016*(1-(j+.5)/cuts)
  for _,y in ipairs({j*.22/cuts,1-(j+1)*.22/cuts}) do
   frame(box,"Bevel",inset,y,1-2*inset,.22/cuts+.002,coal)
  end
 end
 frame(box,"Base",0,.219,1,.562,coal)
 for _,x in ipairs({.409,.591}) do
  local edge=frame(box,"Separator",x,.056,.0012,.89,"81828B")
  edge.Rotation=x<.5 and 17 or -17
 end
 flag(box,.041,false)
 flag(box,.915,false)
 local player=text(box,"Player","RAKA PRATAMA",.101,.09,.29,.284,Enum.TextXAlignment.Left)
 local opponent=text(box,"Opponent","BAGAS WIJAYA",.6,.09,.298,.284,Enum.TextXAlignment.Right)
 local hpA=meter(box,.041,.462,"HP",red)
 local stA=meter(box,.041,.721,"STAMINA",yellow)
 local hpB=meter(box,.624,.462,"HP",blue,true)
 local stB=meter(box,.624,.721,"STAMINA",yellow,true)
 local timer=text(box,"Clock","1:00",.436,.10,.128,.50)
 local round=text(box,"Round","RONDE 1/3",.435,.655,.13,.195)
 local formatName=text(root,"FightFormat","",.367,.076,.266,.036)
 local badge=frame(root,"Brand",.425,.007,.15,.067)
 text(badge,"Wordmark","BEYOND",0,0,1,.66)
 text(badge,"Title","C O M B A T",0,.68,1,.28)
 local pause=text(root,"Pause","Ⅱ",.94,.027,.038,.062,nil,true)
 pause.BackgroundTransparency=.18
 pause.BackgroundColor3=rgb("090B0E")
 corner(pause,.5)
 pause.Activated:Connect(onPause)
 local leave=text(root,"LeaveMatch","AKHIRI LAGA & KEMBALI KE MENU",.33,.225,.34,.064,nil,true)
 leave.BackgroundTransparency=.04
 leave.BackgroundColor3=rgb(coal)
 corner(leave,.17)
 leave.Visible=false
 leave.Activated:Connect(onLeave)
 local controls={}
 local hints={}
 local caps={}
 local kneeSlot=false
 local left=mobile and .019 or .221
 local total=1-2*left
 for i,entry in ipairs({{"A","MUNDUR",.194},{"F","BLOK",.166},{"J","JAB",.146},{"K","TENDANG",.213},{"L","TAKEDOWN",.241}}) do
  local k=entry[1]
  local width=entry[3]*total
  local btn=text(root,"Control"..k,"",left,mobile and .887 or .938,width,mobile and .099 or .046,nil,true)
  left+=width+.01*total
  btn.BackgroundTransparency=.025
  btn.BackgroundColor3=rgb(coal)
  corner(btn,.175)
  controls[k]=btn
  if not mobile then
   local cap=text(btn,"Key",k,.047,.148,.034/width*.55,.704)
   caps[k]=cap
   cap.BackgroundTransparency=.18
   cap.BackgroundColor3=rgb("06060A")
   corner(cap,.155)
  end
  local dx=mobile and .04 or .09+.019/width
  hints[k]=text(btn,"Label",entry[2],dx,.24,.95-dx,.52)
  btn.InputBegan:Connect(function(obj)
   if obj.UserInputType==Enum.UserInputType.Touch or obj.UserInputType==Enum.UserInputType.MouseButton1 then press(k=="L" and kneeSlot and "N" or k,obj) end
  end)
 end
 local notice=text(root,"Notice","",.37,.116,.26,.043)
 notice.TextStrokeTransparency=.25
 local hint=text(root,"Hint","",.30,.184,.4,.035)
 hint.TextStrokeTransparency=.18
 local zones={}
 local streak=text(root,"Streak","",.705,.27,.222,.067)
 streak.TextStrokeTransparency=.22
 streak.TextColor3=rgb("FFDB65")
 local glow={}
 for j=1,2 do
  local group=frame(root,"Condition",j==1 and .022 or .825,mobile and .17 or .115,.151,.062)
  zones[j]={panel=group}
  for k,name in ipairs({"head","body","legs"}) do
   local x=(k-1)*.332
   local card=frame(group,"Zone",x,0,.31,1,coal)
   corner(card,.1)
   text(card,"Region",({"ATAS","BADAN","KAKI"})[k],.025,.05,.95,.32)
   local number=text(card,"Points","100",0,.38,1,.42)
   local line=frame(card,"Health",0,.9,1,.1,red)
   zones[j][name]={number,line}
  end
  local g=frame(root,"Vignette",j==1 and 0 or .83,0,.17,1,"D31631")
  g.Visible=false
  local fade=Instance.new("UIGradient",g)
  fade.Transparency=NumberSequence.new(0,1)
  fade.Rotation=j==1 and 0 or 180
  glow[j]=g
 end
 local more={}
 for i,action in ipairs({{"U","CROSS"},{"I","ATAS"},{"O","BAWAH"},{"G","BLOK BAWAH"},{"H","HOOK"},{"Y","UPPERCUT"},{"B","BADAN"},{"Q","ELAK"}}) do
  local k=action[1]
  local w=mobile and .153 or .102
  local slot=(i-1)%4
  local x=(slot<2 and .02 or .98-2*w-.005)+slot%2*(w+.005)
  local btn=text(root,"Extra"..k,(mobile and "" or k.."  ")..action[2],x,(mobile and .669 or .749)-(i>4 and (mobile and .08 or .056) or 0),w,mobile and .073 or .052,nil,true)
  corner(btn,.12)
  btn.BackgroundTransparency=.15
  Instance.new("UITextSizeConstraint",btn).MaxTextSize=15
  btn.InputBegan:Connect(function(obj)
   if obj.UserInputType==Enum.UserInputType.Touch or obj.UserInputType==Enum.UserInputType.MouseButton1 then press(k,obj) end
  end)
  more[k]=btn
 end
 local function update(s,back,guard,paused)
  kneeSlot=not s.demo and Bout.allows(s.format,"N")
  formatName.Visible=not s.demo
  formatName.Text=Bout.format(s.format).name
  player.Text=s.a.name or "RAKA PRATAMA"
  opponent.Text=s.b.name or "BAGAS WIJAYA"
  for i,f in ipairs({s.a,s.b}) do
   zones[i].panel.Visible=not s.demo
   for _,name in ipairs({"head","body","legs"}) do
    local n=f[name]
    local color=rgb(n<30 and "FF4858" or n<66 and "FFCB3A" or "72DDAB")
    local pair=zones[i][name]
    pair[1].Text=tostring(n)
    pair[1].TextColor3=color
    pair[2].BackgroundColor3=color
    pair[2].Size=scale(n/100,.1)
   end
   glow[i].Visible=s.a.dazed>0 or s.a.hp<25
   glow[i].BackgroundTransparency=math.clamp(.85-.63*s.a.dazed,.36,.91)
  end
  local e=s.impact
  streak.Visible=e~=nil and s.flash>0 and not e.blocked and not paused and (e.combo or 0)>1
  if streak.Visible then
   streak.Position=scale(e.attacker==s.a and .697 or .079,.241+.06*s.flash)
   streak.Text=e.combo.." HIT"
  end
  for k,btn in pairs(more) do
   btn.Visible=not s.demo and s.ground<=0 and not paused and (k=="G" or Bout.allows(s.format,k))
   btn.BackgroundColor3=rgb((k==s.a.action or (k=="G" and guard=="low")) and red or coal)
  end
  hpA(s.a.hp)
  hpB(s.b.hp)
  stA(s.a.energy)
  stB(s.b.energy)
  local secs=math.max(0,math.ceil(s.time))
  timer.Text=string.format("%d:%02d",math.floor(secs/60),secs%60)
  round.Text="RONDE "..s.round.."/3"
  local ground=s.ground>0
  leave.Visible=paused and not s.demo
  pause.Text=paused and "▶" or "Ⅱ"
  notice.Visible=paused or s.wait>0 or s.flash>0 or ground
  notice.Text=paused and (s.online and "LAGA TETAP BERJALAN" or "JEDA") or s.wait>0 and "RONDE  "..s.round.."   /   SIAP" or ground and (s.top==s.a and "ATAS   /   JAB" or "LOLOS   "..s.press.." / 3") or s.info
  notice.TextColor3=rgb(s.info=="GOYAH!" and "FF772E" or s.info=="COUNTER" and yellow or paper)
  hint.Visible=not paused and (ground or s.a.energy<9 or s.wait>0)
  hint.Text=ground and (s.top==s.a and "Ketuk JAB berulang" or "Ketuk LOLOS 3 kali") or s.a.energy<9 and "Mundur untuk pulihkan stamina" or "Maju otomatis   •   Tahan untuk blok atau mundur"
  if s.round>1 and s.wait>1.15 and not paused then notice.Text="JEDA RONDE" hint.Visible=false end
  for k,btn in pairs(controls) do
   local key=k=="L" and kneeSlot and "N" or k
   btn.Visible=ground and k==(s.top==s.a and "J" or "L") or not ground and (s.demo or k=="A" or k=="F" or Bout.allows(s.format,key))
   local active=key==s.a.action or (k=="A" and back) or (k=="F" and guard==true)
   btn.BackgroundColor3=rgb(active and "E31D31" or coal)
  end
  hints.L.Text=ground and "LOLOS" or s.demo and "PINGGUL" or kneeSlot and "LUTUT" or "TAKEDOWN"
  if caps.L then caps.L.Text=kneeSlot and "N" or "L" end
  hints.A.Text=s.demo and "MENU" or "MUNDUR"
 end
 return root,update
end
return create
