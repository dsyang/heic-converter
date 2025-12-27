@echo off
REM HEIC to JPG Converter - Uninstallation Script
REM This script removes the converter from the Windows context menu

echo ========================================
echo HEIC to JPG Converter - Uninstaller
echo ========================================
echo.

REM Check for administrator privileges
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo ERROR: This uninstaller requires administrator privileges.
    echo Please right-click this file and select "Run as administrator"
    echo.
    pause
    exit /b 1
)

echo Removing context menu entry from Windows Explorer...
echo.

REM Create temporary registry file to remove entries
set "REG_FILE=%TEMP%\heic_converter_uninstall.reg"

(
echo Windows Registry Editor Version 5.00
echo.
echo ; Remove SystemFileAssociations entries
echo [-HKEY_CLASSES_ROOT\SystemFileAssociations\.heic\shell\ConvertToJPG]
echo [-HKEY_CLASSES_ROOT\SystemFileAssociations\.HEIC\shell\ConvertToJPG]
echo.
echo ; Remove old-style entries if present
echo [-HKEY_CLASSES_ROOT\.heic\shell\ConvertToJPG]
) > "%REG_FILE%"

REM Import the registry file
regedit /s "%REG_FILE%"

if %errorLevel% neq 0 (
    echo ERROR: Failed to remove registry entries.
    echo.
    pause
    exit /b 1
)

REM Clean up temporary file
del "%REG_FILE%"

echo ========================================
echo Uninstallation completed successfully!
echo ========================================
echo.
echo The "Convert to JPG" option has been removed from the
echo Windows Explorer context menu for .heic files.
echo.
echo Note: Python packages have NOT been uninstalled.
echo If you want to remove them, run:
echo   python -m pip uninstall pillow pillow-heif
echo.
pause
