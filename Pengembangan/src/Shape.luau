-- Cross sections along Y. Each row is height, front radius, side radius, forward offset.
-- X points towards the face. Reuse each generated MeshPart on every actor.
local data={
 head={{0,.21,.27,.15},{.06,.35,.35,.10},{.19,.43,.435,.055},{.37,.472,.49,.02},{.48,.465,.5,0},{.56,.47,.487,-.024},{.61,.50,.49,-.006},{.76,.479,.47,-.026},{.91,.38,.385,-.057},{1,.13,.19,-.09}},
 hair={{0,.4,.39,-.05},{.17,.487,.47,-.012},{.46,.5,.5,.006},{.72,.454,.474,.018},{.92,.325,.37,.037},{1,.187,.18,.08}},
 trunk={{0,.33,.29,0},{.14,.365,.326,0},{.32,.395,.35,0},{.55,.432,.426,-.022},{.71,.5,.49,0},{.82,.48,.5,0},{.926,.353,.425,-.017},{1,.221,.216,-.047}},
 bicep={{0,.22,.22,0},{.12,.35,.38,0},{.32,.433,.412,.014},{.52,.5,.47,.044},{.71,.463,.5,0},{.87,.43,.426,0},{1,.24,.22,0}},
 forearm={{0,.31,.31,0},{.13,.337,.34,0},{.37,.399,.404,0},{.66,.5,.49,0},{.80,.483,.5,0},{1,.345,.363,0}},
 thigh={{0,.295,.27,0},{.13,.351,.36,.03},{.36,.44,.432,.033},{.6,.50,.493,0},{.8,.495,.5,0},{1,.336,.322,0}},
 shin={{0,.246,.251,0},{.15,.264,.28,0},{.37,.33,.354,-.03},{.6,.486,.467,-.045},{.73,.5,.5,-.05},{.9,.445,.436,0},{1,.364,.354,0}},
 cloth={{0,.5,.48,0},{.08,.498,.5,0},{.45,.47,.465,0},{.83,.431,.422,0},{1,.368,.366,0}},
 belt={{0,.49,.5,0},{.22,.5,.48,0},{.87,.5,.5,0},{1,.483,.486,0}},
 glove={{0,.315,.365,0},{.23,.421,.425,.026},{.38,.471,.465,.018},{.63,.5,.5,.02},{.85,.432,.455,.041},{.97,.313,.34,.02},{1,.203,.22,0}},
 foot={{0,.48,.45,0},{.19,.5,.5,0},{.38,.447,.475,-.043},{.63,.32,.40,-.112},{.82,.228,.346,-.194},{1,.179,.293,-.211}}
}
local template={}
local keep={}
local Shape={}
function Shape.geometry(rows,add,face)
 local last,first
 local count=16
 for _,row in ipairs(rows) do
  local ids={}
  for i=1,count do
   local a=(i-1)*math.pi*2/count
   ids[i]=add(Vector3.new(row[2]*math.cos(a)+(row[4] or 0),row[1]-.5,row[3]*math.sin(a)))
  end
  if last then
   for i=1,count do
    local j=i%count+1
    face(last[i],ids[i],ids[j])
    face(last[i],ids[j],last[j])
   end
  else first=ids end
  last=ids
 end
 for i=2,count-1 do
  face(first[1],first[i],first[i+1])
  face(last[1],last[i+1],last[i])
 end
end
function Shape.load()
 local service=game:GetService("AssetService")
 for _,name in ipairs({"head","trunk","glove","foot","hair","thigh","shin","cloth"}) do
  local editable=service:CreateEditableMesh()
  if not editable then error("mesh budget: "..name) end
  local normals={}
  Shape.geometry(data[name],function(p)
   local id=editable:AddVertex(p)
   if editable.AddNormal then normals[id]=editable:AddNormal() end
   return id
  end,function(a,b,c)
   local faceId=editable:AddTriangle(a,b,c)
   if normals[a] then editable:SetFaceNormals(faceId,{normals[a],normals[b],normals[c]}) end
  end)
  local p=service:CreateMeshPartAsync(Content.fromObject(editable))
  template[name]=p
  keep[name]=editable
 end
end
function Shape.make(name)
 -- Reuse the same tapered anatomy at limb-specific scales.
 local mesh=template[name] or template[({bicep="thigh",forearm="shin",belt="cloth"})[name]]
 if mesh then return mesh:Clone(),true end
 return Instance.new("Part"),false
end
Shape.profiles=data
return Shape