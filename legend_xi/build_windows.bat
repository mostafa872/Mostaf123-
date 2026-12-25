@echo off
echo ============================================
echo   LEGEND XI - Windows 64-bit Export Builder
echo ============================================
if not exist "build" mkdir build
godot4 --headless --path . --export-release "Windows Desktop" "build\LEGEND_XI.exe"
if %ERRORLEVEL% EQU 0 (
    echo [OK] Export completed: build\LEGEND_XI.exe
) else (
    echo [NOTE] Make sure Godot 4.3+ and Windows Desktop export templates are installed.
)
pause
