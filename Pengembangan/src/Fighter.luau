local RakaSkin=require(script.Parent:WaitForChild("RakaSkin"))
local Shape=require(script.Parent:WaitForChild("Shape"))
local Motion=require(script.Parent:WaitForChild("Motion"))
local moves=require(script.Parent:WaitForChild("Bout")).moves
local cf,rot,v=CFrame.new,CFrame.Angles,Vector3.new
local rgb=Color3.fromHex
local X,Y,Z=v(1,0,0),v(0,1,0),v(0,0,1)
local dark="151521"
local function basis(pos,up,axis)
 local y=up.Unit
 local x=y:Cross(axis)
 if x.Magnitude<.02 then x=y:Cross(X) end
 if x.Magnitude<.02 then x=y:Cross(Y) end
 x=x.Unit
 return CFrame.fromMatrix(pos,x,y,x:Cross(y))
end
local storage=game:GetService("ReplicatedStorage")
local anatomy=storage.FindFirstChild and storage:FindFirstChild("CombatAnatomy")
local facing=rot(0,math.pi/2,0)
local customGear={
 pariz={name="PARIZ",belt="A5BEC4",badge="E7ECED",ink="17272C"},
 celloz={name="CELLOZ",belt="334B44",badge="CED9CC",ink="17332A"},
 kkghe={name="KKGHE",belt="73502A",badge="E9B85A",ink="322317"},
 kkunce={name="KKUNCE",belt="45305C",badge="C8A5E1",ink="2C193D"},
}
local function create(scene,team,skin,side,ref)
 local rig=Instance.new("Model",scene)
 rig.Name=ref and "Wasit" or side==1 and "Raka" or "Bagas"
 local p={}
 local skinParts={}
 local brow=2
 local built=1
 local braids=false
 local variant
 local kit
 local weave,inkMarks={},{}
 local cloth=side==1 and "21212A" or "154DA9"
 local edge=side==1 and "C5102C" or "F7E9CE"
 local shade=side==1 and "C47750" or "AC6842"
 local root=ref and dark or skin
 local hair=side==1 and "211D22" or "17151E"
 local function add(id,x,y,z,c,shape)
  local a,profile=Shape.make(shape)
  a.Name=id
  a.Anchored=true
  a.CanCollide=false
  a.CanTouch=false
  a.CanQuery=false
  a.Massless=true
  a.Material=Enum.Material.SmoothPlastic
  a.Color=rgb(c)
  a.Size=v(x,y,z)
  if not profile and shape~="box" then
   local mesh=Instance.new("SpecialMesh",a)
   mesh.MeshType=Enum.MeshType.Sphere
  end
  a.Parent=rig
  p[id]=a
  if c==skin or c==shade then table.insert(skinParts,a) end
 end
 add("chest",1.018,1.82,1.56,root,"trunk")
 add("neck",.5,.69,.56,skin)
 add("shorts",1.12,.74,1.43,ref and dark or cloth,"belt")
 add("belt",1.135,.214,1.445,ref and dark or side==1 and "151420" or "1C489E","belt")
 add("head",.882,1.05,.873,skin,"head")
 add("jaw",.585,.37,.634,skin)
 add("hair",.97,.44,.906,hair,"hair")
 add("nose",.126,.197,.143,skin)
 add("bridge",.111,.211,.087,skin)
 add("fade",.934,.34,.894,hair,"hair")
 add("beard",.641,.307,.697,hair,"head")
 p.beard.Transparency=1
 add("mouth",.059,.032,.279,"542C28")
 add("shadow",3.49,.016,1.22,"261F2C")
 p.shadow.Transparency=.78
 p.shadow.CastShadow=false
 for j=-3,3 do
  add("lock"..j,side==1 and .422 or .826,side==1 and .259 or .146,side==1 and .191 or .10,hair)
  add("tail"..j,.115,.536,.099,hair)
  p["tail"..j].Transparency=1
 end
 for _,i in ipairs({-1,1}) do
  add("temple"..i,.342,.272,.056,hair)
  p["temple"..i].Transparency=1
  add("shine"..i,.021,.02,.021,"FFFFFA")
  add("ear"..i,.155,.29,.141,skin)
  add("white"..i,.065,.073,.186,"DDCCB6")
  add("eye"..i,.068,.074,.081,"1C161A")
  add("brow"..i,.066,.055,.245,hair,"box")
  add("pec"..i,.296,.49,.692,ref and dark or skin)
  add("shoulder"..i,.607,.633,.588,root)
  add("arm"..i,.527,1,.51,root,"bicep")
  add("elbow"..i,.402,.403,.397,skin)
  add("wrist"..i,.469,1,.437,skin,"forearm")
  add("glove"..i,ref and .377 or .596,ref and .5 or .65,ref and .4 or .57,team,"glove")
  add("thumb"..i,.333,.392,.295,team)
  add("wrap"..i,.446,.23,.445,ref and dark or "FFF3DE","belt")
  add("grip"..i,.521,.259,.52,team,"belt")
  add("seam"..i,.534,.044,.533,ref and dark or "E7DCCF","belt")
  add("thigh"..i,.67,1,.634,ref and dark or skin,"thigh")
  add("legwear"..i,.812,1,.773,ref and dark or cloth,"cloth")
  add("stripe"..i,.828,.065,.796,ref and dark or edge,"belt")
  add("panel"..i,.356,.91,.068,ref and dark or edge,"box")
  add("gold"..i,.055,.91,.075,ref and dark or side==1 and "801729" or "FFB135","box")
  add("knee"..i,.46,.47,.438,ref and dark or skin)
  add("leg"..i,.485,1,.475,ref and dark or skin,"shin")
  add("ankle"..i,.287,.302,.282,ref and dark or skin)
  add("foot"..i,.817,.351,.397,ref and dark or skin,"foot")
  add("shade"..i,.876,.013,.423,"322B31")
  p["shade"..i].Transparency=.66
  p["shade"..i].CastShadow=false
  if not ref then
   for j=1,3 do add("ab"..i..j,.152,.218,.311,shade) end
   for j=1,5 do add("toe"..i..j,.19,.122,.087,skin) end
  end
 end
 local sculpt=anatomy and anatomy:FindFirstChild("AthleteHead") and anatomy:FindFirstChild("AthleteTorso")
 local function fit(id,name)
  local old=p[id]
  local part=anatomy[name]:Clone()
  part.Name=id
  part.Color=old.Color
  part.Skin.Color=old.Color
  part.CanQuery=false
  part.CanTouch=false
  part.Parent=rig
  p[id]=part
  local index=table.find(skinParts,old)
  if index then skinParts[index]=part end
  old:Destroy()
 end
 if sculpt then
  fit("head","AthleteHead")
  if not ref then
   fit("chest","AthleteTorso")
   p.neck.Transparency=1
  end
  for _,key in ipairs({"bridge","nose","jaw","mouth"}) do p[key].Transparency=1 end
  for _,i in ipairs({-1,1}) do
   p["eye"..i].Size=v(.044,.054,.054)
   p["white"..i].Size=v(.056,.052,.163)
   p["shine"..i].Size=v(.011,.011,.011)
   p["brow"..i].Size=v(.046,.027,.218)
   p["ear"..i].Size=v(.139,.238,.117)
   if not ref then
    p["pec"..i].Transparency=1
    for n=1,3 do p["ab"..i..n].Transparency=1 end
   end
  end
 end
 -- Hero and challenger own independent vertex buffers. The extra corner actor never fights.
 local mma
 if not ref and team~="CB8F36" then mma=RakaSkin.new(rig) end
 local fallback=false
 if not ref and not mma then
  for _,i in ipairs({-1,1}) do
   for n=1,4 do
    local name="finger"..i.."_"..n
    add(name,.127,.18,.142,skin)
    p[name].Transparency=1
   end
  end
 end
 local cut=.42
 local function detail(name,x,y,z,color)
  add(name,x,y,z,color,"box")
  local part=p[name]
  part.CastShadow=false
  return part
 end
 local function makeBadge()
  local badge=detail("FighterWaistBadge",.035,.148,.55,"E7ECED")
  local sign=Instance.new("SurfaceGui",badge)
  sign.Face=Enum.NormalId.Right
  sign.CanvasSize=Vector2.new(220,60)
  local brand=Instance.new("TextLabel",sign)
  brand.BackgroundTransparency=1
  brand.Size=UDim2.fromScale(1,1)
  brand.Font=Enum.Font.GothamBlack
  brand.TextScaled=true
  return sign,brand
 end
 local function makeWeave()
  for _,i in ipairs({-1,1}) do
   weave[i]={}
   for row=1,3 do
    weave[i][row]={}
    for _,edge in ipairs({-1,1}) do
     weave[i][row][edge]=detail("ParizWeave"..i.."_"..row.."_"..edge,.026,.016,.193,"214A50")
    end
   end
  end
 end
 local badgeGui,badgeText
 local function style(gloves,shorts,color,height,tone,beard,angle,iris,jaw,build,id,wrap,trim,muscle,design,cornerVIP)
  variant=design
  kit=customGear[variant]
  local pariz=variant=="pariz"
  local cropped=variant=="celloz" or variant=="kkunce"
  if kit and not badgeGui then badgeGui,badgeText=makeBadge() end
  if badgeGui then
   badgeGui.Enabled=kit~=nil
   p.FighterWaistBadge.Transparency=kit and 0 or 1
   if kit then
    p.FighterWaistBadge.Color=rgb(kit.badge)
    badgeText.Text=kit.name
    badgeText.TextColor3=rgb(kit.ink)
   end
  end
  if pariz and not weave[1] then makeWeave() end
  for _,rows in pairs(weave) do
   for _,row in ipairs(rows) do
    for _,part in pairs(row) do part.Transparency=pariz and 0 or 1 end
   end
  end
  if variant=="kkunce" and #inkMarks==0 then
   for i=1,4 do
    inkMarks[i]=detail("KkunceArmMark"..i,.031,.053,.21,"42303A")
   end
  end
  for _,part in ipairs(inkMarks) do part.Transparency=variant=="kkunce" and .16 or 1 end
  braids=id==2 or id==5
  brow=angle or 2
  built=1+((build or 2)-2)*.088
  if sculpt then
   p.chest.Size=v(1.55*built,2.09,1.058*built*(1+.045*((muscle or 2)-2)))
   p.head.Size=v(.761+.025*((jaw or 2)-2),1.01,1.001)
  else p.chest.Size=v(1.018*built,1.82,1.56*built) end
  p.jaw.Size=v(.61,.404,.51+.075*(jaw or 2))
  p.beard.Size=sculpt and v(.768,.216+(beard or 0)*.051,.589+.033*(jaw or 2)) or v(.69,.243+(beard or 0)*.068,.58+.079*(jaw or 2))
  p.beard.Transparency=(beard or 0)>0 and .09 or 1
  p.beard.Color=rgb(color)
  for _,a in ipairs(skinParts) do a.Color=rgb(tone or skin) end
  if sculpt then
   p.head.Skin.Color=rgb(tone or skin)
   p.chest.Skin.Color=rgb(tone or skin)
  end
  for _,i in ipairs({-1,1}) do
   p["temple"..i].Color=rgb(color)
   p["temple"..i].Transparency=beard==2 and .06 or 1
   p["eye"..i].Color=rgb(iris or "231F20")
   p["brow"..i].Color=rgb(color)
   p["arm"..i].Size=v(.55*built,1,.53*built)
   p["shoulder"..i].Size=v(.635*built,.664,.612*built)
   p["pec"..i].Size=v(.354,.515,.704*built)
  end
  p.shorts.Color=rgb(shorts)
  p.belt.Color=rgb(kit and kit.belt or "171821")
  rig.Name="Fighter_"..tostring(id)
  p.fade.Color=rgb(color)
  p.hair.Color=rgb(color)
  cut=height*.76
  p.hair.Size=v(.948,.235+cut*.42,sculpt and .811 or .938)
  if pariz then p.hair.Size=v(.895,.214+cut*.2,sculpt and .775 or .855) end
  if cropped then p.hair.Size=v(.89,.195+cut*.19,sculpt and .785 or .878) end
  if variant=="kkghe" then p.hair.Size=v(.906,.23+cut*.35,sculpt and .744 or .84) end
  p.fade.Size=sculpt and v(.886,(pariz or cropped) and .22 or .308,.783) or v(.934,(pariz or cropped) and .252 or .34,.894)
  for j=-3,3 do
   local lock=p["lock"..j]
   lock.Color=rgb(color)
   lock.Transparency=cropped and 1 or 0
   lock.Size=pariz and v(.49,.064+height*.24,.165) or v(braids and .858 or .47,.076+height*(braids and .19 or .39),braids and .121 or .203)
   if variant=="kkghe" then lock.Size=v(.29,.175+height*.25,.204) end
   p["tail"..j].Color=rgb(color)
   p["tail"..j].Transparency=braids and height>.31 and 0 or 1
  end
  for _,i in ipairs({-1,1}) do
   for _,id in ipairs({"glove","thumb","grip"}) do p[id..i].Color=rgb(gloves) end
   p["legwear"..i].Color=rgb(shorts)
   p["panel"..i].Color=rgb(gloves)
   p["panel"..i].Transparency=pariz and 1 or 0
   p["stripe"..i].Color=rgb(gloves)
   p["gold"..i].Color=rgb(trim or "E8D4AA")
   p["gold"..i].Transparency=pariz and 1 or 0
   local lightGloves=pariz or variant=="kkunce"
   p["glove"..i].Size=lightGloves and v(.552,.594,.52) or v(.596,.65,.57)
   p["thumb"..i].Size=lightGloves and v(.275,.322,.248) or v(.333,.392,.295)
   p["wrap"..i].Color=rgb(wrap or "FFF3DE")
   for n=1,3 do p["ab"..i..n].Size=v(.105+.03*(muscle or 2),.218,.311*built) end
  end
  if mma then
   mma:enable(id==1,p,gloves,shorts,tone,color,wrap,trim,built,muscle,jaw,cornerVIP)
  elseif not ref then
   fallback=id==1
   for _,i in ipairs({-1,1}) do
    if fallback then
     p["glove"..i].Size=v(.49,.48,.42)
     p["thumb"..i].Size=v(.205,.265,.208)
    end
    for n=1,4 do p["finger"..i.."_"..n].Transparency=fallback and 0 or 1 end
   end
  end
 end
 local function link(id,a,b,z,extra)
  local seg=p[id]
  seg.Size=v(seg.Size.X,(a-b).Magnitude+extra,seg.Size.Z)
  seg.CFrame=basis((a+b)/2,a-b,z)
  return seg.CFrame
 end
 -- Fit the same sculpted shell over either gameplay joints or MotionLab landmarks.
 local function pose(s,f,t,shot,sample)
  local pariz=variant=="pariz"
  local ext,load=Motion.attack(moves[f.action],f.lock,f.action)
  local hook=f.action=="H"
  local upper=f.action=="Y"
  local body=f.action=="B"
  local dodge=f.action=="Q" and ext or 0
  local cross=f.action=="U" or upper
  local jab=(f.action=="J" or cross or hook or body) and ext or 0
  local kick=(f.action=="K" or f.action=="I" or f.action=="O") and ext or 0
  local kneeStrike=f.action=="N" and ext or 0
  local grab=f.action=="L" and ext or 0
  local fall=0
  local down=not shot and ((s.ground>0 and s.top~=f) or f.hp==0)
  local top=not shot and s.ground>0 and s.top==f and not down
  local opponent=f==s.a and s.b or s.a
  local x=top and opponent.x-side*.53 or f.x
  local distance=math.abs(f.x-opponent.x)
  local spacing=math.clamp((5.85-distance)*.374,0,1.08)
  if not top and not down and not shot then x-=side*spacing end
  local base=cf(x,0,top and .29 or 0)*rot(0,side==1 and 0 or math.pi,0)
  if shot then base=cf(shot.x,0,shot.z or 0)*rot(0,shot.yaw,0) end
  if down then
   fall=f.hp==0 and (s.fall or 0) or 1
   base=base*cf(1.26*fall,((mma and mma.active) and .81 or .68)*fall,.22*fall)*rot(0,.23*fall,math.pi/2*fall)
  elseif top then
   jab=s.impact and s.impact.kind=="GROUND" and math.clamp(s.flash/.13,0,1) or 0
  end
  local phase=t*5+side
  local portrait=shot and shot.portrait
  local blend=portrait and math.clamp(1-math.max(jab,kick,grab)-.35*load,0,1) or 0
  local marching=shot and shot.march
  local seated=shot and shot.seat
  local stride=marching and math.sin(t*8)*.6 or math.sin(t*11)*f.walk*.32
  local sag=math.max(0,1-f.energy/38)
  local hurt=math.min(1,(f.dazed or 0)*2.6)
  local recoil=math.min(1,f.stun/.19)+hurt*.38
  local bodyHit=f.lastZone=="body" and recoil or 0
  local hip=v(.32*grab+.15*jab-.14*load,2.43+.041*math.sin(phase)-grab*.69-.12*load,0)
  hip+=v(-hurt*.2,-hurt*.36+(marching and .087*math.abs(stride) or 0),.173*hurt*math.sin(phase))
  hip+=v(-.23*dodge,-.25*dodge-(upper and .22*load or 0)-(body and .19*jab or 0),.23*dodge)
  if seated then hip=v(0,1.21,0) end
  if kick>0 then hip+=v(.77*kick,.097*kick,.16*kick) end
  if kneeStrike>0 then hip+=v(.58*kneeStrike,.08*kneeStrike,.06*kneeStrike) end
  if top then hip=v(0,1.63,0) end
  local lean=top and .52 or .161-.31*dodge+jab*.144+grab*.63-kick*.48-.24*load-.42*recoil+.85*bodyHit
  local rest=shot and shot.rest
  if portrait then lean+=blend*(.09-lean) end
  if rest then lean=seated and .34 or .03 end
  if down then lean=.035+.16*math.sin(math.pi*fall) end
  -- Close striking distance with a step and hip drive instead of stretching the arms.
  local athlete=kit~=nil or (mma and mma.active)
  local attackStep=0
  if athlete and not down and not top and not rest and not sample then
   local gap=distance+spacing*2
   local drive=shot and .34 or math.clamp(math.min(gap,5.38)-3.97,.32,1.41)
   local pivot=shot and .43 or math.clamp(math.min(gap,5.56)-4.37,.24,1.19)
   attackStep=drive*jab+pivot*kick
   hip+=v(attackStep,-.10*jab-.08*(1-blend)*(1-kick),0)
   lean+=.061*jab+.08*kick
  end
  local waist=base*cf(hip)
  local torso=waist*rot(0,rest and 0 or -(.45+jab*(cross and -.66 or hook and .51 or .21)-.16*blend)*side,-lean)
  local face=torso*cf(.12,2.28,0)*rot(0,rest and 0 or (-.094+jab*.22+.239*blend)*side,lean*.6+recoil*.43-.075)
  if sample then
   local center=sample[1].c
   local up=(sample[6].a-center).Unit
   local axis=(sample[1].b-sample[1].a).Unit
   waist=basis(center,Y,axis)
   torso=basis(center,up,sample[5].b-sample[5].a)
   face=basis(sample[7].c,sample[7].b-sample[7].a,axis)
  end
  p.shadow.CFrame=cf(waist.Position.X,.038,waist.Position.Z)
  p.chest.CFrame=sculpt and not ref and torso*cf(-.001,1.045,0)*facing or torso*cf(0,.897,0)
  p.neck.CFrame=torso*cf(.04,1.755,0)
  p.shorts.CFrame=waist*cf(0,-.025,0)
  p.belt.CFrame=waist*cf(0,.312,0)
  if kit then p.FighterWaistBadge.CFrame=p.belt.CFrame*cf(.56,.008,0) end
  p.head.CFrame=sculpt and face*cf(.045,.005,0)*facing or face
  p.jaw.CFrame=face*cf(.107,-.298,0)
  p.beard.CFrame=face*cf(.093,-.351,0)*rot(0,0,.09)
  p.hair.CFrame=face*cf(-.027,.24+cut*.195,0)
  if variant=="celloz" then p.hair.CFrame=face*cf(-.051,.338+cut*.11,0) end
  if variant=="kkunce" then p.hair.CFrame=face*cf(.004,.357+cut*.13,0)*rot(0,0,-.09) end
  p.nose.CFrame=face*cf(.48,-.075,0)*rot(0,0,.32)
  p.bridge.CFrame=face*cf(.443,.032,0)*rot(0,0,.18)
  p.fade.CFrame=face*cf(-.074,.287,0)*rot(0,0,.181)
  p.mouth.CFrame=face*cf(.462,-.234,0)
  for j=-3,3 do
   local h=math.abs(j)
   if pariz then
    p["lock"..j].CFrame=face*cf(.094-.024*j,.351+cut*.3-h*h*.008,.086*j)*rot(0,.48-j*.025,.19-j*.035)
   elseif variant=="kkghe" then
    p["lock"..j].CFrame=face*cf(.14+.07*math.cos(j*2),.405+cut*.24-.024*h,.088*j)*rot(0,.26*j,.35*math.sin(j))
   elseif not braids then
    p["lock"..j].CFrame=face*cf(.212-.022*h,.288+cut*.41-h*h*.012+.039*math.cos(j*5),.097*j)*rot(0,-.12*j,.25+.32*math.sin(j))
   else
    p["lock"..j].CFrame=face*cf(-.023,.379+cut*.34-h*h*.018,.099*j)*rot(0,0,.18)
    p["tail"..j].CFrame=face*cf(-.428+.018*h,.12-.031*h,.103*j)*rot(0,0,-.233)
   end
  end
  for _,i in ipairs({-1,1}) do
   p["temple"..i].CFrame=face*cf(.06,-.16,.365*i)*rot(0,0,-.42)
   if sculpt then
    p["shine"..i].CFrame=face*cf(.431,.073,.149*i)
    p["white"..i].CFrame=face*cf(.389,.061,.158*i)*rot(0,-i*.35,0)
    p["eye"..i].CFrame=face*cf(.408,.062,.154*i)
    p["brow"..i].CFrame=face*cf(.432,.128,.173*i)*rot(-i*(.035+brow*.045),-i*.641,0)
    p["ear"..i].CFrame=face*cf(-.055,-.018,.367*i)
   else
   p["shine"..i].CFrame=face*cf(.439,.065,.185*i)
   p["white"..i].CFrame=face*cf(.388,.049,.192*i)*rot(0,-i*.44,0)
   p["eye"..i].CFrame=face*cf(.413,.05,.186*i)
   p["brow"..i].CFrame=face*cf(.398,.12,.199*i)*rot(-i*(.04+brow*.105),-i*.44,0)
   p["ear"..i].CFrame=face*cf(-.084,-.045,.413*i)
   end
   p["pec"..i].CFrame=torso*cf(.381*built,1.293,.315*i*built)
   local k=i==1 and kick or 0
   local foot=v(i*((rest and 1.124 or 1.56)+stride)+k*(f.action=="O" and 3.05 or 2.814),.195+k*(f.action=="I" and 4.35 or f.action=="O" and .96 or 2.89),.34*i)
   if k>0 and not top and not down then
    -- Lead with the hip and fold the leg before the final extension.
    local extension=shot and (shot.portrait and 3.51 or 2.78) or math.min(distance+spacing*2,5.56)-(f.action=="O" and 1.665 or .902)
    foot+=X*((extension-(1.56+(f.action=="O" and 3.05 or 2.814)))*k-1.19*math.sin(k*math.pi))
   end
   local knee=(foot+hip)/2+v(.466+.24*load,.075+.42*k+.68*math.sin(k*math.pi),.17*i)
   if marching then
    foot=v(i*stride,.195+.32*math.max(0,i*math.cos(t*8)),.38*i)
    knee=foot*.5+hip*.5+v(.36,.02,.185*i)
   elseif seated then
    knee=v(1.08,1.23,.54*i)
    foot=v(1,.195,.69*i)
   elseif down then
    foot+=v((.44-i*.94)*fall,.18*fall,.22*i*fall)
    knee+=v((.24-i*.53)*fall,.12*fall,.14*i*fall)
    foot=v(foot.X*(1-fall)-.48*fall,foot.Y,foot.Z)
    knee=v(knee.X*(1-fall)+(.04+.15*i)*fall,knee.Y,knee.Z)
   end
   if top then
    foot=v(-1,.24,.74*i)
    knee=v(.14,.39,.77*i)
   end
   if athlete and not top and not down and not rest and not sample then
    -- The support foot comes under the hips as the striking leg rises.
    local plant=v(.91*i+stride*i+attackStep*.87+(.69*i+.59)*jab,.195,.43*i)
    plant=plant*(1-kick)+v(hip.X-.31,.195,-.37)*kick
    foot=plant*(1-k)+foot*k
    local bend=.36+.13*load+.52*math.sin(k*math.pi)
    knee=hip*.54+foot*.46+v(bend*(1-k),.01+.15*k,.17*i)
   end
   if kneeStrike>0 and not down and not top and not rest then
    if i==1 then
     foot=foot:Lerp(hip+v(.29,-.71,.36),kneeStrike)
     knee=knee:Lerp(hip+v(1.06,.14,.43),kneeStrike)
    else
     foot=foot:Lerp(v(hip.X-.45,.195,-.46),kneeStrike)
     knee=knee:Lerp((hip+foot)/2+v(.25,.02,-.23),kneeStrike)
    end
   end
   local thigh=hip+v(0,0,.31*i)
   local reach=i==(cross and side or -side) and jab or 0
   local guard=f.guard and 1 or 0
   local shoulder=base:PointToObjectSpace((torso*cf(0,1.54,.696*i*built)).Position)
   local hand=hip+v(1.146-.134*i*side+1.56*reach+.51*grab-.25*guard-.33*load,1.81+(f.low and -.52 or .406)*guard-1.01*grab+.264*reach-.59*sag-.36*recoil+.066*math.sin(phase+i),(.51-.36*reach)*i)
   if not shot and not top and not down and reach>0 then
    local limit=math.min(distance+spacing*2,5.38)-(opponent.guard and 1.47 or 1.195)
    hand+=X*(limit-hand.X)*reach
   end
   if hook then hand+=v(-.18*reach,.08*reach,i*(.68*math.sin(math.pi*reach)+.21*load)) end
   if upper then hand+=v(-.17*reach,.06*reach-.57*load-.46*math.sin(reach*math.pi),0) end
   if body then hand-=Y*(.81*reach+.25*load) end
   hand+=v(-.71*hurt,-1.26*hurt,.21*i*hurt)
   if portrait then
    hand=hand*(1-blend)+(hip+v(.736+.043*i,1.407+.089*i+.071*math.sin(phase+i),.65*i))*blend
    knee=knee*(1-blend)+v(.44+i*.45,1.23,.48*i)*blend
    foot=foot*(1-blend)+v(i*.894,.195,.55*i)*blend
   end
   if top then hand=hip+v(1.45,.72-reach*1.35,.47*i) end
   if down then
    local flop=math.sin(fall*math.pi)
    hand=hand*(1-fall)+ (hip+v(-.44+.39*flop,.48+.68*i+.74*flop,1.178*i))*fall
   end
   if rest then
    if not seated and not marching then
     foot=v(.44*i,.195,.57*i)
     knee=v(.165+.215*i,1.245,.475*i)
    end
    hand=hip+v(.29,-.37+.04*math.sin(phase),1.01*i)
    if marching then hand+=v(-i*stride,.12,0) end
    if seated then hand=hip+v(.986,.35,.567*i) end
    if shot.open then hand=hip+v(.86,.64,1.51*i) end
    if shot.lift==i or shot.both then hand=hip+v(.22,3.25,1.1*i) end
   end
   hand+=v(-.4*jab*(1-reach),-.372*jab*(1-reach),.09*i)
   local elbow=(hand+shoulder)/2+v(-.19*(1-reach),-.89*(1-reach),(portrait and .19 or .099)*i)
   if hook then elbow+=v(-.15,.4,.61*i)*reach end
   if upper then elbow+=v(-.08,-.44,0)*reach end
   if rest then elbow=(hand+shoulder)/2+v(.14,0,.13*i) end
   if down then elbow=elbow*(1-fall)+v(-.307,3.197,.998*i)*fall end
   if athlete and not down and not top then
    if rest and not seated and not shot.open and not shot.both and shot.lift~=i then
     hand+=Y*.24
     if marching then hand+=X*(.54*i*stride) end
     elbow=(hand+shoulder)/2+v(-.12,0,.09*i)
    elseif not rest then
     if shot then hand-=X*(attackStep*reach) end
     local arm=hand-shoulder
     local n=vector.magnitude(arm)
     if n>.01 then
      local dir=arm/n
      local hint=v(-.35,-1,.22*i)
      if hook then hint+=v(0,reach*.56,reach*1.42*i) end
      local perpendicular=hint-dir*vector.dot(dir,hint)
      local mag=vector.magnitude(perpendicular)
      local height=math.sqrt(math.max(.015,.855^2-(n*.495)^2))*(1-.58*reach)
      elbow=shoulder+arm*.466+perpendicular*(height/math.max(mag,.01))
     end
    end
   end
   local function world(a) return (base*cf(a)).Position end
   thigh,knee,foot=world(thigh),world(knee),world(foot)
   shoulder,elbow,hand=world(shoulder),world(elbow),world(hand)
   local footCF=base*rot(0,-.28*i,k*.8)
   if sample then
    local j=i==-1 and 18 or 38
    thigh,knee,foot=sample[j+4].a,sample[j+4].b,sample[j+8].b
    shoulder,elbow,hand=sample[j+13].a,sample[j+13].b,sample[j+15].b
    local forward=(sample[j+11].b-sample[j+11].a).Unit
    local z=forward:Cross(Y).Unit
    footCF=CFrame.fromMatrix(v(0,0,0),forward,z:Cross(forward),z)
   end
   if mma and mma.active then mma:limb(i,shoulder,elbow,hand,thigh,knee,foot,footCF) end
   local zAxis=waist.ZVector
   link("thigh"..i,thigh,knee,zAxis,.175)
   local hem=thigh:Lerp(knee,.61)
   local legwear=link("legwear"..i,thigh,hem,zAxis,.239)
   local seamLength=p["legwear"..i].Size.Y
   p["stripe"..i].CFrame=legwear*cf(0,-seamLength*.47,0)
   if pariz then
    for row=1,3 do
     for _,edge in ipairs({-1,1}) do
      local mark=weave[i][row][edge]
      mark.CFrame=legwear*cf(.392-row*.012,seamLength*(-.44+row*.21),edge*.085)*rot(edge*.43,-edge*.30,0)
     end
    end
   end
   for _,name in ipairs({"panel","gold"}) do
    local patch=p[name..i]
    patch.Size=v(patch.Size.X,seamLength*.9,patch.Size.Z)
    patch.CFrame=legwear*cf(name=="panel" and 0 or .165,0,i*.367)
   end
   p["knee"..i].CFrame=cf(knee)
   link("leg"..i,knee,foot,zAxis,.128)
   p["ankle"..i].CFrame=cf(foot)
   local shoe=cf(foot)*footCF.Rotation*cf(.168,-.032,0)
   p["foot"..i].CFrame=shoe
   p["shade"..i].CFrame=cf(shoe.Position.X,.036,shoe.Position.Z)
   p["shade"..i].Transparency=math.clamp(.55+foot.Y*.48,.55,1)
   if not ref then
    for n=1,5 do p["toe"..i..n].CFrame=shoe*cf(.357-.014*n,-.094,i*(n-3)*.073) end
    for n=1,3 do p["ab"..i..n].CFrame=torso*cf(.375-n*.016,1.126-.233*n,.164*i) end
   end
   p["shoulder"..i].CFrame=cf(shoulder)
   p["elbow"..i].CFrame=cf(elbow)
   local arm=link("arm"..i,shoulder,elbow,zAxis,.207)
   if variant=="kkunce" and i==1 then
    local length=p["arm"..i].Size.Y
    for n,part in ipairs(inkMarks) do
     local y=length*(.28-.13*(n-1))
     part.CFrame=arm*cf(.237*built,y,.035*(n%2))*rot(n%2==0 and -.46 or .46,-.12,0)
    end
   end
   local fore=link("wrist"..i,elbow,hand,zAxis,.126)
   local function band(name,t) p[name..i].CFrame=cf(elbow:Lerp(hand,t))*fore.Rotation end
   band("glove",1)
   band("wrap",.529)
   band("grip",.666)
   band("seam",.71)
   p["thumb"..i].CFrame=p["glove"..i].CFrame*cf(.035,.07,-.224*i)
   if fallback then
    for n=1,4 do
     p["finger"..i.."_"..n].CFrame=p["glove"..i].CFrame*cf((n-2.5)*.104,-.187+.012*math.abs(n-2.5),-.096*i)
    end
   end
  end
  if mma and mma.active then mma:pose(waist,torso,face) end
 end
 return {pose=pose,parts=p,style=style,model=rig,container=scene}
end
return create
