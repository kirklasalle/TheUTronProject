@echo off
setlocal
title Rebuilding UTron for Unreal Tournament 2004
cd /d "%~dp0System"
echo =========================================================
echo   Rebuilding UTron2004 (Unreal Tournament 2004 Edition)
echo =========================================================
rem UCC only rebuilds packages that are absent, so move the old outputs aside
rem and restore them if the build fails instead of deleting them up front.
if exist UTron2004.u move /y UTron2004.u UTron2004.u.bak >nul
if exist UTron2004.ucl move /y UTron2004.ucl UTron2004.ucl.bak >nul
UCC.exe make
if errorlevel 1 goto failed
if not exist UTron2004.u goto failed
if exist UTron2004.u.bak del UTron2004.u.bak
if exist UTron2004.ucl.bak del UTron2004.ucl.bak
echo.
echo Build succeeded.
goto done

:failed
echo.
echo Build FAILED. Restoring the previous UTron2004 package.
if exist UTron2004.u.bak move /y UTron2004.u.bak UTron2004.u >nul
if exist UTron2004.ucl.bak move /y UTron2004.ucl.bak UTron2004.ucl >nul
pause
endlocal
exit /b 1

:done
pause
endlocal
exit /b 0