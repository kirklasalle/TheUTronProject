@echo off
title UTron: Deadly Disc Combat (DDA Arena)
cd /d "%~dp0System"
echo ========================================================
echo   Launching UTron: Deadly Disc Arena (DDA)
echo   Map: DDA-UTron4-BETA1.unr
echo   Game Mode: UTron.UTronDDA
echo   Signature Weapon: UTron.DeadlyDisc
echo ========================================================
start UnrealTournament.exe DDA-UTron4-BETA1.unr?Game=UTron.UTronDDA INI=UTronProject.ini USERINI=UTronUser.ini
exit /b 0
