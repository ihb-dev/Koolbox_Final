@echo off
echo ====================================================================
echo   KOOLBOX LOCAL TESTING ENVIRONMENT
echo ====================================================================
echo.
echo This script:
echo   1. Installs functions dependencies
echo   2. Builds TypeScript functions
echo   3. Starts Firebase Emulator Suite (Auth+Firestore+Functions+Storage)
echo.
echo ====================================================================
echo.
cd /d %~dp0\customer\functions

echo [1/3] Installing functions dependencies...
call npm install
echo.
echo [2/3] Building TypeScript functions...
call npm run build
echo.
echo [3/3] Starting Firebase Emulator Suite...
echo.
echo   Auth       : http://127.0.0.1:9099
echo   Firestore  : http://127.0.0.1:8180
echo   Functions  : http://127.0.0.1:5001
echo   Storage    : http://127.0.0.1:9199
echo.
echo   Press Ctrl+C to stop all emulators.
echo.
call firebase emulators:start --only auth,firestore,functions,storage --project demo-koolbox
echo.
echo Emulators stopped.
pause
