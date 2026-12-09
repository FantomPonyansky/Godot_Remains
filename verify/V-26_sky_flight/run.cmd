@echo off
setlocal
set "VERIFY_LAND=surf:5:0"
call "%~dp0..\_shared\run_case.cmd" "god 1; effect potion_fly 120"
endlocal
