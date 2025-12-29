@echo off
chcp 65001 >nul
title Cloudflare Tunnel Connector
cls

:: Check for Administrator privileges
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo [INFO] Requesting Administrator privileges...
    powershell -Command "Start-Process '%~dpnx0' -Verb RunAs"
    exit /b
)

title Cloudflare Tunnel Connector (ADMINISTRATOR)
echo [OK] Running as Administrator.
echo ===================================================
echo      Cloudflare Tunnel Connector for Minecraft
echo ===================================================
echo.

:: 1. Check if cloudflared exists
if not exist "cloudflared.exe" (
    echo [INFO] Downloading cloudflared for Windows...
    powershell -Command "Invoke-WebRequest -Uri 'https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-windows-amd64.exe' -OutFile 'cloudflared.exe'"
    if exist "cloudflared.exe" (
        echo [OK] Download complete.
    ) else (
        echo [ERROR] Download failed. Check your internet.
        pause
        exit /b
    )
)

:: 2. Ask for the Link
echo.
echo [STEP 1] Go to your GitHub Actions logs.
echo [STEP 2] Find the link looking like: https://something-random.trycloudflare.com
echo.
set /p CLOUDFLARE_URL="Paste the Cloudflare Link here: "

:: Remove https:// or http:// if present
set "CLOUDFLARE_URL=%CLOUDFLARE_URL:https://=%"
set "CLOUDFLARE_URL=%CLOUDFLARE_URL:http://=%"
set "CLOUDFLARE_URL=%CLOUDFLARE_URL:/=%"

echo [INFO] Target Hostname: %CLOUDFLARE_URL%

:: 3. Start the Bridge
echo.
echo [INFO] Establishing connection...
echo [INFO] Keep this window OPEN while playing!
echo.
echo [GAME] In Minecraft, connect to IP: localhost
echo.
echo ===================================================

cloudflared.exe access tcp --hostname %CLOUDFLARE_URL% --url localhost:25565

if %ERRORLEVEL% NEQ 0 (
    echo.
    echo [ERROR] Connection failed!
    echo Possible reasons:
    echo 1. The link is expired or wrong.
    echo 2. The server is not running.
    echo 3. Firewall is blocking cloudflared.
    pause
)

pause
