param([ValidateSet('demo','face','roster','home','entry','fight')][string]$Mode='fight')
$ErrorActionPreference="Stop"
Set-Location $PSScriptRoot
$code=""
foreach($mod in "HUD","Shape","Ring","Lab","RakaSkin","Fighter","Ringside","Venue","Club","Stage","Tour","Circuit","Show"){
 $source=Get-Content "$mod.luau" -Encoding UTF8 -Raw
 if($mod -eq 'Fighter'){
  $source=$source.Replace("foot.X","foot.x").Replace("foot.Y","foot.y").Replace("foot.Z","foot.z").Replace("knee.X","knee.x").Replace("knee.Y","knee.y").Replace("knee.Z","knee.z")
  $source=$source.Replace('z:Cross(forward)','vector.cross(z,forward)').Replace('up.Unit','vector.normalize(up)').Replace('y:Cross(','vector.cross(y,').Replace('x:Cross(','vector.cross(x,').Replace('forward:Cross(Y).Unit','vector.normalize(vector.cross(forward,Y))').Replace('x.Magnitude','vector.magnitude(x)').Replace('x=x.Unit','x=vector.normalize(x)').Replace('(a-b).Magnitude','vector.magnitude(a-b)').Replace('(sample[6].a-center).Unit','vector.normalize(sample[6].a-center)').Replace('(sample[1].b-sample[1].a).Unit','vector.normalize(sample[1].b-sample[1].a)').Replace('(sample[j+11].b-sample[j+11].a).Unit','vector.normalize(sample[j+11].b-sample[j+11].a)').Replace('thigh:Lerp(knee,.61)','vector.lerp(thigh,knee,.61)').Replace('elbow:Lerp(hand,t)','vector.lerp(elbow,hand,t)')
 }
 if($mod -eq 'Shape'){$source=$source.Replace('if mesh then return mesh:Clone(),true end','if mesh then local p=mesh:Clone() p.profile=name return p,true end')}
 $code+="`nmodules.$mod=(function()`n"+$source+"`nend)()`n"
}
$code+="`ndo`n"+(Get-Content "Fight.client.luau" -Encoding UTF8 -Raw)+"`nend`n"
$src=(Get-Content capture.template -Encoding UTF8 -Raw).Replace('-- CLIENT',$code)
[IO.File]::WriteAllText((Join-Path $PSScriptRoot 'snapshot.luau'),"local mode='$Mode'`nlocal touchMode=false`n$src",[Text.UTF8Encoding]::new($false))
$bin=if(Test-Path ..\check\luau.exe){"..\check\luau.exe"}else{"luau"}
& $bin snapshot.luau | Set-Content -Encoding UTF8 shot.txt
if($LASTEXITCODE -ne 0){throw 'snapshot failed'}