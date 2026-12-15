param([switch]$Shots,[switch]$Full)
$ErrorActionPreference='Stop'
Push-Location (Join-Path $PSScriptRoot '..\src')
$dest=Join-Path $PWD ("mock-raka-"+[guid]::NewGuid().ToString("N")+".luau")
try{
 $client=Get-Content .\mock.template -Raw -Encoding utf8
 $mock=Get-Content "$PSScriptRoot\mesh.mock" -Raw -Encoding utf8
 $client=$client.Replace('local function require(k) return assert(modules[k]) end',$mock)
 $xml=New-Object System.Xml.XmlDocument
 $xml.Load((Resolve-Path ..\..\BeyondCombat.rbxlx).Path)
 function Read-SavedScript($name){
  $node=$xml.SelectSingleNode("//Item[Properties/string[@name='Name' and text()='$name']]/Properties/*[@name='Source']")
  if(!$node){throw "Missing $name"}
  return $node.InnerText
 }
 $code=""
 foreach($mod in "HUD","Shape","Ring","Lab","RakaSkin","Fighter","Ringside","Venue","Club","Stage","Tour","Circuit","Show"){
  $source=Read-SavedScript $mod
  if($mod -eq 'Fighter'){

  $source=$source.Replace("foot.X","foot.x").Replace("foot.Y","foot.y").Replace("foot.Z","foot.z").Replace("knee.X","knee.x").Replace("knee.Y","knee.y").Replace("knee.Z","knee.z")
  $source=$source.Replace('z:Cross(forward)','vector.cross(z,forward)').Replace('up.Unit','vector.normalize(up)').Replace('y:Cross(','vector.cross(y,').Replace('x:Cross(','vector.cross(x,').Replace('forward:Cross(Y).Unit','vector.normalize(vector.cross(forward,Y))').Replace('x.Magnitude','vector.magnitude(x)').Replace('x=x.Unit','x=vector.normalize(x)').Replace('(a-b).Magnitude','vector.magnitude(a-b)').Replace('(sample[6].a-center).Unit','vector.normalize(sample[6].a-center)').Replace('(sample[1].b-sample[1].a).Unit','vector.normalize(sample[1].b-sample[1].a)').Replace('(sample[j+11].b-sample[j+11].a).Unit','vector.normalize(sample[j+11].b-sample[j+11].a)').Replace('thigh:Lerp(knee,.61)','vector.lerp(thigh,knee,.61)').Replace('elbow:Lerp(hand,t)','vector.lerp(elbow,hand,t)')
  }
  $code+="`nmodules.$mod=(function()`n"+$source+"`nend)()`n"
 }
 $modes=@('false,false','true,false','false,true')
 if($Full){
  $modes=@('false,false')
  $code+="`ndo`n"+(Read-SavedScript 'Fight')+"`nend`n"
  $client=$client.Substring(0,$client.IndexOf('local arena=workspace:WaitForChild("Arena")'))+(Get-Content "$PSScriptRoot\flow.mock" -Raw -Encoding utf8)
  $client=$client.Replace('-- CLIENT',$code)+"`nassert(#meshes==2 and meshes[1].updates>0)`n"
 }else{
  $client=$client.Substring(0,$client.IndexOf('-- CLIENT'))+$code+(Get-Content "$PSScriptRoot\shots.mock" -Raw -Encoding utf8)
 }
 foreach($mode in $modes){
  $save=if($Shots -and $mode -eq 'false,false'){'true'}else{'false'}
  $src="local touchMode,noTexture,saveShots=$mode,$save`n$client"
  [IO.File]::WriteAllText($dest,$src,[Text.UTF8Encoding]::new($false))
  & ..\check\luau.exe $dest | ForEach-Object {
   if($_.StartsWith("SHOT`t")){ $a=$_.Split("`t"); [IO.File]::WriteAllText((Join-Path $PSScriptRoot ($a[1]+'.xyz')),$a[2]) }
   else{$_}
  }
  if($LASTEXITCODE -ne 0){throw 'Raka check failed'}
 }
}finally{
 if(Test-Path -LiteralPath $dest){Remove-Item -LiteralPath $dest}
 Pop-Location
}