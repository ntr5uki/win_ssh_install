@echo off
title Windows SSH Manager (Chinese)

:: Check administrator privileges
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo ERROR: Administrator privileges required!
    echo Please right-click and select "Run as administrator"
    pause
    exit /b 1
)

:menu
cls
echo ================================
echo     Windows SSH Manager
echo ================================
echo.
echo Select operation:
echo 1. Check SSH status
echo 2. Install SSH
echo 3. Start SSH
echo 4. Stop SSH  
echo 5. Configure port
echo 6. Help
echo 0. Exit
echo.
set /p choice=Choice (0-6): 

if "%choice%"=="1" goto check
if "%choice%"=="2" goto install
if "%choice%"=="3" goto start
if "%choice%"=="4" goto stop
if "%choice%"=="5" goto config
if "%choice%"=="6" goto help
if "%choice%"=="0" goto exit
goto menu

:check
echo.
echo Checking SSH status...
powershell -ExecutionPolicy Bypass -File "%~dp0ssh_manager_en.ps1" -Action check
echo.
pause
goto menu

:install
echo.
echo Installing SSH...
powershell -ExecutionPolicy Bypass -File "%~dp0ssh_manager_en.ps1" -Action install
echo.
pause
goto menu

:start
echo.
echo Starting SSH...
powershell -ExecutionPolicy Bypass -File "%~dp0ssh_manager_en.ps1" -Action start
echo.
pause
goto menu

:stop
echo.
echo Stopping SSH...
powershell -ExecutionPolicy Bypass -File "%~dp0ssh_manager_en.ps1" -Action stop
echo.
pause
goto menu

:config
echo.
set /p port=New SSH port (default 22): 
if "%port%"=="" set port=22
echo Setting port to: %port%
powershell -ExecutionPolicy Bypass -File "%~dp0ssh_manager_en.ps1" -Action config -Port %port%
echo.
pause
goto menu

:help
echo.
powershell -ExecutionPolicy Bypass -File "%~dp0ssh_manager_en.ps1" -Action help
echo.
pause
goto menu

:exit
echo Thanks for using SSH Manager!
exit /b 0
