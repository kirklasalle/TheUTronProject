@echo off
title Rebuilding UTron for Unreal Tournament 2004
cd /d "%~dp0System"
echo =========================================================
echo   Rebuilding UTron2004 (Unreal Tournament 2004 Edition)
echo =========================================================
if exist UTron2004.u del UTron2004.u
if exist UTron2004.ucl del UTron2004.ucl
UCC.exe make
echo.
pause
