@echo off
setlocal enabledelayedexpansion

set CMD=%1

if "%CMD%"=="" (
    echo Usage:
    echo =====================================================================
    echo   [BATCH MODE]
    echo   run.bat ^<test_name^>        - Run simulation in terminal only
    echo.
    echo   [VIEWER MODE]
    echo   run.bat view               - Open waves for the last run test
    echo   run.bat view ^<test_name^>    - Open waves for a specific test
    echo.
    echo   [GUI MODE]
    echo   run.bat gui ^<test_name^>    - Run simulation directly in Questasim GUI
    echo.
    echo   [HYBRID MODE]
    echo   run.bat both ^<test_name^>   - Run in terminal, then open viewer
    echo.
    echo   [OTHER]
    echo   run.bat regression         - Run all tests in batch mode
    echo   run.bat cov                - Open merged regression coverage in Questasim GUI
    echo =====================================================================
    goto :eof
)

if /i "%CMD%"=="regression" (
    make regression
    goto :eof
)

if /i "%CMD%"=="cov" (
    make view_cov
    goto :eof
)

if /i "%CMD%"=="gui" (
    if "%2"=="" (
        echo Error: Please provide a test name ^(e.g., run.bat gui apb_test_wr^)
        goto :eof
    )
    make gui TEST=%2
    goto :eof
)

if /i "%CMD%"=="view" (
    set TEST_NAME=%2
    if "!TEST_NAME!"=="" (
        if exist .last_test (
            set /p TEST_NAME= < .last_test
        ) else (
            echo Error: Please provide a test name or run a test first.
            goto :eof
        )
    )
    echo Opening waves for !TEST_NAME!...
    :: Use -gui and let waves.do handle the loading to prevent conflicts that cause closure
    start vsim -gui -do "do waves.do; u !TEST_NAME!"
    goto :eof
)

if /i "%CMD%"=="both" (
    if "%2"=="" (
        echo Error: Please provide a test name ^(e.g., run.bat both apb_test_wr^)
        goto :eof
    )
    echo %2 > .last_test
    make run TEST=%2
    start vsim -view ./wlfs/%2.wlf -do "do waves.do; u %2"
    goto :eof
)

:: Default case: run the test name provided as the first argument in batch mode
echo %CMD% > .last_test
make run TEST=%CMD%
goto :eof
