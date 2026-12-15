# Install pinned build tools inside the checkout, without modifying PATH.
$ErrorActionPreference='Stop'
$tools=Join-Path $PSScriptRoot 'check'
[void](New-Item -ItemType Directory -Path $tools -Force)
function Install-CombatTool {
 param([string]$Name,[string]$Url,[string]$ZipHash,[string]$ExeHash)
 $target=Join-Path $tools $Name
 if(Test-Path -LiteralPath $target){
  if((Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash -ne $ExeHash){throw "Versi $Name berbeda. Pindahkan file lama dari $tools sebelum menjalankan Setup lagi."}
  Write-Output "$Name OK"
  return
 }
 $folder=Join-Path $tools ('install-'+[guid]::NewGuid().ToString('N'))
 [void](New-Item -ItemType Directory -Path $folder)
 try {
  $file=Join-Path $folder 'release.zip'
  $out=Join-Path $folder 'release'
  Write-Output "Mengambil $Name dari rilis resmi GitHub"
  Invoke-WebRequest -Uri $Url -OutFile $file -UseBasicParsing -TimeoutSec 120
  if((Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash -ne $ZipHash){throw "Checksum ZIP $Name tidak cocok."}
  Expand-Archive -LiteralPath $file -DestinationPath $out
  $exe=Join-Path $out $Name
  if((Get-FileHash -LiteralPath $exe -Algorithm SHA256).Hash -ne $ExeHash){throw "Checksum $Name tidak cocok."}
  [IO.File]::Copy($exe,$target,$false)
  Write-Output "$Name OK"
 }finally{
  $resolved=(Resolve-Path -LiteralPath $folder).Path
  if([IO.Path]::GetDirectoryName($resolved) -eq (Resolve-Path -LiteralPath $tools).Path -and [IO.Path]::GetFileName($resolved) -match '^install-[a-f0-9]{32}$'){
   Remove-Item -LiteralPath $resolved -Recurse -Force
  }
 }
}
Install-CombatTool 'rojo.exe' 'https://github.com/rojo-rbx/rojo/releases/download/v7.7.1/rojo-7.7.1-windows-x86_64.zip' 'D4DFA3493A1613A43FC87312D6DAC660D7C8BF38E6A99AA5DCD0D26154BA0B82' 'E73E956676B8B27FF43F2C5D80E040121E49C2F9E8CC69FD65123799473CF6D3'
Install-CombatTool 'luau.exe' 'https://github.com/luau-lang/luau/releases/download/0.750/luau-windows.zip' '9B89613725CF6C665020F0BDB3FEEE5C9DBC7884AEC78DB92A38B7BC3419DBA4' '225224AAEC01B1FCE774C12DEEA6DF8570CE02E29ED4B7BC3ED2F4754436C6A4'
