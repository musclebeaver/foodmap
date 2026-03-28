@echo off
echo [STEP 1] Resetting existing database and infrastructure...
call clean-backend.bat

echo.
echo [STEP 2] Starting backend to seed fresh data into DB...
echo The application will automatically insert mock data on first start.
call run-backend.bat

echo.
echo [SUCCESS] Database has been reset and mock data has been seeded.
pause
