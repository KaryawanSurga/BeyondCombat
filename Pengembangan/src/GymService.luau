-- The session deadline and progress awards belong to the server.
return function(players,send,rules)
 local records={}
 local revision=0
 local useStore=(game.GameId or 0)>0 and not game:GetService("RunService"):IsStudio()
 local store
 if useStore then
  local ok,value=pcall(function() return game:GetService("DataStoreService"):GetDataStore("BeyondGym1") end)
  if ok then store=value end
 end

 local function normalize(data)
  data=type(data)=="table" and data or {}
  local levels=type(data.levels)=="table" and data.levels or {}
  return {
   endsAt=math.max(0,tonumber(data.endsAt) or 0),
   matches=math.clamp(math.floor(tonumber(data.matches) or 0),0,rules.requiredMatches),
   ragdollMatches=math.clamp(math.floor(tonumber(data.ragdollMatches) or 0),0,rules.requiredRagdoll),
   ragdollWins=math.max(0,math.floor(tonumber(data.ragdollWins) or 0)),
   levels={math.clamp(tonumber(levels[1]) or 0,0,rules.maxLevel),
    math.clamp(tonumber(levels[2]) or 0,0,rules.maxLevel),math.clamp(tonumber(levels[3]) or 0,0,rules.maxLevel)},
   operation=type(data.operation)=="string" and data.operation or nil,
  }
 end
 local function push(p,r,message)
  if records[p]~=r or p.Parent~=players then return end
  local now=os.time()
  local data=r.data
  local drill=r.drill
  send(p,"gym",{
   ready=data~=nil,busy=r.busy or r.loading,now=now,
   endsAt=data and data.endsAt or 0,matches=data and data.matches or 0,
   ragdollMatches=data and data.ragdollMatches or 0,ragdollWins=data and data.ragdollWins or 0,
   levels=data and data.levels or {0,0,0},exercise=drill and drill.index,
   drillEnds=drill and drill.finish,message=message,
  })
 end
 local function load(p)
  local r=records[p] or {key="User_"..p.UserId}
  records[p]=r
  if r.data or r.loading then return r end
  if not useStore then r.data=normalize(nil) return r end
  r.loading=true
  task.spawn(function()
   local ok,data=pcall(function() return store:GetAsync(r.key) end)
   r.loading=false
   if ok then r.data=normalize(data) end
   push(p,r,not ok and "Data Gym belum tersedia. Coba lagi." or nil)
  end)
  return r
 end
 local function update(p,r,edit,finished)
  if r.busy or not r.data then return end
  r.busy=true
  revision+=1
  local operation=(game.JobId or "studio")..":"..revision
  if not useStore then
   edit(r.data)
   r.busy=false
   finished(true)
   return
  end
  push(p,r)
  task.spawn(function()
   local ok,value
   for attempt=1,3 do
    ok,value=pcall(function()
     return store:UpdateAsync(r.key,function(old)
      local state=normalize(old)
      if state.operation~=operation then
       edit(state)
       state.operation=operation
      end
      return state,{p.UserId}
     end)
    end)
    if ok then break end
    if attempt<3 then task.wait(attempt) end
   end
   if ok then r.data=value end
   r.busy=false
   finished(ok)
  end)
 end
 local function blocked(data,now)
  return data.endsAt>0 and now>=data.endsAt and data.matches<rules.requiredMatches and data.ragdollMatches<rules.requiredRagdoll
 end
 local function request(p,action,index)
  local r=load(p)
  if action=="gymExit" then
   r.drill=nil
   return
  end
  local data=r.data
  local now=os.time()
  if action=="gymStatus" or not data or r.busy then push(p,r) return end
  if action=="gymStart" then
   if data.endsAt>now or blocked(data,now) then push(p,r) return end
   update(p,r,function(state)
    if state.endsAt<=now and not blocked(state,now) then
     state.endsAt=now+rules.duration
     state.matches=0
     state.ragdollMatches=0
    end
   end,function(ok) push(p,r,not ok and "Sesi gagal disimpan. Coba lagi." or nil) end)
  elseif action=="gymTrain" then
   if type(index)~="number" or not rules.names[index] or r.drill then return end
   if data.levels[index]>=rules.maxLevel or now+rules.drillSeconds>data.endsAt then push(p,r) return end
   local drill={index=index,session=data.endsAt,finish=now+rules.drillSeconds}
   r.drill=drill
   push(p,r)
   task.delay(rules.drillSeconds,function()
    if records[p]~=r or r.drill~=drill then return end
    r.drill=nil
    update(p,r,function(state)
     if state.endsAt==drill.session and drill.finish<=state.endsAt then
      state.levels[index]=math.min(rules.maxLevel,state.levels[index]+1)
     end
    end,function(ok)
     push(p,r,ok and "Set latihan selesai." or "Latihan gagal disimpan. Coba lagi.")
    end)
   end)
  end
 end
 local function completeMatch(p,isRagdoll,won)
  local r=records[p]
  local finishedAt=os.time()
  if not r or not r.data or (not (isRagdoll and won) and not blocked(r.data,finishedAt)) then return end
  local function award()
   update(p,r,function(state)
    if blocked(state,finishedAt) then
     if isRagdoll then state.ragdollMatches+=1 else state.matches+=1 end
    end
    if isRagdoll and won then state.ragdollWins+=1 end
   end,function(ok) push(p,r,not ok and "Progres laga belum bisa disimpan." or nil) end)
  end
  if r.busy then
   task.spawn(function()
    while r.busy do task.wait(.1) end
    award()
   end)
  else award() end
 end

 if players.PlayerAdded then
  players.PlayerAdded:Connect(load)
  for _,p in ipairs(players:GetPlayers()) do load(p) end
 end
 players.PlayerRemoving:Connect(function(p) records[p]=nil end)
 return {request=request,completeMatch=completeMatch,ragdollWins=function(p)
  local r=records[p]
  return r and not r.busy and r.data and r.data.ragdollWins or nil
 end,levels=function(p)
  local r=records[p]
  return r and r.data and r.data.levels
 end}
end
