@echo off
echo Starting Gourmet Map Backend Infrastructure...

REM Check if Docker is running
docker info >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Docker is not running. Please start Docker Desktop first.
    pause
    exit /b
)

REM Build application jar first
echo Building Spring Boot Application...
call gradlew bootJar -x test --parallel --build-cache

REM Run Docker Compose
echo Running Docker containers...
docker-compose up --build -d

if %errorlevel% equ 0 (
    echo [SUCCESS] Backend infrastructure is up and running.
    echo Opening logs...
    docker-compose logs -f
) else (
    echo [ERROR] Failed to start containers.
    pause
)
