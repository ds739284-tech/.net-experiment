@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

:: Script to redirect applications from .NET Framework 3.5 to 4.8
:: Run as Administrator

color 0E
title .NET Framework Redirection Tool

:: Check for administrator rights
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Administrator rights required!
    echo Please run this script as Administrator.
    pause
    exit /b 1
)

:: Define paths
set "DOTNET35_PATH=C:\Windows\Microsoft.NET\Framework\v3.5"
set "DOTNET48_PATH=C:\Windows\Microsoft.NET\Framework\v4.0.30319"

:: Check if .NET 4.8 exists
if not exist "%DOTNET48_PATH%" (
    echo [ERROR] .NET Framework 4.8 not found!
    echo Path: %DOTNET48_PATH%
    echo Please make sure .NET Framework 4.8 is installed.
    pause
    exit /b 1
)

:: Main menu
:MAIN_MENU
cls
echo ================================================
echo   .NET Framework Redirection Management
echo ================================================
echo.
echo   [1] Add redirection (global)
echo   [2] Add redirection (for specific application)
echo   [3] Remove redirection
echo   [4] Check .NET Framework status
echo   [5] Exit
echo.
set /p choice="Select action (1-5): "

if "%choice%"=="1" goto ADD_GLOBAL
if "%choice%"=="2" goto ADD_APP
if "%choice%"=="3" goto REMOVE
if "%choice%"=="4" goto CHECK_STATUS
if "%choice%"=="5" goto EXIT
echo Invalid choice. Please try again.
pause
goto MAIN_MENU

:ADD_GLOBAL
cls
echo ================================================
echo   Adding Global Redirection
echo ================================================
echo.
echo Configuring .NET 3.5 -^> 4.8 redirection...

:: Create redirection via registry
reg add "HKLM\SOFTWARE\Microsoft\.NETFramework\Policy\v3.5" /v "v3.5" /t REG_SZ /d "v4.0.30319" /f >nul 2>&1
if %errorlevel% equ 0 (
    echo [OK] Registry updated
) else (
    echo [ERROR] Failed to update registry
)

:: Create system app.config with redirections
(
echo ^<?xml version="1.0" encoding="utf-8"?^>
echo ^<configuration^>
echo   ^<startup^>
echo     ^<supportedRuntime version="v4.0" sku=".NETFramework,Version=v4.8" /^>
echo     ^<supportedRuntime version="v2.0.50727" /^>
echo   ^</startup^>
echo   ^<runtime^>
echo     ^<assemblyBinding xmlns="urn:schemas-microsoft-com:asm.v1"^>
echo       ^<dependentAssembly^>
echo         ^<assemblyIdentity name="System.Core" publicKeyToken="b77a5c561934e089" culture="neutral" /^>
echo         ^<bindingRedirect oldVersion="2.0.5.0" newVersion="4.0.0.0" /^>
echo         ^<bindingRedirect oldVersion="3.5.0.0" newVersion="4.0.0.0" /^>
echo       ^</dependentAssembly^>
echo       ^<dependentAssembly^>
echo         ^<assemblyIdentity name="System" publicKeyToken="b77a5c561934e089" culture="neutral" /^>
echo         ^<bindingRedirect oldVersion="2.0.0.0" newVersion="4.0.0.0" /^>
echo         ^<bindingRedirect oldVersion="3.5.0.0" newVersion="4.0.0.0" /^>
echo       ^</dependentAssembly^>
echo       ^<dependentAssembly^>
echo         ^<assemblyIdentity name="System.Data" publicKeyToken="b77a5c561934e089" culture="neutral" /^>
echo         ^<bindingRedirect oldVersion="2.0.0.0" newVersion="4.0.0.0" /^>
echo         ^<bindingRedirect oldVersion="3.5.0.0" newVersion="4.0.0.0" /^>
echo       ^</dependentAssembly^>
echo       ^<dependentAssembly^>
echo         ^<assemblyIdentity name="System.Xml" publicKeyToken="b77a5c561934e089" culture="neutral" /^>
echo         ^<bindingRedirect oldVersion="2.0.0.0" newVersion="4.0.0.0" /^>
echo         ^<bindingRedirect oldVersion="3.5.0.0" newVersion="4.0.0.0" /^>
echo       ^</dependentAssembly^>
echo       ^<dependentAssembly^>
echo         ^<assemblyIdentity name="System.Net" publicKeyToken="b03f5f7f11d50a3a" culture="neutral" /^>
echo         ^<bindingRedirect oldVersion="2.0.0.0" newVersion="4.0.0.0" /^>
echo       ^</dependentAssembly^>
echo     ^</assemblyBinding^>
echo   ^</runtime^>
echo ^</configuration^>
) > "%DOTNET35_PATH%\app.config"

if exist "%DOTNET35_PATH%\app.config" (
    echo [OK] Created app.config in %DOTNET35_PATH%
) else (
    echo [ERROR] Failed to create app.config
)

echo.
echo [DONE] Global redirection configured!
echo Restart applications to apply changes.
pause
goto MAIN_MENU

:ADD_APP
cls
echo ================================================
echo   Adding Redirection for Specific Application
echo ================================================
echo.
echo Enter the full path to the .exe file:
echo Example: C:\Program Files\MyApp\MyApp.exe
echo.
set /p app_path="Application path: "

if not exist "%app_path%" (
    echo [ERROR] File not found: %app_path%
    pause
    goto MAIN_MENU
)

echo.
echo Configuring redirection for: %app_path%

:: Create .config file next to the application
set "config_file=%app_path%.config"

(
echo ^<?xml version="1.0" encoding="utf-8"?^>
echo ^<configuration^>
echo   ^<startup^>
echo     ^<supportedRuntime version="v4.0" sku=".NETFramework,Version=v4.8" /^>
echo     ^<supportedRuntime version="v2.0.50727" /^>
echo   ^</startup^>
echo   ^<runtime^>
echo     ^<assemblyBinding xmlns="urn:schemas-microsoft-com:asm.v1"^>
echo       ^<dependentAssembly^>
echo         ^<assemblyIdentity name="System.Core" publicKeyToken="b77a5c561934e089" culture="neutral" /^>
echo         ^<bindingRedirect oldVersion="2.0.5.0" newVersion="4.0.0.0" /^>
echo         ^<bindingRedirect oldVersion="3.5.0.0" newVersion="4.0.0.0" /^>
echo       ^</dependentAssembly^>
echo       ^<dependentAssembly^>
echo         ^<assemblyIdentity name="System" publicKeyToken="b77a5c561934e089" culture="neutral" /^>
echo         ^<bindingRedirect oldVersion="2.0.0.0" newVersion="4.0.0.0" /^>
echo         ^<bindingRedirect oldVersion="3.5.0.0" newVersion="4.0.0.0" /^>
echo       ^</dependentAssembly^>
echo       ^<dependentAssembly^>
echo         ^<assemblyIdentity name="System.Data" publicKeyToken="b77a5c561934e089" culture="neutral" /^>
echo         ^<bindingRedirect oldVersion="2.0.0.0" newVersion="4.0.0.0" /^>
echo         ^<bindingRedirect oldVersion="3.5.0.0" newVersion="4.0.0.0" /^>
echo       ^</dependentAssembly^>
echo       ^<dependentAssembly^>
echo         ^<assemblyIdentity name="System.Xml" publicKeyToken="b77a5c561934e089" culture="neutral" /^>
echo         ^<bindingRedirect oldVersion="2.0.0.0" newVersion="4.0.0.0" /^>
echo         ^<bindingRedirect oldVersion="3.5.0.0" newVersion="4.0.0.0" /^>
echo       ^</dependentAssembly^>
echo       ^<dependentAssembly^>
echo         ^<assemblyIdentity name="System.Net" publicKeyToken="b03f5f7f11d50a3a" culture="neutral" /^>
echo         ^<bindingRedirect oldVersion="2.0.0.0" newVersion="4.0.0.0" /^>
echo       ^</dependentAssembly^>
echo     ^</assemblyBinding^>
echo   ^</runtime^>
echo ^</configuration^>
) > "%config_file%"

if exist "%config_file%" (
    echo [OK] Created configuration file: %config_file%
) else (
    echo [ERROR] Failed to create configuration file
    pause
    goto MAIN_MENU
)

:: If the file has .exe extension, also create .exe.config
echo %app_path% | findstr /i ".exe$" >nul
if %errorlevel% equ 0 (
    set "exe_config=%app_path:.exe=.exe.config%"
    copy "%config_file%" "!exe_config!" >nul 2>&1
    if exist "!exe_config!" (
        echo [OK] Created file: !exe_config!
    )
)

echo.
echo [DONE] Redirection for application configured!
echo Restart the application to apply changes.
pause
goto MAIN_MENU

:REMOVE
cls
echo ================================================
echo   Removing Redirection
echo ================================================
echo.

:: Remove from registry
reg delete "HKLM\SOFTWARE\Microsoft\.NETFramework\Policy\v3.5" /v "v3.5" /f >nul 2>&1
if %errorlevel% equ 0 (
    echo [OK] Registry entry removed
) else (
    echo [INFO] Registry entry not found
)

:: Remove system app.config
if exist "%DOTNET35_PATH%\app.config" (
    del "%DOTNET35_PATH%\app.config" /f /q >nul 2>&1
    echo [OK] Removed system app.config
) else (
    echo [INFO] System app.config not found
)

echo.
echo [DONE] Redirection removed!
echo Restart applications to apply changes.
pause
goto MAIN_MENU

:CHECK_STATUS
cls
echo ================================================
echo   .NET Framework Status
echo ================================================
echo.

:: Check installed versions via registry
echo Installed .NET Framework versions:
echo ----------------------------------------

:: Check .NET 3.5
reg query "HKLM\SOFTWARE\Microsoft\NET Framework Setup\NDP\v3.5" /v Version >nul 2>&1
if %errorlevel% equ 0 (
    for /f "tokens=3" %%i in ('reg query "HKLM\SOFTWARE\Microsoft\NET Framework Setup\NDP\v3.5" /v Version 2^>nul') do (
        echo [INSTALLED] .NET Framework 3.5 - Version: %%i
    )
) else (
    echo [NOT INSTALLED] .NET Framework 3.5
)

:: Check .NET 4.x
reg query "HKLM\SOFTWARE\Microsoft\NET Framework Setup\NDP\v4\Full" /v Version >nul 2>&1
if %errorlevel% equ 0 (
    for /f "tokens=3" %%i in ('reg query "HKLM\SOFTWARE\Microsoft\NET Framework Setup\NDP\v4\Full" /v Version 2^>nul') do (
        echo [INSTALLED] .NET Framework 4.x - Version: %%i
    )
) else (
    echo [NOT INSTALLED] .NET Framework 4.x
)

echo.
echo ----------------------------------------
echo Redirection status:

:: Check registry
reg query "HKLM\SOFTWARE\Microsoft\.NETFramework\Policy\v3.5" /v "v3.5" >nul 2>&1
if %errorlevel% equ 0 (
    echo [ACTIVE] Redirection .NET 3.5 -^> 4.8
) else (
    echo [INACTIVE] Redirection not configured
)

:: Check if app.config exists
if exist "%DOTNET35_PATH%\app.config" (
    echo [ACTIVE] System app.config present
) else (
    echo [INACTIVE] System app.config missing
)

echo.
echo ----------------------------------------
echo .NET Framework paths:
echo .NET 3.5: %DOTNET35_PATH%
echo .NET 4.8: %DOTNET48_PATH%
echo.
pause
goto MAIN_MENU

:EXIT
echo.
echo Exiting script...
exit /b 0