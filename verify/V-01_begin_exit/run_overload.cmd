@echo off
rem V-01: hard-inventory overload at the continuous Begin/Surface seam
setlocal
call "%~dp0..\_shared\run_case.cmd" "heal; tp 3 2 42 19; hardinv 1; give minigun 10"
endlocal
