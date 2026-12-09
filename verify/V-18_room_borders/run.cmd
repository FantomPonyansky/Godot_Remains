@echo off
setlocal
call "%~dp0..\_shared\run_case.cmd" "debug; god 1; tp 1 0 46 20"
endlocal
