@echo off
title UTron: Light Cycle 90 Degree Arena
cd /d "%~dp0System"
echo ========================================================
echo   Launching UTron: Light Cycle 90 Degree Arena
echo   Map: UTron-LC-LightCycleGrid.unr
echo   Game Mode: UTron.LightCycleGame
echo ========================================================
start UnrealTournament.exe UTron-LC-LightCycleGrid.unr?Game=UTron.LightCycleGame INI=UTronProject.ini USERINI=UTronUser.ini
exit /b 0
