@echo off
rem V-01: critical head at the seamless exit, before the first camp visit
setlocal
call "%~dp0..\_shared\run_case.cmd" "heal; tp 3 2 42 19; set /root/GameState head_hp 1"
endlocal
