-- Exact same pose functions for both the Roblox demo and offline preview.
-- Y up, +Z toward audience. A and B are fictional sparring partners.
local Pose={}
Pose.title={"JAB   /   KEPALA","JAB   /   BLOK","TENDANG   /   BADAN","TENDANG   /   PINGGUL BELAKANG"}
Pose.impact={.80,.80,1.05,1.05}
Pose.hold={.078,.040,.114,.082}
Pose.duration=2.4
local V=Vector3 and Vector3.new or vector.create
local function length(a)
 if Vector3 then return a.Magnitude end
 return vector.magnitude(a)
end
local function dot(a,b)
 if Vector3 then return a:Dot(b) end
 return vector.dot(a,b)
end
local X,Y,Z=V(1,0,0),V(0,1,0),V(0,0,1)
local sin,cos=math.sin,math.cos
local function s(t,a,b)
 local x=math.clamp((t-a)/(b-a),0,1)
 return x*x*(3-2*x)
end
local function envelope(t,a,b,c,d)
 return s(t,a,b)*(1-s(t,c,d))
end
local function unit(a) return a/math.max(length(a),.0001) end
-- Two-segment IK. Project the bend direction onto the plane normal to the limb.
local function bend(start,goal,pole,r1,r2)
 local diff=goal-start
 local len=math.clamp(length(diff),math.abs(r1-r2)+.01,r1+r2-.003)
 local dir=unit(diff)
 local along=(len*len+r1*r1-r2*r2)/(2*len)
 local bendAxis=unit(pole-dir*dot(pole,dir))
 return start+along*dir+math.sqrt(math.max(0,r1*r1-along*along))*bendAxis,start+dir*len
end
local function mix(a,b,t) return a+(b-a)*t end
local ink=0x151D2D
function Pose.sample(id,seconds,draw)
 local stop=Pose.hold[id]
 local t=seconds-Pose.impact[id]
 t-=math.clamp(t,0,stop)
 local jab=id<3
 local kick=not jab
 local rear=id==4
 local block=id==2
 local strike= jab and envelope(t,-.145,0,.055,.31) or 0
 local lift=kick and envelope(t,-.39,-.13,.19,.48) or 0
 local ext=kick and envelope(t,-.165,0,.07,.30) or 0
 local recoil=envelope(t,0,block and .085 or .145,.16,block and .34 or .62)
 local rock=math.sin(math.max(0,t)*13)*math.exp(-math.max(0,t)*4)
 local load=envelope(t,jab and -.27 or -.55,jab and -.16 or -.39,-.145,0)
 local advance=envelope(t,-.38,-.028,.21,.73)
 local guard=block and envelope(t,-.30,-.055,.21,.51) or 0
 local turn=rear and envelope(t,-.79,-.24,.39,1.08) or 0
 local gap=({4.14,4.94,4.06,3.95})[id]
 local function fighter(side)
  local A=side==1
  local r=A and 0 or recoil
  local push=A and 0 or (block and .16 or rear and .84 or kick and .69 or .45)
  local step=push*s(t,.03,.355)
  local move=A and advance or 0
  local power=A and strike or 0
  local k=A and lift or 0
  local e=A and ext or 0
  local counter=A and load or 0
  local base=side*(-gap*.5)
  local bounce=sin(7*t+side)*.036*(1-math.max(power,k,r))
  local duck=(kick and .24 or .10)*r
  local dx=A and (.43*move-.105*counter) or step
  local hip=V(base+dx,2.52+bounce-.14*counter-duck+.074*k,0)
  local spin=A and 0 or turn
  local angle=A and 0 or math.pi*(1-spin)
  local yaw=angle+(A and (.37-.71*power-.51*k) or .29*(1-spin)+.11*r)
  local forward=V(cos(angle),0,sin(angle))
  local right=V(-sin(angle),0,cos(angle))
  local rib=V(-sin(yaw),0,cos(yaw))
  local front=V(cos(yaw),0,sin(yaw))
  local lean=.15+.17*power-.19*k-.14*e-.12*counter
  if not A then
   lean+= (block and -.12 or kick and .46 or -.32)*r + .13*spin+.055*rock
  end
  local up=Y*cos(lean)+forward*sin(lean)
  local torso=hip+up*1.57
  local head=torso+.73*up+forward*(.13-(not A and id==1 and .24*r or 0))
  local skin=A and 0xC37B53 or 0x985238
  local dark=A and 0xA75D41 or 0x86432F
  local team=A and 0xEE3440 or 0x2772E4
  local trim=A and 0x941B2D or 0x1648A5
  local hair=A and 0x201D24 or 0x151725
  local shorts=A and 0x222837 or 0x154190
  local function ball(c,p,rad) draw(c,p,p+.001*Y,rad,rad) end
  local function seg(c,a,b,rad,extra)
   draw(c,a,b,rad,length(b-a)*.5+extra)
  end
  -- Pelvis, waistband, abdominal core and upper torso.
  seg(shorts,hip-.28*right,hip+.28*right,.465,.39)
  seg(skin,hip+.17*up,torso-.36*up,.485,.38)
  seg(trim,hip+.25*up-.25*right,hip+.25*up+.25*right,.225,.27)
  seg(skin,torso-.75*up,torso+.04*up,.576,.36)
  seg(skin,torso-.29*up-.41*rib,torso-.29*up+.41*rib,.51,.43)
  seg(skin,torso,head,.281,.012)
  local nod=lean*.40+.035+(not A and id==1 and -.33*r or 0)
  local hu=Y*cos(nod)+forward*sin(nod)
  local face=forward*cos(nod)-Y*sin(nod)
  seg(skin,head-.14*hu,head+.13*hu,.435,.43)
  seg(skin,head+.057*face-.19*hu,head+.159*face-.345*hu,.302,.202)
  seg(hair,head+.22*hu-.058*face,head+.342*hu-.062*face,.453,.26)
  ball(hair,head-.262*face+.10*hu,.228)
  seg(skin,head+.403*face+.03*hu,head+.49*face-.119*hu,.074,.017)
  seg(0x4C2524,head+.426*face-.236*hu-.115*right,head+.426*face-.236*hu+.115*right,.021,.019)
  for i=-2,2 do
   ball(hair,head+(.48+.036*sin(4*i))*hu+.148*i*right+.188*face,(A and .212 or .15)-.019*math.abs(i))
  end
  local focus=nil
  local target=nil
  for _,i in ipairs({-1,1}) do
   local h=i*right
   ball(skin,head+.421*h-.066*hu,.095)
   local eye=head+.389*face+.188*h
   ball(ink,eye,.044)
   seg(hair,eye+.064*hu-.075*h+.035*face,eye+.108*hu+.079*h-.055*face,.034,.019)
   seg(skin,torso-.445*up+.325*i*rib+.323*front,torso-.215*up+.32*i*rib+.323*front,.303,.18)
   local frontLeg=i==1
   local toeDir=unit(forward+(frontLeg and .02 or -.56)*right)
   local socket=hip+.288*h
   local foot=V(base,0,0)+forward*(i*.78)+h*.36+Y*.215
   if A then
    local timing=frontLeg and envelope(t,-.39,-.16,.43,.68) or envelope(t,-.54,-.28,.31,.68)
    local dist=kick and (frontLeg and .28 or 1.02) or (frontLeg and .45 or .15)
    foot+=X*timing*dist+Y*.092*sin(timing*math.pi)
    if frontLeg then
     foot=mix(foot,hip+V(.84,-1.03,.34),k)
     foot=mix(foot,hip+V(2.59,rear and -.18 or .70,.065),e)
     toeDir=unit(mix(toeDir,V(.92,.44,-.08),e))
    else
     toeDir=unit(toeDir-.6*k*Z)
    end
   else
    local stride=frontLeg and s(t,.175,.46) or s(t,.012,.253)
    if rear then stride=frontLeg and s(t,.04,.30) or s(t,.22,.5) end
    foot+=X*push*stride+Y*(sin(stride*math.pi)*.24+sin(spin*math.pi)*.19)
    if rear then foot+=X*((1-spin)*s(t,.39,1.08)*.25) end
   end
   local pole=forward+.28*h
   if A and frontLeg then pole+=k*(2.3*Y-.08*Z) end
   local knee,ankle=bend(socket,foot,pole,1.36,1.30)
   local hem=mix(socket,knee,.63)
   seg(skin,socket,knee,.319,.16)
   seg(shorts,socket,hem,.4,.31)
   seg(team,mix(socket,knee,.54),mix(socket,knee,.72),.361,.038)
   ball(skin,knee,.242)
   seg(skin,knee,ankle,.2,.113)
   seg(skin,mix(knee,ankle,.17),mix(knee,ankle,.48),.239,.23)
   ball(skin,ankle,.157)
   local toe=ankle+toeDir*.424-Y*.082
   seg(skin,ankle-Y*.05,toe,.15,.107)
   if frontLeg and kick then focus=toe+toeDir*.105 end
   local shoulder=torso+rib*i*.697
   local hand=head+forward*(frontLeg and .968 or .674)+h*.43-Y*(frontLeg and .64 or .49)
   if A then
    if frontLeg then
     hand=mix(hand,V(1.18,5.015,-.075),power)
     hand-=Y*.17*k+X*.21*counter
    else hand+=Y*.13*k end
   else
    hand+=forward*((i==-1 and .187 or -.34)*guard)+Y*(i==-1 and .49 or .64)*guard-h*.26*guard
    if id==1 then hand-=Y*.22 end
    if kick then hand+=Y*(.23-.20*r) end
    if rear then hand+=X*.23*r-Y*.55*r end
   end
   local elbow,fist=bend(shoulder,hand,-Y-forward*.72+.18*h,1.006,1.024)
   ball(skin,shoulder,.305)
   seg(skin,shoulder,elbow,.253,.14)
   ball(dark,elbow,.19)
   seg(skin,elbow,fist,.209,.13)
   seg(0xF3EBDB,mix(elbow,fist,.52),mix(elbow,fist,.76),.231,.044)
   seg(trim,mix(elbow,fist,.64),mix(elbow,fist,.835),.269,.033)
   seg(team,mix(elbow,fist,.91),fist+.047*forward,.334,.327)
   ball(team,fist-.23*h-.083*Y,.157)
   if frontLeg and jab then focus=fist+forward*.326 end
   if not A and block and i==-1 then target=fist+forward*.326 end
  end
  if not A and not block then
   target=rear and (hip-X*.458) or kick and (hip+up*.82-X*.5) or (head-X*.433)
  end
  return focus,target
 end
 local hit=fighter(1)
 local _,goal=fighter(-1)
 return t,hit,goal
end
return Pose