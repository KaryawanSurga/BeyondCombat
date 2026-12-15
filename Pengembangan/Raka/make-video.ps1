$ErrorActionPreference='Stop'
Push-Location $PSScriptRoot
try {
 if(!(Test-Path -LiteralPath .\motion)){[void](New-Item -ItemType Directory -Path .\motion)}
 & .\render.ps1 -Shots
 python sequence.py
 if($LASTEXITCODE -ne 0){throw 'sequence'}
 & 'C:\Windows\Microsoft.NET\Framework64\v4.0.30319\csc.exe' /nologo /optimize+ /r:System.Drawing.dll /r:System.Numerics.dll /r:System.Numerics.Vectors.dll Movie.cs; if($LASTEXITCODE -ne 0){throw 'compile'}; 
 $glb="$HOME\Downloads\Community 3D Game Asset.glb";.\Movie.exe $glb; if($LASTEXITCODE -ne 0){throw 'motion'}
ffmpeg.exe -hide_banner -loglevel error -y -framerate 24 -i "motion/f%03d.png" -c:v libx264 -crf 16 -preset fast -pix_fmt yuv420p -movflags +faststart Raka-MMA.mp4; if($LASTEXITCODE -ne 0){throw 'mp4'}
ffprobe.exe -v error -show_entries stream=codec_name,width,height,duration,nb_frames,avg_frame_rate -of default=nw=1 Raka-MMA.mp4
} finally {Pop-Location}
