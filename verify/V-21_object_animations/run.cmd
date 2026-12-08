@echo off
setlocal
call "%~dp0..\_shared\run_case.cmd" "god 1; tp 2 0 12 20"
endlocal
