@echo off
setlocal
set "VERIFY_BOOT=menu"
call "%~dp0..\_shared\run_case.cmd" ""
endlocal
