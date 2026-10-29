@echo off
title Launching UTron 2004: Jai-Lai Arena (Kinetic Ball Physics)
cd /d "%~dp0System"
echo ========================================================
echo   Launching UTron 2004: Jai-Lai Gladiatorial Arena
echo   Game Mode: UTron2004.UTronJaiLaiGame
echo   Signature Weapon: UTronJaiLaiCesta
echo ========================================================
start UT2004.exe DM-Deck17?Game=UTron2004.UTronJaiLaiGame?Mutator=UTron2004.UTronMutator
exit /b 0
