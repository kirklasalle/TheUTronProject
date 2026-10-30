@echo off
title UTron: Sector 4 City Hub (Social Metropolis)
cd /d "%~dp0System"
echo ========================================================
echo   Launching UTron: Sector 4 City Hub
echo   Map: DC-UTron-Cyberic-SECTOR4b.unr
echo   Game Mode: UTron.UTronHubGame
echo   Ruleset: Non-Lethal (ReduceDamage=0) / I/O Jump Ports
echo ========================================================
start UnrealTournament.exe DC-UTron-Cyberic-SECTOR4b.unr?Game=UTron.UTronHubGame INI=UTronProject.ini USERINI=UTronUser.ini
exit /b 0
