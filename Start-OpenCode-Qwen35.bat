@echo off
setlocal
title OpenCode - Qwen3.5-35B-A3B (Colab T4 via Tailscale)
cd /d "%~dp0"

echo ============================================================
echo   OpenCode - Qwen3.5-35B-A3B (Colab T4 / Tailscale)
echo   Endpoint : http://colab-qwen35:8000/v1
echo ============================================================
echo.

echo [1/2] Checking Tailscale server status at http://colab-qwen35:8000/health ...
powershell -NoProfile -Command "try { $r = Invoke-WebRequest -Uri 'http://colab-qwen35:8000/health' -TimeoutSec 5 -UseBasicParsing; if ($r.StatusCode -eq 200) { exit 0 } elseif ($r.StatusCode -eq 503) { exit 2 } else { exit 1 } } catch { if ($_.Exception.Response -and [int]$_.Exception.Response.StatusCode -eq 503) { exit 2 } else { exit 1 } }"
set "HC=%ERRORLEVEL%"

if "%HC%"=="0" (
    echo [OK] Model is loaded and ready at http://colab-qwen35:8000/v1
) else if "%HC%"=="2" (
    echo [LOADING] Tailscale connected! The model is still loading into T4 VRAM (HTTP 503^).
    echo Wait until Colab Cell 5 prints SERVER IS READY!, then press any key to continue.
    pause
) else (
    echo [WARNING] http://colab-qwen35:8000/health did not respond.
    echo   - Make sure Tailscale is connected on Windows 11.
    echo   - Make sure Colab Cell 4 and Cell 5 are running.
    echo   - If MagicDNS is off, replace 'colab-qwen35' in opencode.json with the IPv4 from Cell 4.
    echo.
    pause
)

echo.
echo [2/2] Launching OpenCode...
where opencode >nul 2>nul
if errorlevel 1 (
    echo [ERROR] 'opencode' was not found in PATH.
    echo Install OpenCode or add it to PATH, then re-run this script.
    pause
    exit /b 1
)

opencode
if errorlevel 1 (
    echo.
    echo [ERROR] OpenCode exited with an error code (%ERRORLEVEL%).
    pause
)
endlocal
