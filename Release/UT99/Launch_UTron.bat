@echo off
title Launching UTron Project (OldUnreal Engine)
cd /d "%~dp0System"
start UnrealTournament.exe UTronIntro.unr INI=UTronProject.ini USERINI=UTronUser.ini
exit /b 0
