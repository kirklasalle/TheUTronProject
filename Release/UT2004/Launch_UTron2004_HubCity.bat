@echo off
title Launching UTron 2004: Digital City Hub (Social Metropolis)
cd /d "%~dp0System"
echo ========================================================
echo   Launching UTron 2004: Digital City Hub
echo   Game Mode: UTron2004.UTronHubGame
echo   Ruleset: Non-Lethal (ReduceDamage=0) / I/O Jump Ports
echo ========================================================
start UT2004.exe DM-1on1-Idoma?Game=UTron2004.UTronHubGame?Mutator=UTron2004.UTronMutator
exit /b 0
