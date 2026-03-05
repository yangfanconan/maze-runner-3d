@echo off
set LOG_FILE=f:\AIgc\trae_project\godot_console.log
echo Starting Godot 4.2... > %LOG_FILE%
echo Log started at %date% %time% >> %LOG_FILE%
echo ======================================== >> %LOG_FILE%
"F:\GODOT\Godot_v4.2-stable_win64.exe\Godot_v4.2-stable_win64.exe" --path "f:\AIgc\trae_project" --verbose 2>&1 >> %LOG_FILE%
echo Godot exited with code %ERRORLEVEL% >> %LOG_FILE%
