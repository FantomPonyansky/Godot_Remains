@echo off
setlocal
call "%~dp0..\_shared\run_case.cmd" "debug; god 1; boss boss1"
endlocal
