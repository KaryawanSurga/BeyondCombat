local players=game:GetService("Players")
players.CharacterAutoLoads=false
local scripts=game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts")
local M=require(scripts:WaitForChild("Bout"))
local Motion=require(scripts:WaitForChild("Motion"))
local club=require(scripts:WaitForChild("Club"))
local bus=Instance.new("RemoteEvent")
bus.Name="BeyondMatch"
local queue,playing,matches,limits={},{},{},{}
local function send(p,...)
 if p.Parent==players then bus:FireClient(p,...) end
end
local gym=require(script.Parent:WaitForChild("GymService"))(players,send,club.gym)
local passId=club.cornerVIP.passId
local marketplace=passId>0 and (game.GameId or 0)>0 and game:GetService("MarketplaceService")
local vipAccess={}
local function checkCornerPass(p)
 if not marketplace then return end
 if vipAccess[p]=="owned" or vipAccess[p]=="checking" then return end
 vipAccess[p]="checking"
 task.spawn(function()
  local ok,ownership=pcall(function() return marketplace:GetPassOwnershipAsync(p,passId) end)
  if p.Parent~=players then return end
  local status="error"
  if ok and ownership then status=ownership.Owned and "owned" or "locked" end
  vipAccess[p]=status
  send(p,"cornerVIP",status)
 end)
end
if marketplace then
 players.PlayerAdded:Connect(checkCornerPass)
 for _,p in ipairs(players:GetPlayers()) do checkCornerPass(p) end
 players.PlayerRemoving:Connect(function(p) vipAccess[p]=nil end)
 marketplace.PromptGamePassPurchaseFinished:Connect(function(p,id,purchased)
  if id==passId and purchased and p.Parent==players then checkCornerPass(p) end
 end)
end
-- Server-owned online records. The unpublished place runs in session mode.
local records={}
local store
if game.GameId and game.GameId>0 and not game:GetService("RunService"):IsStudio() then
 local ok,value=pcall(function() return game:GetService("DataStoreService"):GetDataStore("BeyondCareer1") end)
 if ok then store=value else warn("Beyond Combat | Rekor sesi",value) end
end
local function load(p)
 if records[p] then return end
 local r={data={wins=0,losses=0,draws=0,xp=0,owner=game.JobId},revision=0}
 records[p]=r
 if store then
  local ok,value=pcall(function()
   return store:UpdateAsync("p"..p.UserId,function(old)
    if not old then return r.data end
    old.owner=game.JobId
    return old
   end)
  end)
  if records[p]~=r then return end
  if ok and value then r.data=value r.cloud=true else warn("Beyond Combat | Rekor sesi",value) end
 end
 r.ready=true
 if r.requested then send(p,"profile",r.data,r.cloud==true) end
end
local function save(p)
 local r=records[p]
 if not r or not r.cloud then return end
 while r.saving do task.wait(.1) end
 if not r.dirty then return end
 r.saving=true
 local stamp=r.revision
 local copy=table.clone(r.data)
 for attempt=1,3 do
  local ok,value=pcall(function()
   return store:UpdateAsync("p"..p.UserId,function(old)
    if old and old.owner~=game.JobId then return nil end
    return copy
   end)
  end)
  if ok then
   if not value then r.cloud=false warn("Beyond Combat | Sesi lain sudah aktif") end
   if stamp==r.revision then r.dirty=false end
   break
  end
  warn("Beyond Combat | Simpan tertunda",value)
  if attempt<3 then task.wait(attempt) end
 end
 r.saving=false
end
local function result(p,won,draw)
 local r=records[p]
 if not r or not r.ready then return end
 local field=draw and "draws" or won and "wins" or "losses"
 r.data[field]+=1
 r.data.xp+=won and 75 or 30
 r.dirty=true
 r.revision+=1
 if r.cloud then task.spawn(save,p) end
end
if players.PlayerAdded then
 players.PlayerAdded:Connect(load)
 for _,p in ipairs(players:GetPlayers()) do task.spawn(load,p) end
 if store then game:BindToClose(function()
  local count=0
  for p in pairs(records) do
   count+=1
   task.spawn(function() save(p) count-=1 end)
  end
  while count>0 do task.wait(.1) end
 end) end
end
local function release(g)
 matches[g]=nil
 playing[g.a]=nil
 if g.b then playing[g.b]=nil end
end
local function leave(p)
 queue[p]=nil
 local g=playing[p]
 if g then
  release(g)
  if g.b then send(g.a==p and g.b or g.a,"left") end
 end
end
players.PlayerRemoving:Connect(function(p) leave(p) limits[p]=nil save(p) records[p]=nil end)
local function join(p,id,code,gear,formatId,vipSet)
 if playing[p] or type(id)~="number" or not club.people[id] then return end
 if type(code)~="string" or #code>21 then return end
 local format=M.format(formatId).id
 local cornerSet=club.cornerSet(vipAccess[p]=="owned",vipSet)
 if records[p] and not records[p].ready then send(p,"status","Rekor sedang dimuat, coba lagi.") return end
 queue[p]=nil
 local opponent
 if code:sub(1,1)=="@" then
  for _,other in ipairs(players:GetPlayers()) do
   if other~=p and other.Name:lower()==code:sub(2):lower() then opponent=other break end
  end
  if not opponent or playing[opponent] then send(p,"status","Pemain tidak tersedia di server.") return end
  code="@"..math.min(p.UserId,opponent.UserId)..":"..math.max(p.UserId,opponent.UserId)
 elseif #code>0 and (#code~=4 or not code:match("^%d+$")) then return end
 for rival,w in pairs(queue) do
  if w.code==code and w.format==format and rival.Parent==players then
   queue[rival]=nil
   local g={a=rival,b=p,state=M.new(format),one={},two={},clock={time=0,bank=0,pause=0},delta=0}
   club.applyFighter(g.state.a,w.id)
   club.applyFighter(g.state.b,id)
   club.gymBoost(g.state.a,gym.levels(rival))
   club.gymBoost(g.state.b,gym.levels(p))
   g.state.wait=4
   playing[p],playing[rival],matches[g]=g,g,true
   send(rival,"paired",id,club.sanitize(id,gear),format,cornerSet)
   send(p,"paired",w.id,w.look,format,w.cornerSet)
   return
  end
 end
 queue[p]={id=id,code=code,look=club.sanitize(id,gear),format=format,cornerSet=cornerSet}
 if opponent then
  send(opponent,"challenge",p.Name,format)
  send(p,"status","Menunggu @"..opponent.Name)
 else send(p,"waiting") end
end
local function joinRagdoll(p,id,formatId)
 if playing[p] or type(id)~="number" or not club.people[id] then return end
 local wins=gym.ragdollWins(p)
 if wins==nil then
  gym.request(p,"gymStatus")
  send(p,"ragdollStatus","Progres Gym sedang dimuat atau disimpan. Pilih format lagi sebentar lagi.")
  return
 end
 queue[p]=nil
 gym.request(p,"gymExit")
 local state=M.ragdoll(formatId,wins)
 club.applyFighter(state.a,id)
 club.gymBoost(state.a,gym.levels(p))
 state.wait=4
 local g={a=p,state=state,one={},two={},clock={time=0,bank=0,pause=0},delta=0}
 playing[p],matches[g]=g,true
 send(p,"ragdoll",state.format,wins+1)
end
bus.OnServerEvent:Connect(function(p,action,key,guard,dir,format,vipSet)
 if action=="leave" then leave(p) return end
 local now=os.clock()
 local limit=limits[p] or {time=now,count=0}
 if now-limit.time>1 then limit.time=now limit.count=0 end
 limit.count+=1 limits[p]=limit
 if limit.count>55 then return end
 if action=="profile" then
  local r=records[p]
  if r and r.ready then send(p,"profile",r.data,r.cloud==true)
  elseif r then r.requested=true end
  return
 end
 if action=="cornerVIP" then
  local status=vipAccess[p]
  if status=="owned" or status=="locked" then send(p,"cornerVIP",status) else checkCornerPass(p) end
  return
 end
 if action=="gymStatus" or action=="gymExit" or action=="gymStart" or action=="gymTrain" then
  if action=="gymStatus" or action=="gymExit" or (not queue[p] and not playing[p]) then gym.request(p,action,key) end
  return
 end
 if action=="find" then join(p,key,guard,dir,format,vipSet) return end
 if action=="ragdoll" then joinRagdoll(p,key,guard) return end
 local g=playing[p]
 if not g or action~="input" then return end
 local input=p==g.a and g.one or g.two
 if type(key)=="string" and M.allows(g.state.format,key) and g.state.wait<=0 then input.key=key end
 input.guard=guard=="low" and "low" or guard==true
 input.dir=(dir==-1 or dir==1 or dir==0) and dir or nil
end)
bus.Parent=game:GetService("ReplicatedStorage")
game:GetService("RunService").Heartbeat:Connect(function(dt)
 for g in pairs(matches) do
  local s=g.state
  local prev=s.impact
  Motion.tick(g.clock,dt,function()
   local old=s.impact
   M.step(s,1/60,g.one.key,g.one.guard,g.one.dir,g.b and g.two or nil)
   g.one.key,g.two.key=nil,nil
   if s.impact and old~=s.impact then return s.impact.pause end
   return nil
  end)
  g.delta+=dt
  if g.delta>=1/30 or prev~=s.impact or s.result then
   g.delta=0
   send(g.a,"frame",M.snap(s,false))
   if g.b then send(g.b,"frame",M.snap(s,true)) end
  end
  if s.result then
   release(g)
   if g.b then
    gym.completeMatch(g.a)
    gym.completeMatch(g.b)
    result(g.a,s.winner==s.a,s.winner==nil)
    result(g.b,s.winner==s.b,s.winner==nil)
   else
    gym.completeMatch(g.a,true,s.winner==s.a)
   end
  end
 end
end)
