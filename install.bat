@echo off
REM HEIC to JPG Converter - Installation Script
REM This script installs the converter and adds it to the Windows context menu

echo ========================================
echo HEIC to JPG Converter - Installer
echo ========================================
echo.

REM Check for administrator privileges
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo ERROR: This installer requires administrator privileges.
    echo Please right-click this file and select "Run as administrator"
    echo.
    pause
    exit /b 1
)

REM Get the directory where this script is located
set "INSTALL_DIR=%~dp0"
set "INSTALL_DIR=%INSTALL_DIR:~0,-1%"

echo Installing to: %INSTALL_DIR%
echo.

REM Check if uv is installed
echo Checking for uv installation...
uv --version >nul 2>&1
if %errorLevel% neq 0 (
    echo uv is not installed. Installing uv...
    echo.
    powershell -ExecutionPolicy ByPass -c "irm https://astral.sh/uv/install.ps1 | iex"

    if %errorLevel% neq 0 (
        echo ERROR: Failed to install uv.
        echo Please install uv manually from https://docs.astral.sh/uv/
        echo.
        pause
        exit /b 1
    )

    REM Refresh PATH
    call refreshenv >nul 2>&1

    echo uv installed successfully.
    echo.
)

uv --version
echo.

REM Create registry entries for context menu
echo Adding context menu entry to Windows Explorer...

REM Escape backslashes for registry
set "SCRIPT_PATH=%INSTALL_DIR%\heic_to_jpg.py"
set "ESCAPED_PATH=%SCRIPT_PATH:\=\\%"

REM Create temporary registry file
set "REG_FILE=%TEMP%\heic_converter_install.reg"

(
echo Windows Registry Editor Version 5.00
echo.
echo ; Use SystemFileAssociations for Windows 11 compatibility
echo [HKEY_CLASSES_ROOT\SystemFileAssociations\.heic\shell\ConvertToJPG]
echo @="Convert to JPG"
echo "Icon"="imageres.dll,-70"
echo.
echo [HKEY_CLASSES_ROOT\SystemFileAssociations\.heic\shell\ConvertToJPG\command]
echo @="cmd /c \"uv run pythonw \"%ESCAPED_PATH%\" \"%%%%1\"\""
echo.
echo ; Also add for uppercase .HEIC
echo [HKEY_CLASSES_ROOT\SystemFileAssociations\.HEIC\shell\ConvertToJPG]
echo @="Convert to JPG"
echo "Icon"="imageres.dll,-70"
echo.
echo [HKEY_CLASSES_ROOT\SystemFileAssociations\.HEIC\shell\ConvertToJPG\command]
echo @="cmd /c \"uv run pythonw \"%ESCAPED_PATH%\" \"%%%%1\"\""
) > "%REG_FILE%"

REM Import the registry file
regedit /s "%REG_FILE%"

if %errorLevel% neq 0 (
    echo.
    echo ERROR: Failed to add registry entries.
    echo.
    pause
    exit /b 1
)

REM Clean up temporary file
del "%REG_FILE%"

echo.
echo ========================================
echo Installation completed successfully!
echo ========================================
echo.
echo You can now right-click any .heic file in Windows Explorer
echo and select "Convert to JPG" from the context menu.
echo.
echo To uninstall, run uninstall.bat as administrator.
echo.
pause
