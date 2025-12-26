@echo off
REM HEIC to JPG Converter - Test Script
REM Tests the conversion with HEIC files and verifies dimensions

setlocal enabledelayedexpansion

echo ========================================
echo HEIC to JPG Converter - Test Suite
echo ========================================
echo.

REM Check if test_images directory exists
if not exist "test_images" (
    echo ERROR: test_images directory not found
    echo Please create test_images directory and add HEIC files
    exit /b 1
)

REM Verification tool will be run via uv

REM Count test files
set TEST_COUNT=0
set PASS_COUNT=0
set FAIL_COUNT=0

for %%F in (test_images\*.heic) do (
    set /a TEST_COUNT+=1
)

if %TEST_COUNT%==0 (
    echo ERROR: No HEIC files found in test_images directory
    exit /b 1
)

echo Found %TEST_COUNT% HEIC file(s) to test
echo.

REM Process each HEIC file
for %%F in (test_images\*.heic) do (
    echo ----------------------------------------
    echo Testing: %%~nxF
    echo ----------------------------------------

    REM Clean up any existing output
    if exist "test_images\%%~nF.jpg" (
        del "test_images\%%~nF.jpg"
    )

    REM Get original HEIC dimensions
    for /f "tokens=1,2,3 delims=," %%A in ('uv run test_tools/verify_image.py "test_images/%%~nxF"') do (
        set HEIC_WIDTH=%%A
        set HEIC_HEIGHT=%%B
        set HEIC_FORMAT=%%C
    )

    if errorlevel 1 (
        echo   [FAIL] Could not read HEIC metadata
        set /a FAIL_COUNT+=1
        echo.
        goto :next_file
    )

    echo   Original: !HEIC_WIDTH!x!HEIC_HEIGHT! !HEIC_FORMAT!
    for %%A in ("test_images\%%~nxF") do echo   Size: %%~zA bytes

    REM Run the conversion
    echo   Converting...
    uv run heic_to_jpg.py "test_images/%%~nxF" >nul 2>&1

    if %errorLevel% neq 0 (
        echo   [FAIL] Conversion failed
        set /a FAIL_COUNT+=1
        echo.
        goto :next_file
    )

    REM Check if output was created
    if not exist "test_images\%%~nF.jpg" (
        echo   [FAIL] Output file not created
        set /a FAIL_COUNT+=1
        echo.
        goto :next_file
    )

    REM Get JPG dimensions
    for /f "tokens=1,2,3 delims=," %%A in ('uv run test_tools/verify_image.py "test_images/%%~nF.jpg"') do (
        set JPG_WIDTH=%%A
        set JPG_HEIGHT=%%B
        set JPG_FORMAT=%%C
    )

    if errorlevel 1 (
        echo   [FAIL] Could not read JPG metadata
        set /a FAIL_COUNT+=1
        echo.
        goto :next_file
    )

    echo   Output: !JPG_WIDTH!x!JPG_HEIGHT! !JPG_FORMAT!
    for %%A in ("test_images\%%~nF.jpg") do echo   Size: %%~zA bytes

    REM Compare dimensions
    if "!HEIC_WIDTH!"=="!JPG_WIDTH!" if "!HEIC_HEIGHT!"=="!JPG_HEIGHT!" (
        echo   [PASS] Dimensions match
        set /a PASS_COUNT+=1
    ) else (
        echo   [FAIL] Dimension mismatch: !HEIC_WIDTH!x!HEIC_HEIGHT! to !JPG_WIDTH!x!JPG_HEIGHT!
        set /a FAIL_COUNT+=1
    )

    REM Clean up unless --keep flag is set
    if not "%1"=="--keep" (
        del "test_images\%%~nF.jpg"
    )

    echo.

    :next_file
)

echo ========================================
echo Test Results
echo ========================================
echo Total: %TEST_COUNT%
echo Passed: %PASS_COUNT%
echo Failed: %FAIL_COUNT%
echo ========================================

if %FAIL_COUNT% gtr 0 (
    echo.
    echo Some tests failed!
    exit /b 1
)

echo.
echo All tests passed!
echo.
echo Run 'test.bat --keep' to keep output files
