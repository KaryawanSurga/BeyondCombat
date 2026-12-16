local M=require("./Bout")
math.randomseed(42)
local function run(s,n,k,g)
 for i=1,n do M.step(s,1/60,i==1 and k or nil,g,nil) end
end
local s=M.new()
s.ai=999
run(s,32)
run(s,12,"J")
assert(s.b.hp==93)
run(s,20)
run(s,30,"L")
assert(s.top==s.a and s.ground>0)
run(s,30)
run(s,1,"J")
assert(s.b.hp==79)
s=M.new()
s.top=s.b
s.ground=2
s.beat=.5
s.press=0
for i=1,3 do run(s,1,"L") end
assert(s.ground==0 and s.a.hp==100)
s=M.new()
s.ai=999
run(s,3640)
assert(s.round==2 and s.wait>0)
s.round=3
s.time=.001
s.wait=0
s.score=7
run(s,1)
assert(s.result=="MENANG   /   POIN")
local won=0
for j=1,100 do
 s=M.new()
 for i=1,11500 do
  local key=if i%17==0 and j>10 then (if s.ground>0 then (if s.top==s.a then "J" else "L") else ({"J","K","L"})[math.random(3)]) else nil
  M.step(s,1/60,key,i%120<25,nil)
  assert(s.a.x<s.b.x and s.a.energy>=0 and s.b.energy>=0)
  if s.result then break end
 end
 assert(s.result)
 assert(s.score==s.a.stats.damage-s.b.stats.damage)
 for _,f in ipairs({s.a,s.b}) do
  assert(f.stats.landed<=f.stats.attempts)
  assert(f.stats.counters<=f.stats.landed and f.stats.takedowns<=f.stats.landed)
 end
 if s.a.hp>0 and s.b.hp==0 then won+=1 end
end
print("passed 100 bouts, player KOs",won)

local Motion=require("./Motion")
for key,move in pairs(M.moves) do
 local start,wind=Motion.attack(move,move[1]+move[2],key)
 assert(start==0 and wind<.001)
 local _,loaded=Motion.attack(move,move[2]+math.min(.145,.56*move[1]),key)
 assert(loaded>.999)
 assert(Motion.attack(move,move[2],key)==1)
 assert(Motion.attack(move,move[2]-.055,key)==1)
 assert(Motion.attack(move,0,key)<.001)
 local round=M.new(key=="N" and "muay" or nil)
 round.ai=100
 round.a.x=-1.5
 round.b.x=1.5
 local clk={time=0,pause=0,bank=0}
 local function step()
  local previous=round.impact
  M.step(round,1/60,key,false,nil)
  if round.impact~=previous then return round.impact.pause end
  return nil
 end
 for i=1,60 do
  Motion.tick(clk,1/60,step)
  if round.impact then break end
 end
 assert(round.b.hp==100-move[5])
 if key=="Q" then assert(not round.impact and round.a.stats.attempts==0) continue end
 local stamp=round.time
 local lock=round.a.lock
 Motion.tick(clk,.04,step)
 assert(round.time==stamp and round.a.lock==lock and round.b.hp==100-move[5])
 Motion.tick(clk,.12,step)
 assert(round.time<stamp)
end
local function example(hp,guard)
 local r=M.new()
 r.b.hp=hp
 r.ai=.4
 r.cover=guard
 r.a.x=-1.5
 r.b.x=1.5
 run(r,11,"J")
 return r
end
local blocked=example(100,true)
assert(blocked.b.hp==99 and blocked.impact.pause==.04 and blocked.impact.blocked)
assert(blocked.b.stats.blocks==1 and blocked.a.stats.landed==0)
local ko=example(2,false)
assert(ko.result=="MENANG   /   KO" and ko.score==2 and ko.impact.damage==2)
assert(ko.winner==ko.a and ko.a.stats.damage==2)
local miss=M.new()
miss.ai=99
miss.a.x=-9
run(miss,21,"K")
assert(not miss.impact and miss.score==0)
for _,fps in ipairs({15,30,60,120}) do
 local clk={time=0,bank=0,pause=0}
 local count=0
 for i=1,2*fps do
  Motion.tick(clk,1/fps,function()
   count+=1
   if count==7 then return .1 end
   return nil
  end)
 end
 assert(math.abs(count-114)<=1)
end
print("passed impact timing, recovery, pause, block, miss, KO score and 15-120 fps fixed steps")
local C=require("./Club")
local p=C.new()
assert(C.up(p,1) and p.coins==100 and not C.up(p,1))
for n=1,6 do
 local spec=C.look(n,p)
 assert(#spec==13 and #spec==#C.options)
end
for _,key in ipairs(C.keys) do
 for _,g in ipairs({true,"low",false}) do
  local r=M.new(key=="N" and "muay" or nil)
  r.a.x=-1.51 r.b.x=1.51
  local peer={guard=g}
  for i=1,40 do
   M.step(r,1/60,i==1 and key or nil,false,nil,peer)
  end
  local low=key=="O" or key=="K" or key=="B" or key=="N"
  local blocked=(g=="low" and low) or (g==true and not low and key~="L")
  assert(r.impact and (not not r.impact.blocked)==blocked)
  local view=M.restore(M.snap(r,true))
  assert(view.impact.target==view.a and view.b.stats.damage==100-view.a.hp)
  if key=="L" then assert(view.top==view.b) end
 end
end
local z=M.new()
z.ai=999
for i=1,3 do
 z.a.x=-1.5 z.b.x=1.5
 run(z,27,"J")
end
assert(z.b.dazed>0 and z.a.stats.best==3 and z.a.stats.rocked==1)
z.winner=z.a
for i=1,6 do C.reward(p,z,C.tier(p)) end
assert(C.tier(p)==5 and p.wins==6)
print("passed 27 guard and move combinations, limb state, combo, stats, five leagues")
local look=C.look(4,p)
look[1]="19B997"
look[2]="NO_SUCH_KIT"
local valid=C.sanitize(4,look)
assert(valid[1]=="19B997" and valid[2]==C.people[4][11])
print("validated match gear")

for _,key in ipairs({"H","Y","B","J","O","L"}) do
 local s=M.new()
 s.a.x,s.b.x=-1.5,1.5
 for i=1,30 do M.step(s,1/60,i==1 and key or nil,false,0,{key=i==1 and "Q" or nil,dir=0}) end
 assert((s.b.hp==100)==(key~="L" and key~="O"),key)
 assert(s.b.stats.attempts==0)
end
print("dodge windows passed")
