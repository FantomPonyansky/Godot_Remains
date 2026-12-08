@echo off
setlocal
call "%~dp0..\_shared\run_case.cmd" "debug; god 1; tp 3 0 18 20"
endlocal
