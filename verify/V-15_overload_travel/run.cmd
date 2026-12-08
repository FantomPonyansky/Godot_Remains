@echo off
setlocal
set "VERIFY_LAND=rbl"
call "%~dp0..\_shared\run_case.cmd" "hardinv 1; debug; give power 20; give minigun 20"
endlocal
