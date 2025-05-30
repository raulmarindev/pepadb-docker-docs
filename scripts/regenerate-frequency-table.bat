@echo off
REM Regenerate frequency_table.json - Windows Batch Wrapper
REM This calls the PowerShell script to update the JSON file

echo Regenerating frequency_table.json...
echo.

REM Check if PowerShell is available
pwsh --version >nul 2>&1
if %errorlevel% neq 0 (
    echo Error: PowerShell Core not found. Trying Windows PowerShell...
    powershell -ExecutionPolicy Bypass -File "scripts\regenerate-frequency-table.ps1"
) else (
    echo Using PowerShell Core...
    pwsh -ExecutionPolicy Bypass -File "scripts\regenerate-frequency-table.ps1"
)

if %errorlevel% neq 0 (
    echo.
    echo Error: Script execution failed. Please check the output above.
    pause
    exit /b %errorlevel%
)

echo.
echo Script completed successfully!
pause 