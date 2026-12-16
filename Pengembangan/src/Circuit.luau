local C=require(script.Parent:WaitForChild("Club"))
local rgb,scale=Color3.fromHex,UDim2.fromScale
local ink,slate,red,white,muted,gold="0E0E14","24252C","E41432","FAF7F2","B7BBC6","FFD060"
local left,right=Enum.TextXAlignment.Left,Enum.TextXAlignment.Right
local function sweep(frame,alpha,beta)
 local fade=Instance.new("UIGradient",frame)
 fade.Transparency=NumberSequence.new(alpha,beta)
 return frame
end
local function field(parent,name,hint,x,y,w,h)
 local input=Instance.new("TextBox",parent)
 input.Name=name
 input.Size=scale(w,h)
 input.Position=scale(x,y)
 input.ClearTextOnFocus=false
 input.TextScaled=true
 input.PlaceholderText=hint
 input.PlaceholderColor3=rgb("A7A9AF")
 input.BackgroundColor3=rgb("26262E")
 input.TextColor3=rgb(white)
 input.BorderSizePixel=0
 input.Font=Enum.Font.GothamBold
 input.Text=""
 Instance.new("UITextSizeConstraint",input).MaxTextSize=18
 return input
end
return function(ui,p,hero,rival,wing,M,stage,api)
 local page,panel,text,button=ui.page,ui.panel,ui.text,ui.button
 local go=api.go
 local menu={angle=0,zoom=0,preview="J",previewTime=0,focus=1}
 local refresh={}
 local invite
 local function heading(parent,title)
  panel(parent,0,0,.012,1,red)
  text(parent,"B E Y O N D   C O M B A T     /     J K T",.061,.04,.89,.042,muted,14,left)
  local t=text(parent,title,.057,.092,.9,.095,white,39,left)
  t.Font=Enum.Font.GothamBlack
  return t
 end
 local function pageBox(name,caption,width)
  local root=page(name)
  sweep(panel(root,0,0,.82,1,"08090F"),0,1)
  local box=panel(root,.044,.052,width or .441,.894,ink,.036)
  box.Name="Panel"
  heading(box,caption)
  return box
 end
 local function back(box,id)
  local b=button(box,id,"‹   KEMBALI",.06,.866,.88,.091)
  b.Activated:Connect(api.home)
  return b
 end
 local function nav(parent,id,caption,x,y,w,h,action,primary)
  local b=button(parent,id,caption,x,y,w,h,primary)
  b.Activated:Connect(action)
  return b
 end
 -- Reference, 16:9: home action (.03,.50,.38,.095), portrait on right 58%.
 -- Roster grid (.024,.19,.46,.61), actions at .845, identity at lower right.
 local canvas,bright,edge="090A10","F31334","686973"
 local art={Sport="95922128511087",Cup="124736612538607",World="109933424721505",Settings="134270828332301",Coin="89646213842731",Location="115956759615423",Search="81517476897004"}
 local portraits={"85680587200808","135636760872079","86059320386736","71450564501963","117886073536754","81570256985049"}
 local function portraitAsset(id)
  return id and "rbxassetid://"..id or ""
 end
 local function image(parent,id,x,y,w,h)
  local obj=Instance.new("ImageLabel",parent)
  obj.Name="Artwork"
  obj.BackgroundTransparency=1
  obj.BorderSizePixel=0
  obj.Size=scale(w,h)
  obj.Position=scale(x,y)
  obj.ScaleType=Enum.ScaleType.Fit
  obj.Image=portraitAsset(id)
  return obj
 end
 local function typeface(label)
  label.Font=Enum.Font.Oswald
  label.RichText=true
  label.BorderSizePixel=0
  label.TextScaled=true
  label.TextWrapped=true
  label:FindFirstChildOfClass("UITextSizeConstraint").MinTextSize=9
  return label
 end
 local function bold(s)
  return "<b><i>"..s.."</i></b>"
 end
 local function line(parent,s,x,y,w,h,color,max,align)
  return typeface(text(parent,bold(s),x,y,w,h,color or white,max or 60,align or left))
 end
 local function place(o,x,y,w,h)
  o.Position=scale(x,y)
  o.Size=scale(w,h)
 end
 local function hit(parent,id,x,y,w,h,fn)
  local b=button(parent,id,"",x,y,w,h)
  b.BackgroundTransparency=1
  b.AutoButtonColor=false
  if fn then b.Activated:Connect(fn) end
  return b
 end
 local function flag(parent,x,y,w,h)
  local f=panel(parent,x,y,w,h,"FFFFFF")
  panel(f,0,0,1,.5,red)
  return f
 end
 local function slashes(parent)
  local bar=panel(parent,0,0,1,1,canvas,1)
  bar.Name="Wordmark"
  for i=0,2 do
   local stripe=panel(bar,.015+i*.055,.22,.029,.56,bright)
   stripe.Rotation=25
  end
  line(bar,"BEYOND COMBAT",.205,0,.795,1,white,46)
  return bar
 end
 -- An angled edge is a clipped opacity ramp, keeping the text native.
 local function blade(parent,x,y,w,h,color)
  local base=panel(parent,x,y,w,h,color,1)
  local mid=panel(base,.056,0,.888,1,color)
  local faces={mid}
  for i=0,1 do
   local cut=panel(base,i*.944,0,.056,1,color)
   local grad=Instance.new("UIGradient",cut)
   grad.Rotation=-45
   grad.Transparency=NumberSequence.new({
    NumberSequenceKeypoint.new(0,1-i),NumberSequenceKeypoint.new(.495,1-i),
    NumberSequenceKeypoint.new(.505,i),NumberSequenceKeypoint.new(1,i)})
   table.insert(faces,cut)
  end
  return function(c)
   for _,part in ipairs(faces) do part.BackgroundColor3=rgb(c) end
  end
 end
 local function action(parent,id,label,icon,primary,fn)
  local b=hit(parent,id,0,0,1,1,fn)
  local color=primary and "D9092C" or "101119"
  local rim=primary and (id=="Start" and bright or gold) or edge
  local outline=blade(b,0,0,1,1,rim)
  local fill=blade(b,.005,.025,.99,.95,color)
  if primary then
   local shine=sweep(panel(b,.073,.031,.856,.024,"FFB5A3",.32),0,1)
   shine.Name="EdgeLight"
   local gleam=sweep(panel(b,.07,.707,.86,.25,"720619",.6),1,.2)
   gleam.UIGradient.Rotation=90
  end
  if icon then
   image(b,art[icon],.071,.16,.105,.68)
   panel(b,.198,.234,.002,.532,white,.26)
   line(b,label,.23,.092,.70,.816,white,42)
  else
   line(b,label,.075,.075,id=="Start" and .765 or .85,.85,white,60,Enum.TextXAlignment.Center)
   if id=="Start" then
    for i=0,1 do panel(b,.884,.315+i*.184,.009,.26,white).Rotation=i==0 and -45 or 45 end
   end
  end
  if b.MouseEnter then
   b.MouseEnter:Connect(function() outline(primary and gold or white) fill(primary and bright or slate) end)
   b.MouseLeave:Connect(function() outline(rim) fill(color) end)
  end
  return b
 end
 -- Reveal the portrait and the lower third independently after a selection.
 local function reveal(pic,caption)
  if not pic.MouseEnter then return end
  local tweens=game:GetService("TweenService")
  local timing=TweenInfo.new(.29,Enum.EasingStyle.Quart,Enum.EasingDirection.Out)
  pic.ImageTransparency=.58
  tweens:Create(pic,timing,{ImageTransparency=0}):Play()
  caption.TextTransparency=.75
  tweens:Create(caption,timing,{TextTransparency=0}):Play()
 end
 local function backdrop(root)
  root.ClipsDescendants=true
  root.BackgroundColor3=rgb(canvas)
  root.BackgroundTransparency=0
  local crop=panel(root,0,0,1,1,canvas,1)
  crop.Name="Hero"
  crop.ClipsDescendants=true
  local pic=image(crop,portraits[1],0,0,1,1)
  local function showArt()
   root.BackgroundTransparency=1
   pic.Visible=false
  end
  pic:GetPropertyChangedSignal("IsLoaded"):Connect(showArt)
  showArt()
  local shade=sweep(panel(crop,0,0,.33,1,canvas),0,1)
  local fallback=sweep(panel(root,0,0,.62,1,canvas),.04,1)
  local glow=sweep(panel(root,-.06,.03,.52,.95,"6B1125",.8),0,1)
  glow.Rotation=12
  local ribs=panel(root,.356,-.12,.095,1.27,canvas,1)
  ribs.Rotation=17
  for i=0,4 do
   panel(ribs,i*.18,0,i==0 and .066 or .013,1,i==0 and bright or white,.938+i*.011)
  end
  local shadow=sweep(panel(crop,0,.77,1,.23,canvas),1,.06)
  shadow.UIGradient.Rotation=90
  local function resize(w,h,tall,selection)
   local width=tall and 1 or (selection and .51 or .615)
   local height=tall and (selection and .393 or .478) or 1
   place(crop,1-width,0,width,height)
   local aspect=w*width/(h*height)
   local size=math.max(1,math.min(aspect,1.17))
   place(pic,.5-size/aspect*.5,0,size/aspect,size)
   glow.Visible=not tall
   ribs.Visible=not tall
   fallback.Visible=not tall
   place(shade,0,0,tall and .18 or selection and .115 or .335,1)
   place(shadow,0,tall and .68 or .72,1,tall and .32 or .28)
  end
  return pic,resize
 end
 local home=page("home")
 local portrait,fitHome=backdrop(home)
 local brand=slashes(home)
 local profile=panel(home,0,0,1,1,canvas,.18)
 profile.Name="Profile"
 image(profile,art.Coin,.035,.20,.21,.60)
 local coins=line(profile,"",.27,.055,.35,.86,white,37)
 panel(profile,.646,.22,.009,.56,white,.45)
 local options=hit(profile,"Settings",.67,0,.33,1,function() go("settings") end)
 image(options,art.Settings,.145,.18,.71,.64)
 local location=hit(home,"Venue",0,0,1,1,function() go("arena") end)
 local pin=image(location,art.Location,.005,.242,.072,.516)
 pin.ImageColor3=rgb(gold)
 local city=line(location,"",.099,.11,.901,.78,gold,34)
 local headline=panel(home,0,0,1,1,canvas,1)
 local firstWord=line(headline,"MALAM",0,0,.94,.546,white,185)
 local lastWord=line(headline,"TANDING",0,.456,1,.544,bright,185)
 local play=action(home,"Start","TANDING SEKARANG",nil,true,function() api.lobby("solo") end)
 local main={}
 for i,opt in ipairs({{"Roster","PILIH PETARUNG","Sport","roster"},{"Career","KARIER","Cup","career"},{"Online","ONLINE","World","online"}}) do
  main[i]=action(home,opt[1],opt[2],opt[3],false,function()
   if opt[4]=="online" then api.lobby("online") else go(opt[4]) end
  end)
 end
 local lobby=page("lobby")
 sweep(panel(lobby,0,0,1,1,"090A10",.06),.02,.27)
 local lobbyMark=slashes(lobby)
 local lobbyHeading=line(lobby,"LOBBY PERTARUNGAN",0,0,1,1,white,74)
 local lobbyPrompt=line(lobby,"",0,0,1,1,gold,24)
 local formatCards={}
 local formatColors={"E74B55","E8B65B","43B2C6","A784DB","A1A9B7"}
 for i,format in ipairs(M.formats) do
  local card=hit(lobby,"Format_"..format.id,0,0,1,1,function() api.chooseFormat(format.id) end)
  card.Selectable=true
  local border=blade(card,0,0,1,1,"565967")
  local fill=blade(card,.004,.021,.992,.958,"151722")
  panel(card,.06,.21,.012,.57,formatColors[i])
  line(card,format.name,.105,.105,.826,.44,white,39)
  line(card,format.detail,.105,.565,.826,.275,muted,18)
  if card.MouseEnter then
   local function highlight() border(formatColors[i]) fill("242838") end
   local function unhighlight() border("565967") fill("151722") end
   card.MouseEnter:Connect(highlight)
   card.MouseLeave:Connect(unhighlight)
   card.SelectionGained:Connect(highlight)
   card.SelectionLost:Connect(unhighlight)
  end
  formatCards[i]=card
 end
 local lobbyBack=action(lobby,"LobbyBack","KEMBALI",nil,false,api.lobbyBack)
 refresh.lobby=function()
  local mode=api.lobbyContext()
  local context=mode=="online" and "ONLINE" or mode=="career" and "KARIER" or mode=="ragdoll" and "RAGDOLL" or "SOLO"
  lobbyPrompt.Text=bold(context.."   /   PILIH FORMAT LAGA")
  if mode=="online" and invite then
   lobbyPrompt.Text=bold("TANTANGAN @"..invite.name.."   /   "..M.format(invite.format).name)
  end
 end
 function menu.lobbyStatus(message) lobbyPrompt.Text=message end
 local footer=panel(home,0,0,1,1,canvas,1)
 footer.Name="Footer"
 for i,opt in ipairs({{"Gym","GYM","gym"},{"Practice","DEMO"},{"Outfit","TOKO","shop"},{"More","LAINNYA","more"}}) do
  local b=hit(footer,opt[1],(i-1)*.253,0,.231,1)
  line(b,opt[2],.04,.15,.92,.70,white,29,Enum.TextXAlignment.Center)
  if i<4 then panel(footer,.24+(i-1)*.253,.34,.006,.32,bright).Rotation=18 end
  if opt[3]=="gym" then b.Activated:Connect(function() api.openGym("home") end)
  elseif opt[3] then b.Activated:Connect(function() go(opt[3]) end) else menu.lab=b end
 end
 local tag=hit(home,"Style",0,0,1,1,function() go("style") end)
 blade(tag,0,0,1,1,"393842")
 blade(tag,.004,.014,.992,.972,canvas)
 panel(tag,.061,.19,.012,.62,bright).Rotation=16
 flag(tag,.115,.302,.138,.396)
 local heroName=line(tag,"",.303,.032,.647,.535,white,42)
 local heroInfo=line(tag,"",.305,.557,.64,.35,white,25)
 local tips=line(home,"",.51,.76,.47,.05,gold,24,right)
 local more=pageBox("more","LAINNYA",.4)
 local record=text(more,"",.061,.205,.88,.061,gold,18,left)
 for i,opt in ipairs({{"MyFighter","PETARUNG SAYA","style"},{"Guide","JURUS","guide"},{"Ranking","PERINGKAT","rank"},{"Goals","MISI","missions"},{"ArenaList","GANTI ARENA","arena"}}) do
  nav(more,opt[1],opt[2],.06,.29+.11*(i-1),.88,.091,function() go(opt[3]) end)
 end
 back(more,"MoreBack")
 local settings=pageBox("settings","PENGATURAN",.41)
 for i,pair in ipairs({{"audio","SUARA"},{"shake","GETAR KAMERA"},{"auto","MAJU OTOMATIS"},{"chat","CHAT SAAT LAGA"}}) do
  local key=pair[1]
  local toggle
  local function label() toggle.Text=pair[2].."     /     "..(p[key] and "AKTIF" or "MATI") end
  toggle=nav(settings,key,"",.06,.236+.143*(i-1),.88,.112,function()
   p[key]=not p[key]
   label()
  end)
  label()
 end
 back(settings,"SettingsBack")
 refresh.home=function()
  menu.angle=0
  C.dress(hero,p.id,p)
  stage.venue(p.venue)
  local person=C.people[p.id]
  portrait.Image=portraitAsset(portraits[p.id])
  coins.Text=bold(tostring(p.coins))
  record.Text="LV "..(math.floor(p.xp/150)+1).."     /     "..p.wins.." M   "..p.losses.." K   "..p.draws.." S"
  heroName.Text=bold(person[1])
  heroInfo.Text=bold(person[7].."   /   LV "..(math.floor(p.xp/150)+1).."   /   "..p.wins.." - "..p.losses.." - "..p.draws)
  city.Text=bold(C.venues[p.venue].."    /    JAKARTA")
  tips.Text=bold(menu.message or "")
  menu.message=nil
  reveal(portrait,heroName)
 end

 local roster=page("roster")
 local preview,fitRoster=backdrop(roster)
 local divider=panel(roster,.498,-.08,.006,1.16,bright)
 local mark=slashes(roster)
 local label=line(roster,"PILIH PETARUNG",0,0,1,1,white,83)
 local lookup=panel(roster,0,0,1,1,"1B1D25")
 panel(lookup,0,.962,1,.038,edge)
 image(lookup,art.Search,.035,.22,.155,.56)
 local search=field(lookup,"Search","Cari",.21,0,.76,.94)
 search.BackgroundTransparency=1
 search.TextXAlignment=left
 local grid=panel(roster,0,0,1,1,ink,1)
 grid.Name="Fighters"
 local empty=line(grid,"PETARUNG TIDAK DITEMUKAN",0,.39,1,.18,muted,27,Enum.TextXAlignment.Center)
 local info=panel(roster,0,0,1,1,canvas,.09)
 info.Name="FighterProfile"
 panel(info,0,0,.009,1,bright)
 flag(info,.052,.091,.091,.119)
 local cityLabel=line(info,"",.17,.04,.422,.201,white,30)
 panel(info,.05,.258,.9,.008,gold,.14)
 local full=line(info,"",.05,.279,.9,.377,white,71)
 local styleLabel=line(info,"",.574,.038,.377,.201,gold,29,right)
 local signature=line(info,"",.05,.55,.9,.106,"70DBD2",22)
 local numbers={}
 panel(info,.05,.682,.90,.005,edge,.3)
 for j,key in ipairs({"USIA","TINGGI","JANGKAUAN"}) do
  local x=.05+(j-1)*.306
  if j>1 then panel(info,x-.027,.746,.002,.189,edge,.15) end
  text(info,key,x,.719,.273,.096,muted,14,left)
  numbers[j]=line(info,"",x,.822,.27,.154,white,24)
 end
 local cards={}
 local columns=3
 local columnStep,cardWidth=.341,.318
 local rowStep=1.03/math.ceil((#C.people+1)/columns)
 local cardHeight=rowStep-.03
 local teaser=panel(grid,(#C.people%columns)*columnStep,math.floor(#C.people/columns)*rowStep,cardWidth,cardHeight,"515362")
 teaser.Name="ComingSun"
 local shadow=panel(teaser,.012,.012,.976,.976,"3A344D")
 shadow.ClipsDescendants=true
 local halo=panel(shadow,.5,.42,.65,.9,"676078",.18)
 halo.AnchorPoint=Vector2.new(.5,.5)
 Instance.new("UICorner",halo).CornerRadius=UDim.new(1,0)
 Instance.new("UIAspectRatioConstraint",halo).AspectRatio=1
 local silhouette=panel(shadow,.20,.04,.60,.84,"0C0B13",1)
 Instance.new("UIAspectRatioConstraint",silhouette).AspectRatio=1
 local function contour(x,y,w,h,tilt)
  local piece=panel(silhouette,x,y,w,h,"101019")
  piece.Rotation=tilt or 0
  Instance.new("UICorner",piece).CornerRadius=UDim.new(.44,0)
 end
 contour(.34,.1,.31,.37,-8)
 contour(.39,.36,.2,.29)
 contour(.17,.47,.64,.58,-6)
 contour(.11,.54,.24,.42,17)
 contour(.68,.47,.22,.4,-16)
 contour(.20,.44,.23,.27,-19)
 contour(.66,.31,.23,.28,14)
 local teaserLabel=panel(shadow,0,.73,1,.27,"171421")
 line(teaserLabel,"COMINGSOON",.065,.04,.87,.91,"E8E0F3",30,Enum.TextXAlignment.Center)
 local function filter()
  local query=string.upper(search.Text):match("^%s*(.-)%s*$")
  teaser.Visible=query==""
  local count=0
  for i,f in ipairs(C.people) do
   local card=cards[i]
   local b=card.button
   b.Visible=string.find(f[1].." "..f[2].." "..f[7],query,1,true)~=nil
   if b.Visible then
    b.Position=scale((count%columns)*columnStep,math.floor(count/columns)*rowStep)
    count+=1
   end
   local selected=i==menu.focus
   card.rim.BackgroundColor3=rgb(selected and bright or edge)
   card.strip.BackgroundColor3=rgb(selected and red or "15151D")
   card.tick.Visible=selected
   card.pic.ImageColor3=rgb(selected and "FFFFFF" or "CACAD4")
   card.frame.Visible=selected
  end
  empty.Visible=count==0
 end
 local function pick(i)
  menu.focus=i
  C.dress(hero,i,p)
  local f=C.people[i]
  preview.Image=portraitAsset(portraits[i])
  full.Text=bold(f[1])
  full.Size=scale(.9,f.signature and .267 or .377)
  signature.Visible=f.signature~=nil
  if f.signature then signature.Text=bold(f.signature.."   /   "..f.signatureDetail) end
  cityLabel.Text=bold(f[2])
  styleLabel.Text=bold(f[7].."   /   70 KG")
  numbers[1].Text=bold(f[3].." TH")
  numbers[2].Text=bold(f[4].." CM")
  numbers[3].Text=bold(f[5].." CM")
  reveal(preview,full)
  filter()
 end
 for i,f in ipairs(C.people) do
  local b=hit(grid,"Select"..i,0,0,cardWidth,cardHeight,function() pick(i) end)
  local rim=panel(b,0,0,1,1,edge)
  local mask=panel(b,.012,.012,.976,.976,f.card or canvas)
  mask.ClipsDescendants=true
  local initials=line(mask,f[1]:match("^%S+"),.09,.24,.82,.28,white,32,Enum.TextXAlignment.Center)
  local pic=image(mask,portraits[i],0,0,1,1)
  local function ready() initials.Visible=not pic.IsLoaded end
  pic:GetPropertyChangedSignal("IsLoaded"):Connect(ready)
  ready()
  local fade=sweep(panel(mask,0,.574,1,.245,canvas),1,.12)
  fade.UIGradient.Rotation=90
  local badge=panel(mask,.03,.03,.185,.108,canvas,.17)
  line(badge,string.format("%02d",i),.05,0,.90,.97,white,17,Enum.TextXAlignment.Center)
  local frame=panel(mask,0,0,1,1,canvas,1)
  panel(frame,0,0,1,.01,bright)
  panel(frame,0,0,.01,1,bright)
  panel(frame,.99,0,.01,1,bright)
  local strip=panel(mask,0,.815,1,.185,ink)
  line(strip,f[1]:match("^%S+"),.105,.035,.79,.93,white,33,Enum.TextXAlignment.Center)
  local tick=panel(strip,.823,.14,.145,.72,white,1)
  panel(tick,.157,.422,.126,.42,white).Rotation=-44
  panel(tick,.563,.076,.126,.844,white).Rotation=39
  cards[i]={button=b,rim=rim,strip=strip,tick=tick,pic=pic,frame=frame}
  if b.MouseEnter then
   b.MouseEnter:Connect(function()
    pic.ImageColor3=rgb("FFFFFF")
    if menu.focus~=i then rim.BackgroundColor3=rgb(gold) end
   end)
   b.MouseLeave:Connect(function()
    pic.ImageColor3=rgb(menu.focus==i and "FFFFFF" or "CACAD4")
    rim.BackgroundColor3=rgb(menu.focus==i and bright or edge)
   end)
  end
 end
 search:GetPropertyChangedSignal("Text"):Connect(filter)
 local choose=action(roster,"Choose","KONFIRMASI",nil,true,function()
  p.id=menu.focus
  api.home()
 end)
 local cancel=action(roster,"RosterBack","BATAL",nil,false,api.home)
 refresh.roster=function() search.Text="" pick(p.id) end

 local vip=page("vip")
 local vipPanel=panel(vip,0,0,1,1,"11131D",.04)
 panel(vipPanel,0,0,1,.009,gold)
 line(vipPanel,"GAME PASS",.062,.05,.88,.074,gold,23)
 line(vipPanel,"CORNER VIP",.058,.117,.89,.152,white,60)
 line(vipPanel,"Dua set untuk semua petarung",.064,.277,.88,.075,muted,23)
 local previewKey=C.cornerVIP.order[1]
 local previewCards={}
 local vipStatus=text(vipPanel,"",.064,.613,.875,.096,white,19,left)
 vipStatus.TextWrapped=true
 local function previewVIP(key)
  previewKey=key
  C.dress(hero,p.id,p,nil,key)
  for name,card in pairs(previewCards) do card.BackgroundColor3=rgb(name==key and "53412B" or slate) end
 end
 for i,key in ipairs(C.cornerVIP.order) do
  local kit=C.cornerVIP.sets[key]
  local card=nav(vipPanel,"VIPPreview_"..key,"",.064+(i-1)*.452,.386,.424,.19,function() previewVIP(key) end)
  line(card,kit.name,.08,.126,.84,.36,white,27)
  for j,color in ipairs({kit.gloves,kit.shorts,kit.wrap}) do panel(card,.08+(j-1)*.15,.59,.116,.2,color) end
  previewCards[key]=card
 end
 local vipAction=nav(vipPanel,"VIPAction","",.064,.74,.555,.168,function()
  if p.vipState=="owned" then
   p.vipSet=p.vipSet~=previewKey and previewKey or nil
   if p.vipSet then previewVIP(p.vipSet) else C.dress(hero,p.id,p) end
   menu.updateVIP()
  elseif p.vipState=="error" then
   api.refreshVIP()
  else api.buyVIP() end
 end,true)
 local vipBack=nav(vipPanel,"VIPBack","KEMBALI",.636,.74,.302,.168,function()
  C.dress(hero,p.id,p)
  go("shop")
 end)
 function menu.updateVIP()
  local owned=p.vipState=="owned"
  local available=p.vipState=="locked" and p.vipPrice~=nil
  vipAction.Visible=owned or available or p.vipState=="error"
  if owned then
   vipAction.Text=p.vipSet==previewKey and "LEPAS SET" or "PAKAI SET"
   vipStatus.Text=p.vipSet and "Dipakai: "..C.cornerVIP.sets[p.vipSet].name or "Kedua set tersedia"
  elseif p.vipState=="error" then
   vipAction.Text="CEK ULANG"
   vipStatus.Text="Kepemilikan belum bisa diperiksa."
  elseif p.vipState=="checking" or p.vipLoading then
   vipStatus.Text="Memeriksa Game Pass…"
  elseif available then
   vipAction.Text=p.vipPrompt and "MEMBUKA PEMBELIAN…" or "BELI  /  "..p.vipPrice.." ROBUX"
   vipStatus.Text=p.vipMessage or "Sekali beli untuk membuka kedua set."
  else
   vipStatus.Text="Pratinjau tersedia. Penjualan belum dibuka."
  end
 end
 refresh.vip=function()
  p.vipMessage=nil
  previewVIP(p.vipSet or C.cornerVIP.order[1])
  menu.updateVIP()
  api.refreshVIP()
 end

 local gym=page("gym")
 local gymPanel=panel(gym,0,0,1,1,"131822",.04)
 panel(gymPanel,0,0,1,.008,"5CAEB9")
 line(gymPanel,"BEYOND GYM",.061,.043,.88,.143,white,55)
 local gymClock=line(gymPanel,"",.064,.191,.88,.103,"7BE1D4",38)
 local gymStatus=text(gymPanel,"",.063,.299,.88,.119,muted,18,left)
 gymStatus.TextWrapped=true
 local gymCards={}
 for i,name in ipairs(C.gym.names) do
  local btn=nav(gymPanel,"GymTrain"..i,"",.061+(i-1)*.299,.437,.274,.235,function()
   if menu.gymCanTrain and p.gym.levels[i]<C.gym.maxLevel then api.gymRequest("gymTrain",i) end
  end)
  line(btn,name,.07,.095,.86,.27,white,28,Enum.TextXAlignment.Center)
  line(btn,C.gym.drills[i],.07,.41,.86,.24,muted,18,Enum.TextXAlignment.Center)
  local level=line(btn,"",.07,.708,.86,.22,"7BE1D4",18,Enum.TextXAlignment.Center)
  gymCards[i]={button=btn,level=level}
 end
 local gymMain=nav(gymPanel,"GymStart","MULAI SESI",.061,.761,.266,.166,function()
  if menu.gymLocked then api.gymLobby("online")
  else api.gymRequest(p.gym and p.gym.ready and "gymStart" or "gymStatus") end
 end,true)
 local gymRagdoll=nav(gymPanel,"GymRagdoll","RAGDOLL",.345,.761,.308,.166,function() api.gymLobby("ragdoll") end)
 nav(gymPanel,"GymBack","KEMBALI",.675,.761,.263,.166,api.gymBack)
 local function timeText(seconds)
  return string.format("%02d:%02d",math.floor(seconds/60),seconds%60)
 end
 function menu.gymTick()
  local s=p.gym
  local now=s and (s.now+math.floor(os.clock()-(p.gymClock or 0))) or 0
  local remaining=s and math.max(0,s.endsAt-now) or 0
  local count=s and s.matches or 0
  local ragCount=s and s.ragdollMatches or 0
  local unlocked=count>=C.gym.requiredMatches or ragCount>=C.gym.requiredRagdoll
  local locked=s and s.ready and s.endsAt>0 and remaining==0 and not unlocked
  menu.gymLocked=locked
  local drill=s and s.exercise
  menu.gymExercise=remaining>0 and drill or nil
  menu.gymCanTrain=s and s.ready and remaining>=C.gym.drillSeconds and not s.busy and not drill
  gymClock.Text=remaining>0 and timeText(remaining) or locked and "GYM TERKUNCI" or "SESI 10 MENIT"
  gymStatus.Text=not s and "Memuat data Gym…" or not s.ready and (s.message or "Memuat data Gym…")
   or locked and ("Pilih satu jalur: PvP "..count.."/"..C.gym.requiredMatches.." atau Ragdoll "..ragCount.."/"..C.gym.requiredRagdoll..".")
   or drill and ("Latihan "..C.gym.names[drill].." · "..timeText(math.max(0,s.drillEnds-now)))
   or s.busy and "Menyimpan progres…"
   or (remaining==0 and unlocked and "Target laga tercapai. Sesi baru tersedia.")
   or s.message or (remaining>0 and "Pilih latihan. Set berdurasi 20 detik." or "Waktu tetap berjalan saat kamu keluar dari Gym.")
  gymMain.Visible=s~=nil and not s.busy and remaining==0
  gymMain.Text=locked and "MAIN PvP" or s and s.ready and "MULAI SESI" or "MUAT ULANG"
  gymRagdoll.Visible=s~=nil and s.ready
  gymRagdoll.Text="RAGDOLL LV "..((s and s.ragdollWins or 0)+1)
  for i,card in ipairs(gymCards) do
   local level=s and s.levels[i] or 0
   card.level.Text=bold(string.format("LV %02d / %02d",level,C.gym.maxLevel))
   card.button.BackgroundColor3=rgb(menu.gymExercise==i and "2A5960" or menu.gymCanTrain and level<C.gym.maxLevel and "253743" or slate)
  end
 end
 refresh.gym=function()
  C.dress(hero,p.id,p)
  menu.gymTick()
  api.gymRequest("gymStatus")
 end

 -- Use the actual safe area, including on resize and rotation.
 local function layout()
  local size=home.Parent.AbsoluteSize
  if not size or size.X<=0 or size.Y<=0 then return end
  local w,h=size.X,size.Y
  local tall=w/h<1.12
  local small=not tall and h<560
  if tall then place(vipPanel,.036,.461,.928,.514)
  else place(vipPanel,.041,.081,.447,.831) end
  if tall then place(gymPanel,.036,.47,.928,.502)
  else place(gymPanel,.041,.081,.458,.831) end
  place(lobbyMark,.038,.027,tall and .6 or .28,.058)
  place(lobbyHeading,.043,.095,tall and .91 or .64,.1)
  place(lobbyPrompt,.045,.185,tall and .9 or .59,.052)
  for i,card in ipairs(formatCards) do
   if tall then
    place(card,.045,.258+(i-1)*.116,.91,.103)
   else
    place(card,.043+((i-1)%2)*.304,.258+math.floor((i-1)/2)*.181,.29,.163)
   end
  end
  local lobbyBackHeight=math.max(.087,44/h)
  place(lobbyBack,.043,.968-lobbyBackHeight,tall and .91 or .232,lobbyBackHeight)
  fitHome(w,h,tall,false)
  fitRoster(w,h,tall,true)
  divider.Rotation=tall and 0 or 5
  local gw,gh
  place(firstWord,0,0,.94,.546)
  place(lastWord,0,.456,1,.544)
  if tall then
   place(brand,.025,.012,.51,.05)
   place(profile,.59,.01,.40,.072)
   place(tag,.44,.374,.55,.083)
   place(tips,.03,.32,.94,.043)
   place(location,.042,.392,.39,.069)
   place(headline,.057,.466,.87,.134)
   place(play,.038,.612,.924,.078)
   for i,b in ipairs(main) do place(b,.05,.692+(i-1)*.075,.90,.069) end
   place(footer,.042,.92,.916,.073)
   place(divider,0,.391,1,.004)
   place(mark,.032,.012,.54,.056)
   place(info,.192,.221,.79,.16)
   place(label,.033,.402,.626,.076)
   place(lookup,.689,.407,.277,.074)
   gw,gh=.934,.378
   place(grid,.033,.49,gw,gh)
   place(choose,.03,.89,.61,.085)
   place(cancel,.65,.89,.32,.085)
  else
   place(brand,.031,.012,.277,.062)
   place(profile,small and .762 or .99-math.max(.148,136/w),.009,small and .228 or math.max(.148,136/w),small and .133 or math.max(.077,44/h))
   place(location,.045,small and .081 or .113,.338,small and .12 or math.max(.06,44/h))
   place(headline,.048,small and .192 or .168,.365,small and .153 or .305)
   place(play,.026,small and .355 or .497,.389,small and .127 or .096)
   for i,b in ipairs(main) do
    place(b,.029,(small and .49 or .614)+(i-1)*(small and .128 or .089),.36,small and .12 or math.max(.075,44/h))
   end
   place(footer,.027,small and .872 or .902,.34,small and .128 or .081)
   place(tag,.686,small and .824 or .86,.308,small and .16 or .111)
   place(tips,.48,.75,.49,.051)
   place(divider,.501,-.08,.006,1.16)
   place(mark,.025,.013,.208,.053)
   place(label,.025,.071,.329,.1)
   place(lookup,.361,small and .034 or .078,.112,small and .132 or math.max(.079,47/h))
   gw,gh=.451,small and .626 or .612
   place(grid,.024,.186,gw,gh)
   place(choose,.022,.838,.305,.131)
   place(cancel,.335,.838,.144,.131)
   place(info,.57,small and .61 or .689,.416,small and .372 or .29)
  end
  if not tall and h<370 then
   local touch=math.min(.158,44/h)
   place(profile,.736,.012,.26,touch)
   place(brand,.04,.008,.315,.07)
   place(location,.465,.01,.264,touch)
   place(headline,.042,.084,.423,math.min(.196,.904-5*touch))
   place(firstWord,0,0,.436,1)
   place(lastWord,.448,0,.552,1)
   place(play,.022,1-5*touch-.012,.439,touch)
   for i,b in ipairs(main) do place(b,.025,1-(5-i)*touch-.009+i*.002,.41,touch) end
   place(footer,.023,1-touch,.41,touch)
   place(lookup,.345,.009,.134,touch/.94)
   place(label,.023,.067,.309,.103)
   place(grid,.024,.179,gw,gh)
   place(choose,.02,.828,.302,touch)
   place(cancel,.33,.828,.151,touch)
  end
  columns=not tall and h<370 and 4 or 3
  columnStep=1.023/columns
  cardWidth=columnStep-.023
  rowStep=1.03/math.ceil((#C.people+1)/columns)
  cardHeight=rowStep-.03
  place(teaser,(#C.people%columns)*columnStep,math.floor(#C.people/columns)*rowStep,cardWidth,cardHeight)
  local ratio=w*gw*cardWidth/(h*gh*cardHeight)
  -- Keep eyes in the top third even on extra-wide displays.
  local width=math.clamp(1.39/ratio,1.06,2.08)
  for _,card in ipairs(cards) do
   card.button.Size=scale(cardWidth,cardHeight)
   place(card.pic,.5-width*.5,math.min(0,.40-width*ratio*.285),width,width*ratio)
  end
  filter()
 end
 home.Parent:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
 layout()
 local venue=pageBox("arena","PILIH ARENA",.34)
 local venueButtons={}
 local function chooseVenue(i)
  menu.venue=i
  stage.venue(i)
  for j,b in ipairs(venueButtons) do b.BackgroundColor3=rgb(j==i and red or slate) end
 end
 for i,v in ipairs(C.venues) do
  venueButtons[i]=nav(venue,"Place"..i,v,.06,.231+.114*(i-1),.88,.094,function() chooseVenue(i) end)
 end
 refresh.arena=function() chooseVenue(p.venue) end
 nav(venue,"CancelVenue","BATAL",.06,.85,.29,.105,api.home)
 nav(venue,"PickVenue","PILIH ARENA",.37,.85,.57,.105,function() p.venue=menu.venue api.home() end,true)
 local style=pageBox("style","PETARUNG SAYA",.444)
 local cost=text(style,"",.059,.195,.88,.043,gold,16,left)
 local styleTabs,items,stats={},{},{}
 local gear=panel(style,.061,.365,.874,.448,ink,1)
 gear.Name="Gear"
 local skills=panel(style,.061,.365,.874,.448,ink,1)
 skills.Name="Skills"
 local draft
 local groups={{3,4,5,6,7,8,9},{10,13},{1,2,11,12},{}}
 local function dress()
  C.dress(hero,p.id,draft)
  local values=C.look(p.id,draft)
  for i,opt in ipairs(C.options) do
   local v=values[i]
   local b=items[i]
   local index=table.find(opt[2],v)
   b.Text=opt[1].."   "..(index or "ASLI")..(C.look(p.id,p)[i]==v and "  ✓" or "  ›")
   if type(v)=="string" then b.BackgroundColor3=rgb(v) b.TextStrokeTransparency=.23 end
  end
  for i,b in ipairs(stats) do
   local level=p.level[i]
   b.Text=C.stats[i].."      "..level.." / 5     •     "..(level==5 and "MAKS" or "+"..(60*(level+1)).." KOIN")
  end
  cost.Text=p.coins.." KOIN     /     "..(gear.Visible and "KETUK UNTUK GANTI" or "UPGRADE DUEL SOLO")
 end
 local function tab(i)
  gear.Visible=i~=4 skills.Visible=i==4
  menu.zoom=i==1 and 1 or 0
  for j,b in ipairs(items) do
   local slot=table.find(groups[i],j)
   b.Visible=slot~=nil
   if slot then b.Position=scale(.512*((slot-1)%2),math.floor((slot-1)/2)*.249) end
  end
  for j,b in ipairs(styleTabs) do b.BackgroundColor3=rgb(i==j and red or slate) end
  dress()
 end
 for i,label in ipairs({"WAJAH","TUBUH","PAKAIAN","ATRIBUT"}) do styleTabs[i]=nav(style,"Tab"..i,label,.06+(i-1)*.222,.265,.213,.081,function() tab(i) end) end
 for i,opt in ipairs(C.options) do
  items[i]=nav(gear,"Option"..i,"",.512*((i-1)%2),math.floor((i-1)/2)*.2,.487,.222,function()
   local t=opt[2]
   local x=table.find(t,C.look(p.id,draft)[i]) or 0
   draft.gear[p.id][i]=t[x%#t+1]
   menu.zoom=(i>=3 and i<=9) and 1 or 0
   dress()
  end)
 end
 for i=1,4 do stats[i]=nav(skills,"Up"..i,"",0,(i-1)*.25,1,.213,function()
  if C.up(p,i) then dress() else cost.Text=p.level[i]==5 and "LEVEL MAKSIMAL" or "KOIN KURANG" end
 end) end
 refresh.style=function()
  draft={gear={[p.id]=table.clone(p.gear[p.id] or {})}}
  menu.angle=-.18
  tab(1)
 end
 function menu.save()
  p.gear[p.id]=draft.gear[p.id]
  api.home()
 end
 nav(style,"SpinL","‹",.06,.842,.105,.103,function() menu.angle-=.6 end)
 nav(style,"SpinR","›",.176,.842,.105,.103,function() menu.angle+=.6 end)
 nav(style,"Zoom","ZOOM",.293,.842,.154,.103,function() menu.zoom=1-menu.zoom end)
 nav(style,"CancelStyle","BATAL",.46,.842,.19,.103,api.home)
 nav(style,"Save","SIMPAN",.665,.842,.275,.103,menu.save,true)
 local guide=pageBox("guide","LATIHAN JURUS",.388)
 local desc=text(guide,"",.055,.649,.89,.059,white,18,left)
 local boost
 local previewButtons={}
 local function preview(key)
  menu.preview=key
  menu.previewTime=0
  local m=M.moves[key]
  local lvl=p.skill[key] or 0
  desc.Text="DAYA "..math.floor(m[5]*(1+lvl*.05)+.5).."    /    STAMINA "..m[4].."    /    LV "..lvl
  boost.Text=lvl==5 and "LEVEL MAKSIMAL" or "UPGRADE   "..((lvl+1)*60).." KOIN    /    SALDO "..p.coins
  for k,b in pairs(previewButtons) do b.BackgroundColor3=rgb(k==key and red or slate) end
 end
 for i,k in ipairs(C.keys) do
  previewButtons[k]=nav(guide,"Preview"..k,k.."   "..C.moves[k],.06+.451*((i-1)%2),.212+math.floor((i-1)/2)*.086,.427,.078,function() preview(k) end)
 end
 boost=nav(guide,"UpgradeMove","",.06,.724,.88,.101,function()
  if C.up(p,menu.preview) then preview(menu.preview) elseif (p.skill[menu.preview] or 0)<5 then boost.Text="KOIN KURANG" end
 end)
 refresh.guide=function() preview("J") end
 back(guide,"GuideBack")
 local career=pageBox("career","KARIER",.48)
 local status=text(career,"",.062,.2,.88,.056,gold,17,left)
 local leagues={}
 local offers={}
 local function season(l)
  local tier=C.tier(p)
  menu.league=math.clamp(l,1,tier)
  for i,b in ipairs(leagues) do
   b.Text=C.leagues[i]..(i>tier and "    /    "..((i-1)*3).." PTS" or "")
   b.BackgroundColor3=rgb(i==menu.league and red or slate)
   b.TextColor3=rgb(i>tier and muted or white)
  end
  status.Text=p.points.." PTS    /    "..C.venues[C.route[menu.league]].."    /    "..(tier==5 and "LIGA PUNCAK" or tier*3 .." PTS KE LIGA BARU")
  local n=0
  for j=1,3 do
   repeat n+=1 until (n+p.games)%#C.people+1~=p.id
   local id=(n+p.games)%#C.people+1
   local f=C.people[id]
   offers[j].id=id
   offers[j].btn.Text=f[1].."\n"..f[7].."    /    "..f[6].." MENANG"
  end
 end
 text(career,"LIGA",.06,.285,.32,.05,muted,14,left)
 text(career,"TAWARAN TANDING",.406,.285,.53,.05,muted,14,left)
 for i=1,5 do
  leagues[i]=nav(career,"League"..i,"",.06,.351+(i-1)*.096,.312,.084,function()
   if i<=C.tier(p) then season(i) else status.Text="BUTUH "..((i-1)*3).." POIN KARIER" end
  end)
 end
 for i=1,3 do
  offers[i]={btn=nav(career,"Offer"..i,"",.402,.351+(i-1)*.161,.536,.143,function()
   api.lobby("career",offers[i].id,menu.league)
  end)}
 end
 refresh.career=function() season(C.tier(p)) end
 back(career,"CareerBack")
 local ranks=pageBox("rank","PERINGKAT",.41)
 text(ranks,"SIMULASI LIGA     /     MENANG",.061,.21,.86,.054,gold,16,left)
 local rankRows={}
 local rankStep=math.min(.092,.556/#C.people)
 for i=1,#C.people do rankRows[i]=text(ranks,"",.065,.285+(i-1)*rankStep,.864,rankStep*.84,white,20,left) end
 refresh.rank=function()
  local data={}
  for i,f in ipairs(C.people) do table.insert(data,{id=i,n=i==p.id and p.wins or f[6]}) end
  table.sort(data,function(a,b) return a.n>b.n end)
  for i,r in ipairs(data) do
   rankRows[i].Text=string.format(" %02d      %s       /       %d",i,C.people[r.id][1],r.n)..(r.id==p.id and "    •    KAMU" or "")
   rankRows[i].TextColor3=rgb(r.id==p.id and gold or white)
  end
 end
 back(ranks,"RankBack")
 local function shopPage(isShop)
  local key=isShop and "shop" or "missions"
  local box=pageBox(key,isShop and "TOKO" or "MISI",.45)
  local wallet=text(box,"",.061,.214,.87,.054,gold,17,left)
  local data=isShop and C.goods or C.missions
  local actions={}
  local function redraw()
   C.track(p)
   wallet.Text=p.coins.." KOIN     •     "..p.xp.." XP"..(isShop and "" or "    /    PROGRES SESI")
   for i,entry in ipairs(data) do
    local b=actions[i]
    if isShop then
     local active=C.look(p.id,p)[entry[3]]==entry[4]
     b.Text=active and "DIPAKAI" or p.owned[i] and "PAKAI" or entry[2].." KOIN"
     b.BackgroundColor3=rgb(active and slate or red)
    else
     local progress=p[entry[2]]-p.bases[i]
     local ready=progress >= entry[3]
     b.Text=p.paid[i] and "SELESAI" or ready and "AMBIL +"..entry[4] or progress.." / "..entry[3]
     b.BackgroundColor3=rgb(ready and not p.paid[i] and red or slate)
    end
   end
  end
  for i,entry in ipairs(data) do
   local y=.304+(i-1)*.106
   if isShop then panel(box,.066,y,.048,.08,entry[4]) end
   text(box,(isShop and "" or i<=3 and "HARIAN   /   " or "MINGGUAN   /   ")..entry[1],isShop and .134 or .06,y,.53,.08,white,17,left)
   actions[i]=nav(box,key..i,"",.676,y,.263,.08,function()
    C.track(p)
    if isShop then
     if not p.owned[i] then
      if p.coins<entry[2] then wallet.Text="KOIN KURANG" return end
      p.coins-=entry[2] p.owned[i]=true
     end
     p.gear[p.id][entry[3]]=entry[4]
     C.dress(hero,p.id,p)
    elseif not p.paid[i] and p[entry[2]]-p.bases[i] >= entry[3] then
     p.coins+=entry[4] p.paid[i]=true
    end
    redraw()
   end)
  end
  if isShop then
   nav(box,"GamePassTab","GAME PASS   /   CORNER VIP",.06,.753,.88,.088,function() go("vip") end)
  end
  refresh[key]=redraw
  back(box,key.."Back")
 end
 shopPage(true)
 shopPage(false)
 local online=pageBox("online","DUEL ONLINE",.412)
 local onlineFormat=line(online,"",.06,.187,.88,.044,gold,21)
 local state=text(online,"",.062,.231,.872,.092,white,18,left)
 local code=field(online,"PairCode","4 angka atau @username",.06,.54,.88,.097)
 local function find(value)
  if value~="" and not value:match("^@[%w_]+$") and (#value~=4 or not string.match(value,"^%d+$")) then state.Text="Gunakan 4 angka atau @username." return end
  state.Text="Mencari lawan di server ini…"
  api.find(value)
 end
 nav(online,"Queue","CARI DI SERVER",.06,.369,.88,.114,function() find("") end,true)
 nav(online,"ByCode","DUEL KODE   /   TANTANG",.06,.667,.88,.114,function()
  if code.Text=="" then state.Text="Isi kode atau @username dulu." else find(code.Text) end
 end)
 nav(online,"OnlineBack","BATAL   /   KEMBALI",.06,.866,.88,.091,function() api.leave() api.home() end)
 function menu.invite(name,scene,formatId)
  local format=M.format(formatId)
  invite={name=name,format=format.id}
  if scene=="home" then tips.Text=bold("TANTANGAN @"..name.."   /   "..format.name)
  elseif scene=="lobby" and api.lobbyContext()=="online" then
   lobbyPrompt.Text=bold("TANTANGAN @"..name.."   /   "..format.name)
  elseif scene=="online" and api.format()==format.id then
   state.Text="Tantangan @"..name.."   /   tekan TANTANG" code.Text="@"..name
  end
 end
 refresh.online=function()
  onlineFormat.Text=bold(M.format(api.format()).name)
  state.Text="Pemain satu server   •   Atribut setara"
  if invite and invite.format==api.format() then menu.invite(invite.name,"online",invite.format) end
 end
 function menu.status(str) state.Text=str end
 function menu.refresh(k) if refresh[k] then refresh[k]() end end
 function menu.rotate(dx) menu.angle+=dx*.012 end
 return menu
end
