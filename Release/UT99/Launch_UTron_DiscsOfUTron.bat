@echo off
title Discs of UTron Arcade
cd /d "%~dp0System"
echo ========================================================
echo   Launching Discs of UTron Arcade
echo   Map: DOT-$TipTRONicIV.unr
echo   Game Mode: UTron.UTronDOT
echo ========================================================
start UnrealTournament.exe DOT-$TipTRONicIV.unr?Game=UTron.UTronDOT INI=UTronProject.ini USERINI=UTronUser.ini
exit /b 0
