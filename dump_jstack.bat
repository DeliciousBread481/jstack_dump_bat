@echo off
setlocal enabledelayedexpansion

set /p pid="Enter Java process PID: "
if "%pid%"=="" (
    echo [ERROR] PID cannot be empty
    pause
    exit /b
)

echo %pid%| findstr /r "^[0-9][0-9]*$" >nul
if errorlevel 1 (
    echo [ERROR] PID must be numeric
    pause
    exit /b
)

tasklist /fi "PID eq %pid%" 2>nul | findstr "%pid%" >nul
if errorlevel 1 (
    echo [ERROR] Process with PID %pid% not found
    pause
    exit /b
)

where jstack >nul 2>&1
if errorlevel 1 (
    echo [ERROR] jstack not found. Please install JDK and set PATH.
    pause
    exit /b
)

set "dumpfile=jstack_dump_%pid%.txt"
echo Dump file: %dumpfile%
type nul > "%dumpfile%"

for /l %%i in (1,1,3) do (
    echo ====================================================== >> "%dumpfile%"
    echo --- Dump %%i  [ !date! !time! ] --- >> "%dumpfile%"
    echo ====================================================== >> "%dumpfile%"
    
    echo [*] Running jstack, attempt %%i ...
    jstack -l %pid% >> "%dumpfile%" 2>&1
    if errorlevel 1 (
        echo [WARNING] jstack returned error, may need admin rights or process not responding >> "%dumpfile%"
    )
    
    if %%i LSS 3 (
        echo     Waiting 1.5 seconds...
        ping 192.0.2.1 -n 1 -w 1500 >nul
    )
)

echo All three thread dumps saved to: %dumpfile%
explorer /select,"%cd%\%dumpfile%"
pause