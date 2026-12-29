@echo off
setlocal
set "GODOT=%~dp0..\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64.exe"
if not exist "%GODOT%" (
 echo Please open project.godot in Godot 4.8 and press F5.
 pause
 exit /b 1
)
if not exist "%~dp0.godot\imported" (
 start "" /wait "%GODOT%" --headless --path "%~dp0." --import
)
start "" "%GODOT%" --path "%~dp0."
