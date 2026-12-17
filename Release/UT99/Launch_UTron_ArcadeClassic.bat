@echo off
title UTron Arcade Classic (I/O Tower 4-Portal Hub)
cd /d "%~dp0System"
echo ========================================================
echo   Launching UTron Arcade Classic (I/O Tower Hub)
echo   Map: UTron-IO-Center2-Beta1.unr
echo   Game Mode: UTron.UTronArcadeClassic
echo   Disciplines: Tanks, Light Cycles, Gridbugs, MCP Boss
echo ========================================================
start UnrealTournament.exe UTron-IO-Center2-Beta1.unr?Game=UTron.UTronArcadeClassic INI=UTronProject.ini USERINI=UTronUser.ini
exit /b 0
