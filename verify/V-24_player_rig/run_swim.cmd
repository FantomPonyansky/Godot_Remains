@echo off
setlocal
call "%~dp0..\_shared\run_case.cmd" "debug; god 1; tp 1 4 20 20"
endlocal
