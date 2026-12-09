@echo off
setlocal
call "%~dp0..\_shared\run_case.cmd" "god 1; trial buttons4"
endlocal
