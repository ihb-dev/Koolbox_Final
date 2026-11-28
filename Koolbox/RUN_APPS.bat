@echo off
echo ====================================================================
echo   KOOLBOX - Run Apps in Emulator Mode
echo ====================================================================
echo.
echo   Prerequisites: START_TESTING.bat must be running in another window.
echo.
echo   Choose which app to run:
echo   [1] Customer  (com.koolbox.customer)
echo   [2] Restaurant (com.koolbox.restaurant)
echo   [3] Driver    (com.koolbox.driver)
echo   [4] Admin Panel (web - Chrome)
echo.
set /p choice="Enter number (1-4): "

if "%choice%"=="1" (
    echo Running CUSTOMER app in emulator mode...
    cd /d %~dp0\customer
    flutter run --debug --dart-define=USE_EMULATORS=true
)
if "%choice%"=="2" (
    echo Running RESTAURANT app in emulator mode...
    cd /d %~dp0\restaurant
    flutter run --debug --dart-define=USE_EMULATORS=true
)
if "%choice%"=="3" (
    echo Running DRIVER app in emulator mode...
    cd /d %~dp0\driver
    flutter run --debug --dart-define=USE_EMULATORS=true
)
if "%choice%"=="4" (
    echo Running ADMIN PANEL in Chrome...
    cd /d %~dp0\admin_panel
    flutter run -d chrome --debug --dart-define=USE_EMULATORS=true
)
pause
