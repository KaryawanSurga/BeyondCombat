local C={}
-- Original roster. Athlete data and records are fictional.
C.people={
 {"RAKA PRATAMA","JAKARTA",24,176,178,12,"BOXER","CA8057","17151F",.64,"101522","E81E32"},
 {"BAGAS WIJAYA","BANDUNG",27,178,182,15,"GRAPPLER","AC643D","281B1B",.32,"174ABD","2959DE"},
 {"ELANG TIMUR","KUPANG",25,181,185,14,"KICKER","874731","241D22",.68,"254995","269FC4"},
 {"DANU PUTRA","BALI",28,175,181,19,"BOXER","D99469","C5A378",.24,"F9EFE5","151420"},
 {"BIMA ARSA","MALANG",23,177,179,9,"GRAPPLER","B4744A","331F1C",.15,"146559","F3E9D8"},
 {"NARA SATRIA","MEDAN",26,180,183,17,"KICKER","A36242","15151A",.45,"362268","E49B28"}
}
C.venues={"INDONESIA ARENA","LAPANGAN SORE","ATAP KOTA","GUDANG 08","PANGGUNG EMAS"}
C.leagues={"LOKAL","AMATIR","REGIONAL","NASIONAL","JUARA"}
C.route={2,4,3,1,5}
C.stats={"TENAGA","STAMINA","DAYA TAHAN","LANGKAH"}
C.keys={"J","U","K","I","O","L","H","Y","B"}
C.moves={H="HOOK",Y="UPPERCUT",B="PUKUL BADAN",J="JAB",U="CROSS",K="TENDANG BADAN",I="TENDANG ATAS",O="TENDANG BAWAH",L="TAKEDOWN"}
C.missions={{"Selesaikan satu laga","games",1,60},{"Masukkan 20 serangan","hits",20,90},{"Blok 5 serangan","blocks",5,100},{"Menang dua kali","wins",2,140},{"Cetak KO","knockouts",1,160}}
C.goods={{"SARUNG   /   TITANIUM",100,1,"A4B5CA"},{"CELANA   /   SENJA",150,2,"932145"},{"RAMBUT   /   PLATINA",200,3,"D8D4D3"},{"SARUNG   /   JADE",250,1,"19B997"}}
C.options={
 {"SARUNG",{"E81E32","F3F0E6","F6AB34","185EE6","18191F"}},
 {"CELANA",{"101522","B32241","007F76","FEF4E5","1642AC"}},
 {"RAMBUT",{"151528","33201A","B59460","7B3026","222631"}},
 {"KULIT",{"CA8057","965437","EBAD77","74422E","B67247"}},
 {"POTONGAN",{.16,.32,.48,.64,.79}},
 {"JANGGUT",{0,1,2}},
 {"ALIS",{1,2,3}},
 {"MATA",{"21191A","593D29","557074","276451"}},
 {"RAHANG",{1,2,3}},
 {"POSTUR",{1,2,3}},
 {"BALUT",{"FFF3DE","24232A","A91A32","2359B0"}},
 {"LIS",{"E8D4AA","EEEDE9","24242D","DC2337"}},
 {"OTOT",{1,2,3}}
}
-- Progress is counted within the current UTC day or Monday-based week.
local function period(weekly)
 local day=math.floor(os.time()/86400)
 return weekly and math.floor((day+3)/7) or day
end
function C.track(p)
 for i,entry in ipairs(C.missions) do
  local id=period(i>3)
  if p.periods[i]~=id then
   p.periods[i]=id
   p.bases[i]=p[entry[2]]
   p.paid[i]=false
  end
 end
end
function C.new()
 return {id=1,venue=1,wins=0,losses=0,draws=0,hits=0,knockouts=0,games=0,blocks=0,coins=160,xp=0,points=0,
  bases={},periods={},level={0,0,0,0},gear={},skill={},owned={},paid={},rank={},favourite="J"}
end
function C.look(id,profile)
 local f=C.people[id]
 local look={f[12],f[11],f[9],f[8],f[10],(id-1)%3,id%3+1,"21191A",id%3+1,(id+1)%3+1,"FFF3DE","E8D4AA",2}
 if profile then
  profile.gear[id]=profile.gear[id] or {}
  for k,v in pairs(profile.gear[id]) do look[k]=v end
 end
 return look
end
function C.sanitize(id,gear)
 local o=C.look(id)
 if type(gear)~="table" then return o end
 for i,option in ipairs(C.options) do
  if table.find(option[2],gear[i]) then o[i]=gear[i] end
 end
 for _,goods in ipairs(C.goods) do
  if gear[goods[3]]==goods[4] then o[goods[3]]=goods[4] end
 end
 return o
end
function C.dress(rig,id,profile,remote)
 local o=remote and C.sanitize(id,remote) or C.look(id,profile)
 rig.style(o[1],o[2],o[3],o[5],o[4],o[6],o[7],o[8],o[9],o[10],id,o[11],o[12],o[13])
end
function C.tier(p) return math.min(5,math.floor(p.points/3)+1) end
function C.config(p,s,id,tier)
 local f=s.a
 f.power=1+p.level[1]*.035
 f.recovery=1+p.level[2]*.075
 f.resist=1-p.level[3]*.035
 f.speed=1+p.level[4]*.055
 f.skill=p.skill
 s.tempo=.86+.087*(tier or 2)
 s.b.power=.87+.073*(tier or 2)
 s.tactic=C.people[id][7]
end
function C.reward(p,s,tier)
 C.track(p)
 local won=s.winner==s.a
 local ko=won and s.b.hp==0
 local pay=(won and 96 or 32)+(ko and 24 or 0)+(tier or 0)*12
 local xp=won and 75 or 30
 p.coins+=pay
 p.xp+=xp
 p.games+=1
 p.blocks+=s.a.stats.blocks
 p.hits+=s.a.stats.landed
 if won then
  p.wins+=1
  if ko then p.knockouts+=1 end
  if tier then p.points+=tier>=C.tier(p) and 2 or 1 end
 elseif s.winner then p.losses+=1 else p.draws+=1 end
 return "+"..pay.." KOIN     /     +"..xp.." XP     /     LV "..(1+math.floor(p.xp/150))
end
function C.up(p,key)
 local levels=type(key)=="string" and p.skill or p.level
 local lv=levels[key] or 0
 local price=(lv+1)*60
 if lv>=5 or p.coins<price then return false end
 p.coins-=price
 levels[key]=lv+1
 return true
end
return C