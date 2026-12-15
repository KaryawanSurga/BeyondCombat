local Motion={}
local function smooth(x)
 x=math.clamp(x,0,1)
 return x*x*(3-2*x)
end
-- Lock counts down. Contact is the first frame at or below the recovery time.
function Motion.attack(move,remaining,key)
 if not move then return 0,0 end
 local wind,recover=move[1],move[2]
 local strike=math.min(.145,wind*.56)
 local hold=key=="J" and .06 or .1
 local untilHit=remaining-recover
 if untilHit>strike then
  return 0,smooth((wind-untilHit)/(wind-strike))
 elseif untilHit>0 then
  local reach=smooth(1-untilHit/strike)
  return reach,1-reach
 end
 return 1-smooth((-untilHit-hold)/(recover-hold)),0
end
-- The match, the clock and the animation share the same stop interval.
function Motion.tick(clock,dt,step)
 local remaining=math.min(dt,.15)
 local frozen=math.min(remaining,clock.pause)
 clock.pause-=frozen
 clock.bank+=remaining-frozen
 while clock.bank>=1/60 do
  clock.bank-=1/60
  clock.time+=1/60
  local pause=step()
  if pause then
   local consumed=math.min(clock.bank,pause)
   clock.pause=pause-consumed
   clock.bank-=consumed
   if clock.pause>0 then break end
  end
 end
end
return Motion
