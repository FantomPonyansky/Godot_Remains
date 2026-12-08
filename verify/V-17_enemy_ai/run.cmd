@echo off
setlocal
call "%~dp0..\_shared\run_case.cmd" "debug; god 1; quiet on; spawn zebra1"
endlocal
