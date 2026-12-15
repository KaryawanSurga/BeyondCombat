# The Roblox place always stays at the original path. Work files never appear in the game folder.
param([switch]$RakaOnly,[switch]$IncludeDrafts)
if($RakaOnly -and $IncludeDrafts){throw 'Pilih satu mode build.'}
$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
$target=Join-Path $root 'BeyondCombat.rbxlx'
# Isolate character patches while the saved Studio client and local WIP differ.
$fullStamp=Join-Path $PSScriptRoot 'last-build.sha256'
$characterStamp=Join-Path $PSScriptRoot 'raka-build.sha256'
$stamp=if($RakaOnly -or $IncludeDrafts){$characterStamp}else{$fullStamp}
if($RakaOnly -and !(Test-Path -LiteralPath $target)){ throw 'Character patch requires the saved place.' }
$rojo=Join-Path $PSScriptRoot 'check\rojo.exe'
if(!(Test-Path -LiteralPath $rojo)){ $rojo=Join-Path $HOME '.rokit\tool-storage\rojo-rbx\rojo\7.7.1\rojo.exe' }
if(!(Test-Path -LiteralPath $rojo) -or !(Test-Path -LiteralPath (Join-Path $PSScriptRoot 'check\luau.exe'))){throw 'Jalankan Pengembangan\Setup.ps1 dulu.'}
if(!(Test-Path -LiteralPath $target)){throw 'Place Studio BeyondCombat.rbxlx wajib ada. Pulihkan file dari Git dulu.'}
$archive=Join-Path $PSScriptRoot 'Arsip'
[void](New-Item -ItemType Directory -Path $archive -Force)
$stage=Join-Path $PSScriptRoot ('temp-'+[guid]::NewGuid().ToString('N'))
$known=(Get-Content -LiteralPath $stamp -Raw).Trim()
$aligned=(Get-Content -LiteralPath $fullStamp -Raw).Trim() -eq (Get-Content -LiteralPath $characterStamp -Raw).Trim()
if(!$aligned -and !$RakaOnly -and !$IncludeDrafts -and (Get-FileHash -LiteralPath $target).Hash -eq (Get-Content -LiteralPath $characterStamp -Raw).Trim()){
 throw 'Place dan source belum selaras. Lihat README.md untuk build pertama dengan -IncludeDrafts atau patch -RakaOnly.'
}
function Confirm-PlaceReady {
 if(Test-Path -LiteralPath "$target.lock"){throw 'Tutup file di Studio sebelum update.'}
 if((Test-Path -LiteralPath $target) -and ((Get-FileHash -LiteralPath $target).Hash -ne $known)){
  throw 'File berubah sejak build terakhir. Periksa dan gabungkan perubahan Studio sebelum memperbarui.'
 }
}
Confirm-PlaceReady
[void](New-Item -ItemType Directory -Path $stage)
Push-Location (Join-Path $PSScriptRoot 'src')
try {
 $test=Join-Path $stage 'preview_test.rbxl'
 $candidate=Join-Path $stage 'BeyondCombat.rbxlx'
 & $rojo build default.project.json -o $test
 if($LASTEXITCODE -ne 0){throw 'Rojo test build failed'}
 foreach($suite in 'test.luau','test-motion.luau'){
  & ..\check\luau.exe $suite
  if($LASTEXITCODE -ne 0){throw "Suite failed $suite"}
 }
 & .\client-check.ps1
 & ..\Raka\check.ps1
 & $rojo build default.project.json -o $candidate
 if($LASTEXITCODE -ne 0){throw 'Rojo build failed'}
 [xml]$place=Get-Content -LiteralPath $candidate -Raw -Encoding utf8
 $clients=$place.SelectNodes("//Item[@class='LocalScript']")
 if($clients.Count -ne 1 -or $clients[0].SelectSingleNode("Properties/string[@name='Name']").InnerText -ne 'Fight'){throw 'Wrong entry point'}
 $tree=(Get-Content default.project.json -Raw -Encoding UTF8 | ConvertFrom-Json).tree
 $list=@($tree.StarterPlayer.StarterPlayerScripts.PSObject.Properties)+@($tree.ServerScriptService.PSObject.Properties)
 if($RakaOnly){
  $list=@($list | Where-Object { $_.Name -match '^(Fighter|RakaSkin|RakaGeo[0-9]+|RakaTex[0-9]+)$' })
  if($list.Count -lt 4){throw 'Character modules missing'}
 }
 foreach($item in $list){
  $file=$item.Value.'$path'
  if(!$file){continue}
  $name=$item.Name
  $code=$place.SelectSingleNode("//Item[Properties/string[@name='Name' and text()='$name']]/Properties/string[@name='Source']").InnerText
  if(!$code -or $code.Replace("`r","").Trim() -cne (Get-Content $file -Raw -Encoding UTF8).Replace("`r","").Trim()){throw "Source mismatch: $name"}
 }
 # Merge scripts into the Studio-saved XML, keeping the exact arena and Studio service settings.
 if(Test-Path -LiteralPath $target){
  $saved=New-Object System.Xml.XmlDocument
  $saved.PreserveWhitespace=$true
  $saved.Load($target)
  foreach($item in $list){
   if(!$item.Value.'$path'){continue}
   $name=$item.Name
   $path="//Item[Properties/string[@name='Name' and text()='$name'] and Properties/*[@name='Source']]"
   $src=$place.SelectSingleNode($path)
   $parent=$saved.SelectSingleNode("//Item[@class='$($src.ParentNode.class)']")
   $node=$parent.SelectSingleNode("./Item[Properties/string[@name='Name' and text()='$name']]")
   if(!$node){
    $node=$saved.ImportNode($src,$true)
    $node.SetAttribute('referent',('RBX'+[guid]::NewGuid().ToString('N')))
    [void]$parent.AppendChild($node)
   }
   if($node.class -ne $src.class){throw "Wrong class $name"}
   $prop=$node.SelectSingleNode("Properties/*[@name='Source']")
   $newCode=$src.SelectSingleNode("Properties/*[@name='Source']").InnerText
   $prop.InnerText=''
   if($newCode.Contains(']]>')){ $prop.InnerText=$newCode }
   else { [void]$prop.AppendChild($saved.CreateCDataSection($newCode)) }
  }
  $saved.Save($candidate)
  $final=New-Object System.Xml.XmlDocument
  $final.Load($candidate)
  foreach($item in $list){
   if(!$item.Value.'$path'){continue}
   $name=$item.Name
   $path="//Item[Properties/string[@name='Name' and text()='$name']]/Properties/*[@name='Source']"
   if($final.SelectSingleNode($path).InnerText.Trim().Replace("`r","") -cne $place.SelectSingleNode($path).InnerText.Trim().Replace("`r","")){throw "Failed Studio merge $name"}
  }
 }
 Confirm-PlaceReady
 $hash=(Get-FileHash -LiteralPath $candidate).Hash
 if(Test-Path -LiteralPath $target){
  $backup=Join-Path $PSScriptRoot 'Arsip\last-build.bak'
  [IO.File]::Replace($candidate,$target,$backup)
 }else{[IO.File]::Move($candidate,$target)}
 if((Get-FileHash -LiteralPath $target).Hash -ne $hash){throw 'Place verification failed'}
 Set-Content -LiteralPath $characterStamp -Value $hash -Encoding ascii
 if(!$RakaOnly -or $aligned){Set-Content -LiteralPath $fullStamp -Value $hash -Encoding ascii}
 "Updated $target"
}finally{
 Pop-Location
 foreach($temp in @($candidate,$test)){
  if($temp -and (Test-Path -LiteralPath $temp)){Remove-Item -LiteralPath $temp}
 }
 if([IO.Path]::GetDirectoryName($stage) -eq $PSScriptRoot -and [IO.Path]::GetFileName($stage) -match '^temp-[a-f0-9]{32}$'){
  [IO.Directory]::Delete($stage,$false)
 }
}
