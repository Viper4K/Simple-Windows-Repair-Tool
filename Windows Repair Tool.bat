@echo off
title Windows Repair Tool

:: Check for admin privileges and elevate if needed
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo Requesting administrator privileges...
    powershell -Command "Start-Process '%~f0' -Verb RunAs"
    exit /b
)

echo ===============================
echo   Windows Repair Tool
echo   Running as Administrator
echo ===============================
echo.

:: Ask user if they want to run CHKDSK
set /p runchk=Do you want to include CHKDSK for all drives? It will take longer, and require restart (Y/N): 
set runchk=%runchk:~0,1%

if /i not "%runchk%"=="Y" if /i not "%runchk%"=="N" (
    echo Invalid input. Defaulting to skipping CHKDSK.
    set runchk=N
)

:: Step 1: System File Checker
cls
echo.
echo [1/3] Running System File Checker (sfc /scannow)...
sfc /scannow
echo.

:: Step 2: DISM RestoreHealth
echo [2/3] Running DISM to restore system health...
DISM /Online /Cleanup-Image /RestoreHealth
echo.

:: Step 3: Optionally Run CHKDSK
if /i "%runchk%"=="Y" (
    echo [3/3] Running CHKDSK on all available drives...
    echo Note: System drives may be scheduled for next boot.
    echo.
    for /f "tokens=1" %%D in ('wmic logicaldisk get name ^| findstr ":"') do (
        echo Checking drive %%D...
        echo Y | chkdsk %%D /F /V
        echo.
    )

    :: Ask user about restart after CHKDSK
    set /p restartchk=CHKDSK may require restart. Restart now? (Y/N): 
    set restartchk=%restartchk:~0,1%

    if /i "%restartchk%"=="Y" (
        echo Restarting computer...
        shutdown /r /t 5
        exit /b
    ) else (
        echo Restart skipped by user.
    )

) else (
    echo [3/3] Skipping CHKDSK as requested.
)

cls
echo.
echo All operations completed.
echo Note: If CHKDSK was scheduled for system drives, restart your computer manually.
pause