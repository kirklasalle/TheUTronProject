@echo off
title UTron Redigitized (RPG Story Campaign)
cd /d "%~dp0System"
echo ========================================================
echo   Launching UTron Redigitized (SP / Co-Op RPG Campaign)
echo   Map: DC-UTron-Cyberic-SECTOR4b.unr
echo   Game Mode: UTron.UTronRedigitized
echo ========================================================
start UnrealTournament.exe DC-UTron-Cyberic-SECTOR4b.unr?Game=UTron.UTronRedigitized INI=UTronProject.ini USERINI=UTronUser.ini
exit /b 0
