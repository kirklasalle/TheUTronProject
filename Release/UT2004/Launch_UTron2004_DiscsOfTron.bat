@echo off
title Launching UTron 2004: Discs of Tron Colosseum
cd /d "%~dp0System"
echo ========================================================
echo   Launching UTron 2004: Discs of Tron Colosseum
echo   Game Mode: UTron2004.UTronDiscArena
echo   Signature Weapon: UTronIdentityDisc
echo ========================================================
start UT2004.exe DM-Rankin?Game=UTron2004.UTronDiscArena?Mutator=UTron2004.UTronMutator
exit /b 0
