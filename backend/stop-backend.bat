@echo off
echo Stopping Gourmet Map Backend Infrastructure...

REM Run Docker Compose Down
docker-compose down

if %errorlevel% equ 0 (
    echo [SUCCESS] Backend infrastructure has been stopped and cleaned up.
) else (
    echo [ERROR] Failed to stop containers.
)
pause
