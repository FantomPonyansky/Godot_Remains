@echo off
setlocal
set "VERIFY_LAND=canter"
call "%~dp0..\_shared\run_case.cmd" "god 1; spawn protect1"
endlocal
