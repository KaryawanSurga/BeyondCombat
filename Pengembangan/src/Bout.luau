local M = {}
-- windup, recovery, reach, cost, damage
M.moves = {
 J={.14,.24,3.85,9,7}, K={.36,.46,4.85,21,16}, L={.43,.55,3.35,26,9},
 H={.26,.34,3.56,16,13}, Y={.315,.42,3.42,19,16}, B={.19,.28,3.72,12,10}, Q={.10,.37,0,13,0},
 U={.22,.31,3.92,14,12}, I={.49,.54,4.69,29,21}, O={.27,.39,4.32,15,9}, N={.29,.39,3.25,18,14}
}
M.formats = {
 {id="muay", name="MUAY THAI", detail="Pukulan, tendangan, dan serangan lutut (N)", attacks={"J","U","H","Y","B","K","I","O","N"}},
 {id="boxing", name="BOXING", detail="Pukulan ke kepala dan badan", attacks={"J","U","H","Y","B"}},
 {id="kickboxing", name="KICKBOXING", detail="Pukulan dan tendangan", attacks={"J","U","H","Y","B","K","I","O"}},
 {id="strikekick", name="STRIKE KICK", detail="Tendangan atas, badan, dan bawah", attacks={"K","I","O"}},
 {id="mma", name="MMA", detail="Pukulan, tendangan, dan takedown", attacks={"J","U","H","Y","B","K","I","O","L"}},
}
local formats={}
for _,format in ipairs(M.formats) do
 formats[format.id]=format
 format.allowed={Q=true}
 for _,key in ipairs(format.attacks) do format.allowed[key]=true end
end
function M.format(id) return formats[id] or formats.mma end
function M.allows(id,key) return M.format(id).allowed[key]==true end

local function fighter(x,d)
 return {stats={attempts=0,landed=0,damage=0,blocks=0,counters=0,takedowns=0,head=0,body=0,legs=0,rocked=0,best=0,lowEnergy=0,outOfRange=0,cleanDamage=0},head=100,body=100,legs=100,combo=0,chain=0,dazed=0,x=x,d=d,hp=100,energy=100,lock=0,stun=0,guard=false,walk=0,delay=0}
end
function M.new(format)
 return {a=fighter(-3,1),b=fighter(3,-1),format=M.format(format).id,round=1,time=60,ai=.7,ground=0,flash=0,info="",score=0,wait=0}
end
function M.ragdoll(format,wins)
 local s=M.new(format)
 local progression=wins/(wins+12)
 s.ragdollMovement=progression
 s.b.speed=1+.7*progression
 s.tempo=1+1.25*progression
 return s
end
local function reset(f,x)
 f.x=x
 f.action=nil
 f.lock=0
 f.stun=0
 f.walk=0
 f.combo,f.chain,f.dazed=0,0,0
 f.delay=0
 f.guard=false
 f.energy=100
 f.hp=math.min(100,f.hp+15)
end
local function update(f,o,dt,dir,guard,key)
 f.lock=math.max(0,f.lock-dt)
 f.stun=math.max(0,f.stun-dt)
 f.delay=math.max(0,f.delay-dt)
 f.chain=math.max(0,f.chain-dt)
 if f.chain==0 then f.combo=0 end
 f.dazed=math.max(0,f.dazed-dt)
 f.guard=guard and f.lock==0 and f.stun==0
 f.low=f.guard and guard=="low"
 f.walk=0
 if f.delay==0 then f.energy=math.min(100,f.energy+dt*((f.guard and 6 or 17)*(f.recovery or 1)*(.7+.003*f.body))) end
 if f.lock>0 or f.stun>0 then return end
 f.action=nil
 local m=M.moves[key]
 local discount=f.moveDiscount and f.moveDiscount[key] or 0
 local cost=m and m[4]-discount
 if cost and key~="Q" and not f.guard and f.energy<cost then f.stats.lowEnergy+=1 end
 if cost and not f.guard and f.energy>=cost then
  if key~="Q" then f.stats.attempts+=1 end
  f.energy-=cost
  f.delay=.62
  f.action=key
  f.lock=m[1]+m[2]
  f.hit=false
  return
 end
 local step=math.min((o.x-f.x)*f.d-2.6,dir*dt*(f.guard and 2 or 4.4)*(f.speed or 1)*(.6+.004*f.legs))
 f.x=math.clamp(f.x+step*f.d,-8.27,8.27)
 if math.abs(step)>.001 then f.walk=dir end
end
local function impact(s,f,o,kind,amount,blocked)
 local counter=not blocked and o.action~="Q" and o.action~=nil and not o.hit
 local zone=(kind=="KICK" or kind=="BODY" or kind=="TAKEDOWN" or kind=="LUTUT") and "body" or kind=="LOW" and "legs" or "head"
 local damage=math.min(o.hp,blocked and amount or math.floor(amount*(f.power or 1)*(1+(f.skill and f.skill[f.action] or 0)*.05)*(o.resist or 1)+.5))
 local rocked=false
 if not blocked then
  o[zone]=math.max(0,o[zone]-damage*2)
  o.lastZone=zone
  f.stats[zone]+=1
  f.combo+=1
  f.chain=1.25
  o.combo=0
  f.stats.best=math.max(f.stats.best,f.combo)
  rocked=kind~="TAKEDOWN" and kind~="GROUND" and damage<o.hp and (f.combo%3==0 or (damage>=12 and (o[zone]<=40 or counter)))
  if rocked then f.stats.rocked+=1 o.dazed=.68 end
 end
 if kind=="GROUND" then f.stats.attempts+=1 end
 if blocked then
  o.stats.blocks+=1
 else
  f.stats.landed+=1
  f.stats.cleanDamage+=damage
  if counter then f.stats.counters+=1 end
  if kind=="TAKEDOWN" then f.stats.takedowns+=1 end
 end
 f.stats.damage+=damage
 o.hp-=damage
 s.score+=damage*f.d
 s.flash=rocked and .68 or .35
 s.serial=(s.serial or 0)+1
 s.info=rocked and "GOYAH!" or blocked and "BLOK" or counter and "COUNTER" or kind
 s.impact={
  attacker=f, target=o, kind=kind, zone=zone, rocked=rocked, combo=f.combo, damage=damage, blocked=blocked,
  pause=blocked and .04 or .05+math.min(damage,20)*.004+(counter and .03 or 0)
 }
end
local function resolve(s,f,o)
 local m=M.moves[f.action]
 if not m or f.hit or f.lock>m[2] then return end
 f.hit=true
 if f.action=="Q" then return end
 if math.abs(f.x-o.x)>m[3] then f.stats.outOfRange+=1 return end
 if o.action=="Q" and o.lock>=.14 and o.lock<=.422 and f.action~="L" and f.action~="O" then
  s.flash=.23
  s.info="ELAK"
  return
 end
 local grab=f.action=="L"
 local low=f.action=="B" or f.action=="K" or f.action=="O" or f.action=="N"
 local blocked=o.guard and (not not o.low)==low and not grab and o.energy>=6
 if blocked then
  o.energy-=6
  o.delay=.35
 end
 impact(s,f,o,({H="HOOK",Y="UPPERCUT",B="BODY",J="JAB",K="KICK",U="CROSS",I="HIGH",O="LOW",L="TAKEDOWN",N="LUTUT"})[f.action],blocked and 1 or m[5],blocked)
 if grab and o.hp>0 then
  s.ground=2.6
  f.walk=0
  o.walk=0
  s.top=f
  s.press=0
  s.beat=.45
  f.action=nil
  o.action=nil
  f.lock=0
  o.lock=0
  o.guard=false
 elseif not blocked then
  o.stun=o.dazed>0 and .39 or .19
  o.action=nil
  o.lock=0
  o.x=math.clamp(o.x+f.d*.51,-8.27,8.27)
 end
end
local function legalBotMove(format,gap,preferred)
 if format.id=="mma" then return preferred end
 if format.id=="muay" and gap<=M.moves.N[3] and math.random()<.33 then return "N" end
 if format.allowed[preferred] and M.moves[preferred][3]>=gap then return preferred end
 local chosen,count=nil,0
 for _,key in ipairs(format.attacks) do
  if M.moves[key][3]>=gap then
   count+=1
   if math.random(count)==1 then chosen=key end
  end
 end
 return chosen
end
function M.step(s,dt,key,guard,dir,peer)
 if s.result then return end
 local a,b=s.a,s.b
 s.flash=math.max(0,s.flash-dt)
 if s.wait>0 then
  s.wait=math.max(0,s.wait-dt)
  return
 end
 s.time-=dt
 if s.ground>0 then
  s.ground=math.max(0,s.ground-dt)
  s.beat-=dt
  if s.top==a then
   if peer and peer.key=="L" then s.press+=1 if s.press>=3 then s.ground=0 end end
   if s.ground>0 and key=="J" and s.beat<=0 then
    impact(s,a,b,"GROUND",5,false)

    s.beat=.39
    s.flash=.18
   end
  else
   if key=="L" then s.press+=1 end
   if s.press>=3 then s.ground=0
   elseif s.beat<=0 and (not peer or peer.key=="J") then
    impact(s,b,a,"GROUND",peer and 5 or 4,false)

    s.beat=peer and .39 or .7
    s.flash=.18
   end
  end
  if s.ground==0 then
   local mid=math.clamp((a.x+b.x)/2,-5.76,5.76)
   a.x=mid-2.5
   b.x=mid+2.5
   s.ai=.6
  end
 else
  local gap=b.x-a.x
  local format=M.format(s.format)
  s.ai-=dt
  local botKey
  if not peer and s.ai<=0 and b.lock==0 and b.stun==0 and gap<4.6 then
   local r=math.random()
   botKey=gap>3.8 and (r<.5 and "K" or "I") or r<.34 and "J" or r<.53 and "K" or r<.66 and "U" or r<.75 and "I" or r<.84 and "O" or "L"
   if s.tactic=="BOXER" and gap<3.8 and r<.65 then botKey=gap<3.4 and (r<.18 and "H" or r<.31 and "Y" or r<.45 and "B" or "J") or r<.31 and "U" or "J" end
   if s.tactic=="GRAPPLER" and gap<3.3 and r<.45 then botKey="L" end
   if s.tactic=="KICKER" and r<.55 then botKey=r<.3 and "K" or "O" end
   botKey=legalBotMove(format,gap,botKey)
   s.ai=math.random(66,132)/(100*(s.tempo or 1))
   s.cover=math.random()<.53+.22*(s.ragdollMovement or 0)
   s.low=math.random()<.32
  end
  update(a,b,dt,dir or (gap>3.05 and 1 or 0),guard,format.allowed[key] and key or nil)
  if peer then
   update(b,a,dt,peer.dir or (gap>3.05 and 1 or 0),peer.guard,format.allowed[peer.key] and peer.key or nil)
  else
   local direction=gap>3.2 and 1 or 0
   if s.ragdollMovement and s.ragdollMovement>0 and b.energy<20+28*s.ragdollMovement and gap<3.65 and s.ai>.35 then
    direction=-1
   end
   update(b,a,dt,direction,s.cover==true and s.ai<.44 and s.ai>0 and (s.low and "low" or true),botKey)
  end
  resolve(s,a,b)
  resolve(s,b,a)
 end
 if a.hp<=0 or b.hp<=0 then
  s.winner=a.hp<=0 and b or a
  s.result=a.hp<=0 and "KALAH   /   KO" or "MENANG   /   KO"
 elseif s.time<=0 then
  if s.round==3 then
   if s.score~=0 then s.winner=s.score>0 and a or b end
   s.result=s.score==0 and "SERI" or s.score>0 and "MENANG   /   POIN" or "KALAH   /   POIN"
  else
   s.round+=1
   s.time=60
   s.wait=5.4
   s.breakStats={a.energy,b.energy}
   s.ground=0
   s.ai=.75
   s.cover=false
   s.impact=nil
   s.flash=0
   reset(a,-3)
   reset(b,3)
  end
 end
end
-- A frame contains only value data. Never send cyclic fighter references.
local function clone(f,mirror)
 local copy=table.clone(f)
 copy.stats=table.clone(f.stats)
 copy.skill=nil
 copy.moveDiscount=nil
 if mirror then copy.d=-f.d copy.x=-f.x end
 return copy
end
function M.snap(s,mirror)
 local a=mirror and s.b or s.a
 local b=mirror and s.a or s.b
 local e=s.impact
 local victor=s.winner and (s.winner==a and 1 or 2) or 0
 local ending=s.result and (s.a.hp==0 or s.b.hp==0) and "KO" or "POIN"
 return {a=clone(a,mirror),b=clone(b,mirror),format=s.format,round=s.round,time=s.time,wait=s.wait,flash=s.flash,info=s.info,ground=s.ground,press=s.press,
  topIndex=s.top and (s.top==a and 1 or 2),victor=victor,serial=s.serial,fall=s.fall,
  result=s.result and (victor==0 and "SERI" or (victor==1 and "MENANG   /   " or "KALAH   /   ")..ending),
  event=e and {kind=e.kind,zone=e.zone,combo=e.combo,rocked=e.rocked,blocked=e.blocked,damage=e.damage,toA=e.target==a},
  breakStats=s.breakStats and {s.breakStats[mirror and 2 or 1],s.breakStats[mirror and 1 or 2]}}
end
function M.restore(s)
 s.top=s.topIndex and (s.topIndex==1 and s.a or s.b)
 s.winner=s.victor>0 and (s.victor==1 and s.a or s.b) or nil
 local e=s.event
 if e then e.attacker=e.toA and s.b or s.a e.target=e.toA and s.a or s.b s.impact=e end
 return s
end
return M
