@echo off
echo Resetting Gourmet Map Backend Infrastructure and Data...

REM 1. Stop and remove containers and volumes
echo Stopping and removing containers/volumes...
docker-compose down -v

REM 2. Remove local database data directory
echo Deleting local database files in mysql_data...
if exist "mysql_data" (
    rmdir /s /q "mysql_data"
    mkdir "mysql_data"
)

REM 3. Clean gradle build
echo Cleaning build directories...
call gradlew clean

echo.
echo [SUCCESS] Backend data and infrastructure have been completely reset.
echo Run run-backend.bat to start with a fresh database.
pause
