@echo off
title Launching UnrealEd for UTron
cd /d "%~dp0System"
start UnrealEd.exe INI=UTronEditor.ini
exit /b 0
