-- Raka Pratama. Local weighted deformation over the same landmarks used by Fighter.
-- Bind coordinates: +X forward, +Y up, +Z lateral. Geometry/texture are embedded.
local Skin={}
Skin.__index=Skin
local v=Vector3.new
local zero=v(0,0,0)
local clamp=math.clamp
local cross,length=vector.cross,vector.magnitude
local function unit(d,alt)
 local l=length(d)
 return l>1e-5 and d/l or alt
end
local function payload(prefix,n)
 local lines=table.create(n)
 for i=1,n do lines[i]=require(script.Parent:WaitForChild(prefix..i)) end
 return game:GetService("EncodingService"):Base64Decode(buffer.fromstring(table.concat(lines)))
end
local data,image,attempted
local function geometry()
 if data then return data end
 local buf=payload("RakaGeo",2)
 local u8,i16,u16,f32=buffer.readu8,buffer.readi16,buffer.readu16,buffer.readf32
 local nv,nt=u16(buf,0),u16(buf,2)
 assert(nv==6123 and nt==8360 and buffer.len(buf)==208+nv*22+nt*6,"Invalid Raka geometry")
 local base,pt,uv,groups,rgb,faces={},{},{},{},{},{}
 local nodes=table.create(17)
 local p=4
 for i=1,17 do
  base[i]=v(f32(buf,p),f32(buf,p+4),f32(buf,p+8))
  p+=12
  nodes[i]={}
 end
 local blends,seen,source={},{},{}
 for i=1,nv do
  local q=v(i16(buf,p),i16(buf,p+2),i16(buf,p+4))/30000
  pt[i]=q
  local m=u8(buf,p+10)
  groups[i]=m
  uv[i]=(m>0 and m<=5) and Vector2.new(.5,517/520) or Vector2.new(u16(buf,p+6)/65535,u16(buf,p+8)/65535*512/520)
  rgb[i]=string.format("%02X%02X%02X",u8(buf,p+11),u8(buf,p+12),u8(buf,p+13))
  -- Share positions along UV seams, keeping distinct normal/UV indices on hard edges.
  local key=buffer.readstring(buf,p,6)
  local prior=seen[key]
  if prior then
   source[i]=prior
   p+=22
   continue
  end
  seen[key]=i
  local bone=u8(buf,p+14)+1
  if u8(buf,p+15)==255 then
   table.insert(nodes[bone],i)
  else
   local mix={i}
   for k=p+14,p+20,2 do
    if u8(buf,k+1)>0 then
     table.insert(mix,u8(buf,k)+1)
     table.insert(mix,u8(buf,k+1)/255)
    end
   end
   table.insert(blends,mix)
  end
  p+=22
 end
 for i=1,nt do
  faces[i]={u16(buf,p)+1,u16(buf,p+2)+1,u16(buf,p+4)+1}
  p+=6
 end
 data={source=source,base=base,pt=pt,uv=uv,groups=groups,rgb=rgb,faces=faces,nodes=nodes,blends=blends}
 return data
end
local function texture(service)
 if not attempted then
  attempted=true
  local size=Vector2.new(512,520)
  local pixels=payload("RakaTex",10)
  local img=service:CreateEditableImage({Size=size})
  if img then
   img:WritePixelsBuffer(Vector2.new(0,0),size,pixels)
   image=img
  end
 end
 return image
end
local function create(rig)
 local service=game:GetService("AssetService")
 local mesh=service:CreateEditableMesh()
 if not mesh then return end
 local d=geometry()
 local ok,img=pcall(texture,service)
 if not ok then warn("Raka texture",img) img=nil end
 local ids,normals,uv,colors,cache,materials={},{},{},{},{},{}
 for i,q in ipairs(d.pt) do
  local prior=d.source[i]
  ids[i]=prior and ids[prior] or mesh:AddVertex(q*5.32)
  normals[i]=mesh:AddNormal()
  uv[i]=mesh:AddUV(d.uv[i])
  local g=d.groups[i]
  local base=(img and (g==0 or g>=6)) and "FFFFFF" or d.rgb[i]
  local key=base..g
  if not cache[key] then
   local id=mesh:AddColor(Color3.fromHex(base),1)
   cache[key]=id
   if g~=0 then table.insert(materials,{id,g,base}) end
  end
  colors[i]=cache[key]
 end
 for _,tri in ipairs(d.faces) do
  local a,b,c=tri[1],tri[2],tri[3]
  local face=mesh:AddTriangle(ids[a],ids[b],ids[c])
  mesh:SetFaceNormals(face,{normals[a],normals[b],normals[c]})
  mesh:SetFaceUVs(face,{uv[a],uv[b],uv[c]})
  mesh:SetFaceColors(face,{colors[a],colors[b],colors[c]})
 end
 local part=service:CreateMeshPartAsync(Content.fromObject(mesh))
 part.Name="Raka_MMA"
 part.Anchored=true
 part.CanCollide=false
 part.CanQuery=false
 part.CanTouch=false
 part.Massless=true
 part.CastShadow=true
 part.Material=Enum.Material.SmoothPlastic
 part.Color=Color3.fromHex("FFFFFF")
 if img then part.TextureContent=Content.fromObject(img) end
 part.Transparency=1
 part.Parent=rig
 local frames={}
 for j=1,17 do frames[j]={} end
 return setmetatable({mesh=mesh,part=part,ids=ids,d=d,fr=frames,materials=materials,textured=img~=nil,legs={{},{}},active=false},Skin)
end
function Skin.new(rig)
 local ok,result=pcall(create,rig)
 if ok then return result end
 warn("Raka MMA - procedural fallback",result)
 return nil
end
local function tint(hex,ref)
 local out=""
 for i=1,5,2 do
  local n=tonumber(hex:sub(i,i+1),16)
  local r=tonumber(ref:sub(i,i+1),16)
  out..=string.format("%02X",clamp(math.floor(255*n/r+.5),0,255))
 end
 return out
end
function Skin:enable(active,parts,gloves,shorts,tone,hair,wrap,trim,built,muscle,jaw,cornerVIP)
 if self.active~=active then
  self.active=active
  for name,p in pairs(parts) do
   if name~="shadow" and name:sub(1,5)~="shade" then p.LocalTransparencyModifier=active and 1 or 0 end
  end
  self.part.Transparency=1
 end
 if not active then return end
 self.built=built
 self.depth=1+((muscle or 2)-2)*.048
 self.width=1+((jaw or 2)-2)*.037
 local skin=tone or "CA8057"
 local palette={skin=="CA8057" and "AA5D2D" or skin,gloves,"1C1921",wrap or "FFF3DE",trim or "E8D4AA"}
 if self.textured then
  palette[6]=shorts=="101522" and "FFFFFF" or tint(shorts,"BF2020")
  palette[7]=tint(hair,"17151F")
  palette[8]=tint(skin,"CA8057")
 elseif cornerVIP then
  palette[6]=shorts
 end
 for _,m in ipairs(self.materials) do
  self.mesh:SetColor(m[1],Color3.fromHex(palette[m[2]] or m[3]))
 end
end
function Skin:limb(side,a,b,c,d,e,f,footCF)
 local r=self.legs[side<0 and 1 or 2]
 r.a,r.b,r.c,r.d,r.e,r.f,r.foot=a,b,c,d,e,f,footCF
end
-- Each frame maps a bind-space vertex q to o + X*q.x + Y*q.y + Z*q.z.
local function set(m,p,to,x,y,z)
 m.x,m.y,m.z=x,y,z
 m.o=to-x*p.X-y*p.Y-z*p.Z
end
local function frame(m,p,to,f,x,y,z)
 set(m,p,to,f.XVector*x,f.YVector*y,f.ZVector*z)
end
local function bone(m,p,endp,a,b,lateral,r)
 local d=p-endp
 local y=unit(d,v(0,1,0))
 local x=unit(cross(y,v(0,0,1)),v(1,0,0))
 local z=cross(x,y)
 local dy=a-b
 local up=unit(dy,v(0,1,0))
 local forward=cross(up,lateral)
 if length(forward)<.002 then forward=cross(up,v(1,0,0)) end
 forward=unit(forward,v(0,0,1))
 local X,Y,Z=forward*r,up*(length(dy)/length(d)),cross(forward,up)*r
 set(m,p,a,X*x.X+Y*y.X+Z*z.X,X*x.Y+Y*y.Y+Z*z.Y,X*x.Z+Y*y.Z+Z*z.Z)
end
local function solve(self,waist,torso,head)
 local m,r=self.fr,self.d.base
 local origin=waist.Position
 local scale=5.26
 local w=self.built
 frame(m[1],r[1],zero,waist,scale,scale,scale*w)
 frame(m[2],r[1],zero,torso,scale*self.depth,5.07,scale*w)
 frame(m[3],r[1],zero,torso,scale*self.depth,5.07,scale*w)
 frame(m[4],r[1],zero,torso,scale,5.07,scale)
 frame(m[5],v(.017,.413,0),head.Position-origin,head,5.43,5.43,5.43*self.width)
 for side,h in ipairs(self.legs) do
  local j=side==1 and 6 or 12
  local a,b,c=h.a-origin,h.b-origin,h.c-origin
  local d,e,f=h.d-origin,h.e-origin,h.f-origin
  local axis=waist.ZVector
  local wrist=c-unit(c-b,v(0,1,0))*math.min(.245,length(c-b)*.32)
  bone(m[j],r[j],r[j+1],a,b,axis,5.5*w)
  bone(m[j+1],r[j+1],r[j+2],b,wrist,axis,5.38*w)
  local center=r[j+2]+unit(r[j+2]-r[j+1],v(0,-1,0))*.044
  bone(m[j+2],r[j+2],center,wrist,c,axis,5.83)
  local ankle=f+h.foot.YVector*.070
  bone(m[j+3],r[j+3],r[j+4],d,e,axis,5.07*w)
  bone(m[j+4],r[j+4],r[j+5],e,ankle,axis,5.22)
  frame(m[j+5],r[j+5],ankle,h.foot,5.21,5.21,5.21)
 end
end
function Skin:pose(waist,torso,head)
 solve(self,waist,torso,head)
 local d,m,ids,mesh=self.d,self.fr,self.ids,self.mesh
 local points=d.pt
 for j,group in ipairs(d.nodes) do
  local f=m[j]
  local o,x,y,z=f.o,f.x,f.y,f.z
  for _,i in ipairs(group) do
   local p=points[i]
   mesh:SetPosition(ids[i],o+x*p.X+y*p.Y+z*p.Z)
  end
 end
 for _,mix in ipairs(d.blends) do
  local i=mix[1]
  local p=points[i]
  local a=zero
  for k=2,#mix,2 do
   local f=m[mix[k]]
   a+=(f.o+f.x*p.X+f.y*p.Y+f.z*p.Z)*mix[k+1]
  end
  mesh:SetPosition(ids[i],a)
 end
 self.part.CFrame=CFrame.new(waist.Position)
 self.part.Transparency=0
end
return Skin
