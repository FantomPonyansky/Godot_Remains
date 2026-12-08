@echo off
setlocal
set "VERIFY_LAND=mtn"
call "%~dp0..\_shared\run_case.cmd" "debug; god 1; spawn thunderhead"
endlocal
