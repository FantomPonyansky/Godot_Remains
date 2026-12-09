@echo off
rem V-01: hard-inventory overload does not restrict walking at the seamless exit
setlocal
call "%~dp0..\_shared\run_case.cmd" "heal; tp 3 2 42 19; hardinv 1; give minigun 10"
endlocal
