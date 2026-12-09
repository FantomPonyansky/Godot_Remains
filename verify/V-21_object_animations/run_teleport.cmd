@echo off
setlocal
set "VERIFY_LAND=rbl"
call "%~dp0..\_shared\run_case.cmd" "god 1"
endlocal
