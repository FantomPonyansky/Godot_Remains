@echo off
setlocal
call "%~dp0..\_shared\run_case.cmd" "god 1; quiet 1; spawn zebra1"
endlocal
