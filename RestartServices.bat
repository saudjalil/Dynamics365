@echo off
setlocal
set "SERVICE_RESTART_SCRIPT=%~dp0RestartServices.ps1"
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "try { Start-Process -FilePath 'powershell.exe' -ArgumentList @('-NoProfile','-ExecutionPolicy','Bypass','-File',('""{0}""' -f $env:SERVICE_RESTART_SCRIPT)) -Verb RunAs -Wait -ErrorAction Stop } catch { Write-Host $_.Exception.Message; exit 1 }"
if errorlevel 1 pause
