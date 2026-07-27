@echo off
cd /d "%~dp0"
start "" "C:\Progress\OpenEdge\bin\prowin.exe" ^
-pf "%~dp0parametros.pf" ^
-p "%~dp0menu-win.w"