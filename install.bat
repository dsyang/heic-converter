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

REM Check if Python is installed
echo Checking for Python installation...
python --version >nul 2>&1
if %errorLevel% neq 0 (
    echo ERROR: Python is not installed or not in PATH.
    echo Please install Python from https://www.python.org/
    echo Make sure to check "Add Python to PATH" during installation.
    echo.
    pause
    exit /b 1
)

python --version
echo.

REM Install required Python packages
echo Installing required Python packages...
python -m pip install --upgrade pip
python -m pip install -r "%INSTALL_DIR%\requirements.txt"

if %errorLevel% neq 0 (
    echo.
    echo ERROR: Failed to install Python dependencies.
    echo Please check your internet connection and try again.
    echo.
    pause
    exit /b 1
)

echo.
echo Python packages installed successfully.
echo.

REM Create registry entries for context menu
echo Adding context menu entry to Windows Explorer...

REM Escape backslashes for registry
set "SCRIPT_PATH=%INSTALL_DIR%\heic_to_jpg.py"
set "PYTHON_PATH=python"

REM Create temporary registry file
set "REG_FILE=%TEMP%\heic_converter_install.reg"

(
echo Windows Registry Editor Version 5.00
echo.
echo [HKEY_CLASSES_ROOT\.heic]
echo @="heicfile"
echo.
echo [HKEY_CLASSES_ROOT\.heic\shell]
echo.
echo [HKEY_CLASSES_ROOT\.heic\shell\ConvertToJPG]
echo @="Convert to JPG"
echo "Icon"="imageres.dll,-70"
echo.
echo [HKEY_CLASSES_ROOT\.heic\shell\ConvertToJPG\command]
) > "%REG_FILE%"

REM Add the command with properly escaped path
echo @="\"pythonw\" \"%SCRIPT_PATH%\" \"%%1\"" >> "%REG_FILE%"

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
