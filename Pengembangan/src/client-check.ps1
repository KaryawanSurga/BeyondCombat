$ErrorActionPreference="Stop"
Set-Location $PSScriptRoot
$code=""
foreach($mod in "HUD","Shape","Ring","Lab","RakaSkin","Fighter","Ringside","Venue","Club","Stage","Tour","Circuit","Show"){
 $source=Get-Content "$mod.luau" -Encoding UTF8 -Raw
 if($mod -eq 'Fighter'){
  $source=$source.Replace("foot.X","foot.x").Replace("foot.Y","foot.y").Replace("foot.Z","foot.z").Replace("knee.X","knee.x").Replace("knee.Y","knee.y").Replace("knee.Z","knee.z")
  $source=$source.Replace('z:Cross(forward)','vector.cross(z,forward)').Replace('up.Unit','vector.normalize(up)').Replace('y:Cross(','vector.cross(y,').Replace('x:Cross(','vector.cross(x,').Replace('forward:Cross(Y).Unit','vector.normalize(vector.cross(forward,Y))').Replace('x.Magnitude','vector.magnitude(x)').Replace('x=x.Unit','x=vector.normalize(x)').Replace('(a-b).Magnitude','vector.magnitude(a-b)').Replace('(sample[6].a-center).Unit','vector.normalize(sample[6].a-center)').Replace('(sample[1].b-sample[1].a).Unit','vector.normalize(sample[1].b-sample[1].a)').Replace('(sample[j+11].b-sample[j+11].a).Unit','vector.normalize(sample[j+11].b-sample[j+11].a)').Replace('thigh:Lerp(knee,.61)','vector.lerp(thigh,knee,.61)').Replace('elbow:Lerp(hand,t)','vector.lerp(elbow,hand,t)')
 }
 $code+="`nmodules.$mod=(function()`n"+$source+"`nend)()`n"
}
$code+="`ndo`n"+(Get-Content "Fight.client.luau" -Encoding UTF8 -Raw)+"`nend`n"
$tmp=New-TemporaryFile
$dest="./mock-"+$tmp.Name+".luau"
try {

 $bin=if(Test-Path ..\check\luau.exe){"..\check\luau.exe"}else{"luau"}
 $server=(Get-Content server.template -Encoding UTF8 -Raw).Replace('-- GYM SERVER',(Get-Content GymService.luau -Raw -Encoding utf8)).Replace('-- SERVER',(Get-Content Boot.server.luau -Raw -Encoding utf8))
 [IO.File]::WriteAllText((Join-Path $PSScriptRoot $dest),$server,[Text.UTF8Encoding]::new($false))
 & $bin $dest
 if($LASTEXITCODE -ne 0){throw "server simulation failed"}
 foreach($mode in 'true','false'){
  $src=(Get-Content mock.template -Encoding UTF8 -Raw).Replace('-- CLIENT',$code)
  $meshMock=Get-Content ..\Raka\mesh.mock -Raw -Encoding UTF8
  $src=$src.Replace("local function require(k) return assert(modules[k]) end",$meshMock)
  $src+="`nif not touchMode then assert(#meshes==2 and meshes[1].updates>0 and textureReady,'Raka not rendered') end`n"
  [IO.File]::WriteAllText((Join-Path $PSScriptRoot $dest), "local touchMode=$mode`n$src", [Text.UTF8Encoding]::new($false))
  & $bin $dest
  if($LASTEXITCODE -ne 0){throw "mock client failed"}
 }
} finally {
 Remove-Item -LiteralPath $tmp.FullName
 if(Test-Path -LiteralPath $dest){Remove-Item -LiteralPath $dest}
}
