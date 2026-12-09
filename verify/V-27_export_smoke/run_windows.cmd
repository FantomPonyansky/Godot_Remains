@echo off
setlocal
if not exist "%~dp0..\..\build\windows\RemainsPort.exe" (
  echo Exported Windows build not found.
  pause
  exit /b 1
)
start "" "%~dp0..\..\build\windows\RemainsPort.exe"
endlocal
