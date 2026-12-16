-- Broadcast scenes. Only the live phase advances Bout.
local Show={}
local cf,rot=CFrame.new,CFrame.Angles
local scale=UDim2.fromScale
local rgb=Color3.fromHex
local paper,muted,ink,slate,accent,red,blue="F8F6EE","B5C1D2","101015","24252D","E91D31","FF5566","4D9CFF"
local function panel(parent,x,y,w,h,c,alpha)
 local p=Instance.new("Frame",parent)
 p.Size=scale(w,h)
 p.Position=scale(x,y)
 p.BackgroundColor3=rgb(c)
 p.BackgroundTransparency=alpha or 0
 p.BorderSizePixel=0
 return p
end
local function text(parent,str,x,y,w,h,c,limit,align)
 local l=Instance.new("TextLabel",parent)
 l.Text=str
 l.Size=scale(w,h)
 l.Position=scale(x,y)
 l.TextColor3=rgb(c)
 l.Font=Enum.Font.GothamBold
 l.TextScaled=true
 l.TextXAlignment=align or Enum.TextXAlignment.Center
 l.BackgroundTransparency=1
 local cap=Instance.new("UITextSizeConstraint",l)
 cap.MaxTextSize=limit or 22
 return l
end
local function button(parent,name,str,x,y,w,h,primary)
 local btn=Instance.new("TextButton",parent)
 btn.Name=name
 btn.Size=scale(w,h)
 btn.Position=scale(x,y)
 btn.BackgroundColor3=rgb(primary and accent or slate)
 btn.BorderSizePixel=0
 btn.TextScaled=true
 btn.Text=str
 btn.TextColor3=rgb(paper)
 btn.Font=Enum.Font.GothamBold
 if btn.MouseEnter then
  local scaler=Instance.new("UIScale",btn)
  local tween=game:GetService("TweenService")
  local function size(value)
   tween:Create(scaler,TweenInfo.new(.11,Enum.EasingStyle.Quad),{Scale=value}):Play()
  end
  btn.MouseEnter:Connect(function() size(1.018) end)
  btn.MouseLeave:Connect(function() size(1) end)
  btn.MouseButton1Down:Connect(function() size(.966) end)
  btn.MouseButton1Up:Connect(function() size(1) end)
 end
 local corner=Instance.new("UICorner",btn)
 corner.CornerRadius=UDim.new(.11,0)
 local cap=Instance.new("UITextSizeConstraint",btn)
 cap.MaxTextSize=primary and 24 or 18
 return btn
end
local function list(parent,count,top,step)
 local cells={}
 for i=1,count do
  local row=panel(parent,.05,top+step*(i-1),.9,step*.93,i%2==1 and slate or ink)
  cells[i]={text(row,"",.015,.18,.25,.64,red,21),text(row,"",.27,.21,.46,.58,paper,16),text(row,"",.735,.18,.25,.64,blue,21)}
 end
 return function(i,a,b,c)
  cells[i][1].Text=tostring(a)
  cells[i][2].Text=b
  cells[i][3].Text=tostring(c)
 end
end

local C=require(script.Parent:WaitForChild("Club"))
local Tour=require(script.Parent:WaitForChild("Tour"))
local Circuit=require(script.Parent:WaitForChild("Circuit"))
local duration={splash=1.64,draw=2.22,venue=2,red=1.85,blue=1.85,tape=2.56,face=1.55,corners=1.28,finish=1.08,replay=3.61,podium=2.22}
local nextPage={splash="home",draw="venue",venue="red",red="blue",blue="tape",tape="face",face="corners",corners="live",podium="summary",replay="podium"}
function Show.loading(gui)
 local sheet=panel(gui,0,0,1,1,"0A0A0E")
 local bars={}
 for i=1,3 do
  bars[i]=panel(sheet,.185+.031*i,-.2,.023,1.42,accent,.25+i*.16)
  bars[i].Rotation=24
 end
 local brand=text(sheet,"BEYOND",.21,.301,.58,.186,paper,140)
 local combat=text(sheet,"C O M B A T",.235,.494,.53,.087,accent,57)
 brand.Font=Enum.Font.GothamBlack
 combat.Font=Enum.Font.GothamBlack
 local base=panel(sheet,.282,.707,.436,.005,slate)
 local fill=panel(base,0,0,0,1,accent)
 local tag=text(sheet,"JAKARTA     /     INDONESIA",.24,.745,.52,.032,muted,16)
 return function(t)
  if t==nil then sheet.Visible=false return end
  local u=math.clamp(t/1.54,0,1)
  fill.Size=scale(u,1)
  brand.Position=scale(.21-(1-u)^4*.17,.301)
  combat.Position=scale(.235+(1-u)^4*.16,.494)
  for i,b in ipairs(bars) do b.Position=scale(.032*i+.015+u*.056,-.2) end
 end
end
function Show.new(gui,hero,rival,wing,ref,M,starter,mobile,stage,splash,remote)
 local scenes={}
 local p=C.new()
 p.audio,p.shake,p.auto,p.chat=true,true,true,false
 local scene,age="splash",0
 local enemy,tier,venue=2,nil,1
 local wheel
 local menu,tour
 local online=false
 local ragdollLevel
 local passId=C.cornerVIP.passId
 local market=passId>0 and (game.GameId or 0)>0 and game:GetService("MarketplaceService")
 local localPlayer=market and game:GetService("Players").LocalPlayer
 p.vipState=market and remote and "checking" or "unavailable"
 local format="mma"
 local lobbyRequest
 local saved
 local gymReturn="home"
 local gymSecond
 local askedGym=false
 local function page(name)
  local node=panel(gui,0,0,1,1,ink,1)
  node.Name=name node.Visible=false scenes[name]=node
  return node
 end
 local function go(k)
  scene=k age=0
  for name,node in pairs(scenes) do node.Visible=name==k end
  if k~="splash" then splash(nil) end
  stage.scene(k)
  if menu then menu.refresh(k) end
  pcall(function()
   local key=Enum.CoreGuiType.Chat
   if saved==nil then saved=starter:GetCoreGuiEnabled(key) end
   starter:SetCoreGuiEnabled(key,(k=="online" or (k=="live" and p.chat)) and saved or false)
  end)
 end
 local function home()
  online=false
  ragdollLevel=nil
  go("home")
  if remote and not askedGym then askedGym=true remote:FireServer("gymStatus") end
 end
 local function gymRequest(action,index)
  if remote then remote:FireServer(action,index) end
 end
 local function openGym(origin)
  gymReturn=origin
  go("gym")
 end
 local function gymBack()
  gymRequest("gymExit")
  if gymReturn=="home" then home() else go(gymReturn) end
 end
 local function names()
  return C.people[p.id][1],ragdollLevel and ("RAGDOLL LV "..ragdollLevel) or C.people[enemy][1]
 end
 local draw=panel(page("draw"),.313,.296,.374,.42,ink,.03)
 text(draw,"MENCARI LAWAN",.055,.079,.89,.092,red,18)
 local window=panel(draw,.047,.278,.906,.28,slate)
 window.ClipsDescendants=true
 local rolls={}
 for i=1,2 do rolls[i]=text(window,"",0,0,1,1,paper,27) end
 local drawTag=text(draw,"",.034,.687,.93,.128,muted,19)
 local venueCard=panel(page("venue"),.16,.643,.68,.163,ink,.05)
 local venueName=text(venueCard,"",.03,.12,.94,.45,paper,40)
 text(venueCard,"JAKARTA     •     MALAM TANDING",.03,.65,.94,.22,red,18)
 local gates={}
 for i,k in ipairs({"red","blue"}) do
  local plate=panel(page(k),.035,.715,.402,.165,ink,.04)
  panel(plate,0,0,.023,1,i==1 and accent or blue)
  text(plate,i==1 and "SUDUT MERAH" or "SUDUT BIRU",.077,.136,.89,.219,i==1 and red or blue,17,Enum.TextXAlignment.Left)
  gates[i]={plate,text(plate,"",.077,.42,.9,.392,paper,34,Enum.TextXAlignment.Left)}
 end
 local tape=panel(page("tape"),.302,.169,.396,.635,ink,.046)
 panel(tape,0,0,.5,.013,red)
 panel(tape,.5,0,.5,.013,blue)
 local namesTag=text(tape,"",.05,.051,.9,.125,paper,28)
 local tapeFormat=text(tape,"",.05,.198,.90,.061,red,16)
 local tale=list(tape,5,.304,.13)
 local face=panel(page("face"),.25,.793,.50,.097,ink)
 text(face,"WASIT    /    SIAP BERTANDING",.025,.17,.95,.66,paper,24)
 local corners=page("corners")
 local roundBar=panel(corners,.373,.726,.254,.102,ink,.06)
 panel(roundBar,0,0,1,.053,accent)
 text(roundBar,"RONDE   1",.055,.086,.89,.79,paper,42)
 local skip=button(gui,"Skip",mobile and "LEWATI" or "LEWATI    [ ENTER ]",.77,.89,.207,.078)
 skip.Visible=false
 local rest=panel(page("rest"),.052,.267,.294,.459,ink,.042)
 local restTitle=text(rest,"",.035,.065,.93,.139,paper,24)
 local restLines={}
 for i,label in ipairs({"KEPALA","BADAN","KAKI","STAMINA"}) do
  local y=.284+(i-1)*.168
  text(rest,label,.075,y,.317,.097,muted,17,Enum.TextXAlignment.Left)
  local bar=panel(rest,.424,y+.022,.387,.052,slate)
  restLines[i]={panel(bar,0,0,1,1,blue),text(rest,"",.822,y,.14,.098,paper,16)}
 end
 local endText=text(page("finish"),"",.255,.174,.49,.147,accent,79)
 endText.TextStrokeTransparency=.14
 local replay=page("replay")
 panel(replay,0,0,1,.09,"08080C")
 panel(replay,0,.91,1,.09,"08080C")
 text(replay,"●    TAYANG ULANG     /     KO",.044,.025,.382,.044,red,21,Enum.TextXAlignment.Left)
 local podium=panel(page("podium"),.184,.736,.632,.16,ink,.034)
 local winner=text(podium,"",.03,.052,.94,.56,paper,38)
 local method=text(podium,"",.03,.65,.94,.24,red,19)
 local summary=panel(page("summary"),.172,.041,.656,.918,ink,.029)
 panel(summary,0,0,1,.01,accent)
 local result=text(summary,"",.04,.036,.92,.088,paper,39)
 local sub=text(summary,"",.04,.134,.92,.043,muted,17)
 local row=list(summary,10,.201,.055)
 local earnings=text(summary,"",.045,.77,.91,.055,"FFD356",21)
 local again=button(summary,"Again","TANDING LAGI",.05,.854,.556,.105,true)
 local back=button(summary,"Home","MENU",.621,.854,.329,.105)
 local coach=panel(page("coach"),.13,.06,.74,.88,ink,.012)
 panel(coach,0,0,1,.009,accent)
 local coachTitle=text(coach,"EVALUASI PvP",.049,.041,.9,.12,paper,46,Enum.TextXAlignment.Left)
 text(coach,"Statistik laga dan fokus latihan",.052,.168,.88,.061,muted,20,Enum.TextXAlignment.Left)
 local coachRows={}
 for i,name in ipairs(C.gym.names) do
  local card=panel(coach,.047,.251+(i-1)*.177,.906,.158,slate)
  text(card,name,.035,.097,.22,.35,paper,24,Enum.TextXAlignment.Left)
  coachRows[i]={metric=text(card,"",.267,.079,.689,.38,paper,20,Enum.TextXAlignment.Left),
   advice=text(card,"",.035,.502,.92,.382,muted,18,Enum.TextXAlignment.Left)}
 end
 button(coach,"CoachGym","BUKA GYM",.046,.816,.466,.122,true).Activated:Connect(function() openGym("coach") end)
 button(coach,"CoachSummary","RINGKASAN",.536,.816,.418,.122).Activated:Connect(function() go("summary") end)
 local function start(id,league,peer,gear,cornerSet,ragLevel)
  online=peer==true
  ragdollLevel=ragLevel
  tier=league
  if not id then
   repeat id=math.random(#C.people) until id~=p.id
  end
  enemy=id
  venue=online and 1 or tier and C.route[tier] or p.venue
  stage.venue(venue)
  C.dress(hero,p.id,p)
  if ragdollLevel then C.dressRagdoll(rival) else C.dress(rival,enemy,nil,gear,cornerSet) end
  wheel=enemy
  local a,b=C.people[p.id],C.people[enemy]
  tapeFormat.Text=M.format(format).name.."     /     3 RONDE"
  gates[1][2].Text,gates[2][2].Text=names()
  namesTag.Text=string.match(a[1],"^%S+").."   /   "..(ragdollLevel and gates[2][2].Text or string.match(b[1],"^%S+"))
  venueName.Text=C.venues[venue]
  tale(1,a[2],"ASAL",ragdollLevel and "GYM" or b[2])
  tale(2,ragdollLevel and "-" or a[3],ragdollLevel and "LEVEL RAGDOLL" or "USIA",ragdollLevel or b[3])
  tale(3,a[4].." cm","TINGGI",b[4].." cm")
  tale(4,a[5].." cm","JANGKAUAN",b[5].." cm")
  tale(5,a[7],"GAYA",b[7])
  tour.reset()
  go(online and "live" or league and "venue" or "draw")
 end
 local function lobby(context,id,league)
  lobbyRequest={context=context,id=id,league=league}
  go("lobby")
 end
 local function gymLobby(context)
  gymRequest("gymExit")
  lobbyRequest={context=context,fromGym=true}
  go("lobby")
 end
 local function lobbyBack()
  local request=lobbyRequest
  local context=request and request.context
  lobbyRequest=nil
  if request and request.waiting and remote then remote:FireServer("leave") end
  if request and request.fromGym then go("gym")
  elseif context=="career" then go("career") else home() end
 end
 local function chooseFormat(id)
  local request=lobbyRequest
  if not request then return end
  if request.context=="ragdoll" then
   if request.waiting then return end
   if not remote then menu.lobbyStatus("Ragdoll belum tersedia. Coba lagi di Play berikutnya.") return end
   request.waiting=true
   format=M.format(id).id
   menu.lobbyStatus("Menyiapkan Ragdoll…")
   remote:FireServer("ragdoll",p.id,format)
   return
  end
  lobbyRequest=nil
  format=M.format(id).id
  if request.context=="online" then go("online") else start(request.id,request.league) end
 end
 local function find(value)
  if not remote then menu.status("Server belum siap. Coba lagi di Play berikutnya.") return end
  remote:FireServer("find",p.id,value,C.look(p.id,p),format,C.cornerSet(p.vipState=="owned",p.vipSet))
 end
 local function leave() if remote then remote:FireServer("leave") end end
 local function updatePassMenu()
  if scene=="vip" then menu.updateVIP() end
 end
 local function refreshVIP()
  if not market or not remote then return end
  remote:FireServer("cornerVIP")
  if p.vipLoading or p.vipState=="owned" then return end
  p.vipLoading=true
  task.spawn(function()
   local ok,info=pcall(function() return market:GetProductInfoAsync(passId,Enum.InfoType.GamePass) end)
   p.vipLoading=false
   p.vipPrice=ok and info and info.IsForSale and tonumber(info.PriceInRobux) or nil
   updatePassMenu()
  end)
 end
 local function buyVIP()
  if not localPlayer or p.vipState~="locked" or not p.vipPrice or p.vipPrompt then return end
  p.vipPrompt=true
  p.vipMessage=nil
  updatePassMenu()
  local ok=pcall(function() market:PromptGamePassPurchase(localPlayer,passId) end)
  if not ok then
   p.vipPrompt=false
   p.vipMessage="Pembelian belum bisa dibuka. Coba lagi."
   updatePassMenu()
  end
 end
 menu=Circuit({page=page,panel=panel,text=text,button=button},p,hero,rival,wing,M,stage,{
  go=go,home=home,find=find,leave=leave,lobby=lobby,lobbyBack=lobbyBack,chooseFormat=chooseFormat,
  lobbyContext=function() return lobbyRequest and lobbyRequest.context end,
  format=function() return format end,
  refreshVIP=refreshVIP,buyVIP=buyVIP,
  openGym=openGym,gymBack=gymBack,gymRequest=gymRequest,gymLobby=gymLobby,
 })
 if market then
  market.PromptGamePassPurchaseFinished:Connect(function(player,id,purchased)
   if player~=localPlayer or id~=passId then return end
   p.vipPrompt=false
   p.vipMessage=not purchased and "Pembelian dibatalkan." or nil
   updatePassMenu()
  end)
 end
 tour=Tour(hero,rival,wing,ref,M,menu,stage)
 local function rematch()
  if ragdollLevel then lobby("ragdoll")
  elseif online then home() go("online") find("") else start(enemy,tier) go("venue") end
 end
 again.Activated:Connect(rematch)
 back.Activated:Connect(home)
 local function finish(s)
  s.fall=0
  local ko=s.a.hp==0 or s.b.hp==0
  endText.Text=ko and "KO" or "WAKTU HABIS"
  winner.Text=s.winner and (s.winner.name.."   /   PEMENANG") or "HASIL SERI"
  method.Text=(ko and "KO" or "POIN").."     •     RONDE "..s.round
  result.Text=s.result
  sub.Text="RONDE "..s.round.."     /     "..math.clamp(math.floor(60-s.time),0,60).." DETIK     /     "..C.venues[venue]
  local a,b=s.a.stats,s.b.stats
  local function accuracy(st)
   if st.attempts==0 then return "—" end
   return math.floor(100*st.landed/st.attempts+.5).."%"
  end
  row(1,s.a.name,"STATISTIK",s.b.name)
  row(2,a.landed.." / "..a.attempts,"MASUK / COBA",b.landed.." / "..b.attempts)
  row(3,accuracy(a),"AKURASI",accuracy(b))
  row(4,a.damage,"DAMPAK",b.damage)
  row(5,a.blocks,"BLOK",b.blocks)
  row(6,a.counters,"COUNTER",b.counters)
  row(7,a.takedowns,"TAKEDOWN",b.takedowns)
  row(8,a.best,"KOMBO TERBAIK",b.best)
  row(9,a.rocked,"GOYAH",b.rocked)
  row(10,a.head.." / "..a.body.." / "..a.legs,"KEPALA / BADAN / KAKI",b.head.." / "..b.body.." / "..b.legs)
  earnings.Text=C.reward(p,s,tier)
  again.Text=ragdollLevel and "LAWAN RAGDOLL LAGI" or online and "CARI LAWAN LAGI" or "TANDING LAGI"
  local showEvaluation=ragdollLevel~=nil or (online and s.winner==s.b)
  nextPage.podium=showEvaluation and "coach" or "summary"
  if showEvaluation then
   coachTitle.Text=ragdollLevel and "EVALUASI RAGDOLL" or "EVALUASI PvP"
   local landed,bLanded=a.landed,b.landed
   local perHit=(a.cleanDamage or 0)/math.max(1,landed)
   local theirHit=(b.cleanDamage or 0)/math.max(1,bLanded)
   local drained=a.lowEnergy or 0
   local missed=a.outOfRange or 0
   local weakPower=landed>=3 and bLanded>=3 and perHit<theirHit*.85
   local weakStamina=drained>=2
   local weakAgility=missed>=2 and missed/math.max(a.attempts,1)>=.25
   coachRows[1].metric.Text=string.format("%.1f damage per hit / lawan %.1f",perHit,theirHit)
   coachRows[2].metric.Text=drained.." serangan batal karena stamina"
   coachRows[3].metric.Text=missed.." dari "..a.attempts.." serangan di luar jangkauan"
   coachRows[1].advice.Text=weakPower and "Fokus Power: pukul samsak untuk menaikkan damage."
    or (landed<3 or bLanded<3) and "Perlu lebih banyak hit bersih untuk menilai Power." or "Damage per hit cukup kuat."
   coachRows[2].advice.Text=weakStamina and "Fokus Stamina: latih tempo dan beri jeda antarserangan."
    or a.attempts==0 and "Coba beberapa serangan untuk menilai Stamina." or "Stamina jarang menghambat serangan."
   coachRows[3].advice.Text=weakAgility and "Fokus Agility: latih langkah masuk sebelum menyerang."
    or a.attempts==0 and "Coba mendekat dan menyerang untuk mengukur jangkauan." or "Jangkauan cukup konsisten."
  end
  nextPage.finish=ko and "replay" or "podium"
  go("finish")
 end
 local intro={draw=true,venue=true,red=true,blue=true,tape=true,face=true,corners=true}
 local function enter()
  if scene=="home" then lobby("solo")
  elseif scene=="splash" then home()
  elseif scene=="summary" then rematch()
  elseif intro[scene] then C.dress(rival,enemy) go("live")
  elseif scene=="replay" then go("podium")
  elseif scene=="podium" then go(nextPage.podium)
  elseif scene=="style" then menu.save()
  elseif scene=="guide" then home() end
 end
 skip.Activated:Connect(function() if intro[scene] or scene=="replay" then enter() end end)
 local function step(dt)
  age+=dt
  if scene=="gym" then
   local second=math.floor(os.clock())
   if second~=gymSecond then gymSecond=second menu.gymTick() end
  end
  if duration[scene] and age>=duration[scene] then go(nextPage[scene]) end
  if scene=="splash" then splash(age)
  elseif scene=="draw" then
   local q=math.max(0,1-age/1.72)
   local offset=16*q*q
   local pick=(enemy-1+math.floor(offset+.5))%#C.people+1
   if wheel~=pick then wheel=pick C.dress(rival,pick) end
   for j,l in ipairs(rolls) do
    local i=(enemy-1+math.floor(offset)+j-1)%#C.people+1
    l.Text=C.people[i][1]
    l.Position=scale(0,j-1-offset%1)
   end
   drawTag.Text=q>0 and M.format(format).name or C.people[enemy][7].."    •    "..C.people[enemy][2]
  elseif scene=="red" or scene=="blue" then
   local g=gates[scene=="red" and 1 or 2]
   g[1].Position=scale(.035-.5*math.max(0,1-age*3.2)^2,.715)
  end
  skip.Visible=intro[scene] or scene=="replay"
  return scene
 end
 local function pose(s,dt,cam,t,shake)
  if scene=="live" and online then
   local opening=s.round==1 and s.wait>.62
   scenes.tape.Visible=opening and s.wait>2.1
   scenes.face.Visible=opening and not scenes.tape.Visible
   if opening then
    tour.pose(scenes.tape.Visible and "tape" or "face",math.max(0,2.1-s.wait),s,dt,cam,t,shake)
    return
   end
  end
  local resting=scene=="live" and s.round>1 and s.wait>1.15
  if scenes.rest.Visible~=resting then
   scenes.rest.Visible=resting
   if scene=="live" then stage.scene(resting and "rest" or "live") end
  end
  if resting then
   restTitle.Text="JEDA    /    "..math.ceil(s.wait-1.15).." DETIK"
   local a=s.a
   local energy=(s.breakStats or {100})[1]
   for i,v in ipairs({a.head,a.body,a.legs,math.floor(energy+(100-energy)*math.clamp((5.4-s.wait)/4.25,0,1))}) do
    local pair=restLines[i]
    pair[1].Size=scale(v/100,1)
    pair[1].BackgroundColor3=rgb(i==4 and "FFD100" or v<36 and red or "4DC693")
    pair[2].Text=tostring(v)
   end
  end
  tour.pose(resting and "rest" or scene,age,s,dt,cam,t,shake)
 end
 local function newBout()
  local s=M.new(format)
  s.a.name,s.b.name=names()
  if not online then C.config(p,s,enemy,tier) end
  s.online=online
  return s
 end
 local function hide()
  if enemy==p.id then enemy=enemy%#C.people+1 end
  C.dress(rival,enemy)
  go("lab")
  return names()
 end
 local function network(event,id,gear,pairedFormat,cornerSet)
  if event=="ragdollStatus" and scene=="lobby" and lobbyRequest and lobbyRequest.context=="ragdoll" then
   lobbyRequest.waiting=false
   menu.lobbyStatus(id)
  elseif event=="ragdoll" then
   if scene=="lobby" and lobbyRequest and lobbyRequest.context=="ragdoll" and lobbyRequest.waiting and format==id then
    lobbyRequest=nil
    start(3,nil,true,nil,nil,gear)
   else leave() end
  elseif event=="gym" then
   p.gym=id
   p.gymClock=os.clock()
   if scene=="gym" then menu.gymTick() end
  elseif event=="cornerVIP" then
   p.vipState=id
   updatePassMenu()
  elseif event=="profile" and not p.loaded then
   p.loaded=true
   p.cloud=gear==true
   for _,field in ipairs({"wins","losses","draws","xp"}) do p[field]+=id[field] or 0 end
   if scene=="home" then menu.refresh("home") end
  elseif event=="status" then menu.status(id)
 elseif event=="challenge" and (scene=="home" or scene=="lobby" or scene=="online") then
  menu.invite(id,scene,gear)
  elseif event=="paired" then
  if scene=="online" and M.format(pairedFormat).id==format then start(id,nil,true,gear,cornerSet) else leave() end
  elseif event=="waiting" then menu.status("Menunggu pemain lain di server ini…")
  elseif event=="left" and online and scene=="live" then
   menu.message="LAWAN MENINGGALKAN LAGA"
   home()
  end
 end
 go("splash")
 return {settings=p,home=home,labBtn=menu.lab,hide=hide,step=step,enter=enter,finish=finish,pose=pose,newBout=newBout,
  online=function() return online and scene=="live" end,network=network,leave=leave,names=names,
  drag=function(delta) if scene=="style" then menu.rotate(delta) end end}
end
return Show
