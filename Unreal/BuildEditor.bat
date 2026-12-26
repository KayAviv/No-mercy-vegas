@echo off
setlocal
if not defined UE_ROOT set "UE_ROOT=C:\Program Files\Epic Games\UE_5.5"
if not exist "%UE_ROOT%\Engine\Build\BatchFiles\Build.bat" (
 echo Set UE_ROOT to the Unreal 5.5 installation folder.
 exit /b 1
)
call "%UE_ROOT%\Engine\Build\BatchFiles\Build.bat" VegasEditor Win64 Development -Project="%~dp0Vegas.uproject" -WaitMutex
if errorlevel 1 exit /b 1
"%UE_ROOT%\Engine\Binaries\Win64\UnrealEditor.exe" "%~dp0Vegas.uproject" -game -windowed -log
