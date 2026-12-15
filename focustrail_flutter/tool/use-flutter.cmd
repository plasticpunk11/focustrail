@echo off
rem Project-pinned Flutter SDK (3.47.9) for cmd.
rem
rem No arguments: open a new cmd window with flutter/dart pinned to 3.47.9.
rem With arguments: run flutter with them, for example:
rem   tool\use-flutter.cmd analyze
rem   tool\use-flutter.cmd test --exclude-tags golden
rem
rem Override the SDK location with FOCUSTRAIL_FLUTTER_SDK.

setlocal EnableExtensions
set "FLUTTER_BIN="
for /f "usebackq delims=" %%i in (`powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0use-flutter.ps1" -PrintBin 2^>nul`) do set "FLUTTER_BIN=%%i"

if not defined FLUTTER_BIN (
    echo [flutter] Flutter 3.47.9 SDK not found. Set FOCUSTRAIL_FLUTTER_SDK.
    endlocal
    exit /b 1
)

set "PATH=%FLUTTER_BIN%;%PATH%"
for %%I in ("%FLUTTER_BIN%\..") do set "FOCUSTRAIL_FLUTTER_SDK=%%~fI"

if "%~1"=="" (
    echo [flutter] pinned: %FLUTTER_BIN%
    echo [flutter] Use flutter / dart in this window. Close it to exit.
    cmd /k
    endlocal
    exit /b 0
)

"%FLUTTER_BIN%\flutter.bat" %*
set "EXIT_CODE=%ERRORLEVEL%"
endlocal & exit /b %EXIT_CODE%
