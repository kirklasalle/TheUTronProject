@echo off
setlocal
pushd "%~dp0"
if not exist UnrealTournament.exe goto missing
if not exist UTronRecovery.u goto missing
if not exist UTronProject.ini goto missing
if not exist UTronUser.ini goto missing
start "" UnrealTournament.exe "UTron-JL-UTron-JaiLai-Beta.unr?Game=UTron.UTronDOT?Mutator=UTronRecovery.BetaRestoration?Class=UTron.Tron" INI=UTronProject.ini USERINI=UTronUser.ini
popd
exit /b 0
:missing
echo UTron restoration requires the installed UT99 engine, UTronRecovery.u and UTron INIs.
echo Install this launcher beside the validated package in the engine System directory.
popd
exit /b 1
