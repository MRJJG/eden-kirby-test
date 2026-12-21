@echo off
setlocal
cd /d "%~dp0" || exit /b 1
set "EDEN_TEST=N"
echo Close Eden after testing to save the log.
powershell.exe -NoProfile -Command "$ErrorActionPreference='Stop'; if(Get-Process -Name eden -ErrorAction SilentlyContinue){throw 'Close Eden first.'}; $start=Get-Date; $proc=Start-Process -FilePath (Join-Path $pwd 'eden.exe') -PassThru -Wait; $log=Get-Item -LiteralPath (Join-Path $env:APPDATA 'eden\log\eden_log.txt'),(Join-Path $pwd 'user\log\eden_log.txt') -ErrorAction SilentlyContinue | Where-Object { $_.LastWriteTime -ge $start -and (Select-String -LiteralPath $_.FullName -SimpleMatch '[KirbyTest] build 7, mask=1048576,' -Quiet) } | Sort-Object LastWriteTime -Descending | Select-Object -First 1; if(!$log){throw 'No fresh matching log. Check that Kirby started in Vulkan.'}; $dir=New-Item -ItemType Directory -Path 'test-logs' -Force; $to=Join-Path $dir.FullName ('N-'+$start.ToString('yyyyMMdd-HHmmss-fff')+'.txt'); Copy-Item -LiteralPath $log.FullName -Destination $to; Write-Host $to"
if errorlevel 1 pause
