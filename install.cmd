@echo off
setlocal EnableExtensions

set "PROJECT=%~dp0"
set "APK=%PROJECT%releases\OlympusView-Android.apk"
set "ADB=adb"
set "PACKAGE=com.flynew.photomanager"
set "EXIT_CODE=1"
set "INSTALL_MODE=release"
if not "%~2"=="" goto :usage
if /I "%~1"=="--test" (
  set "INSTALL_MODE=test"
  set "APK=%PROJECT%releases\test\CameraWiFiManager-Test.apk"
) else if not "%~1"=="" goto :usage

if not exist "%APK%" (
  echo ========================================
  echo  Camera WiFi Manager - Install APK to device
  echo ========================================
  echo.
  echo ERROR: APK not found:
  echo   %APK%
  echo.
  echo Run build_release.cmd for a release or build_release.cmd --test for QA.
  goto :end
)

if /I "%INSTALL_MODE%"=="test" (
  powershell -NoProfile -Command "$ErrorActionPreference='Stop'; Set-Location -LiteralPath $env:PROJECT; $actual=git rev-parse --short HEAD; if ($LASTEXITCODE -ne 0) { throw 'Git HEAD unavailable' }; $built=(Get-Content -LiteralPath ($env:APK+'.commit') -Raw).Trim(); if ($built.Length -eq 40) { $actual=git rev-parse HEAD; if ($LASTEXITCODE -ne 0) { throw 'Git HEAD unavailable' } }; if ($actual -ne $built) { throw 'Test APK is stale. Run build_release.cmd --test again.' }; if ($built.Length -eq 40) { $line=(Get-Content -LiteralPath ($env:APK+'.sha256') -Raw).Trim(); $hash=(Get-FileHash -LiteralPath $env:APK -Algorithm SHA256).Hash; if ($line -ne ($hash+'  CameraWiFiManager-Test.apk')) { throw 'Test APK checksum mismatch' } }; Write-Host ('[verify] Test APK commit: '+$built)"
  if errorlevel 1 goto :end
)

where adb >nul 2>nul
if errorlevel 1 (
  if defined ANDROID_HOME if exist "%ANDROID_HOME%\platform-tools\adb.exe" (
    set "ADB=%ANDROID_HOME%\platform-tools\adb.exe"
  ) else if defined ANDROID_SDK_ROOT if exist "%ANDROID_SDK_ROOT%\platform-tools\adb.exe" (
    set "ADB=%ANDROID_SDK_ROOT%\platform-tools\adb.exe"
  ) else if exist "%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe" (
    set "ADB=%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe"
  ) else (
    echo ERROR: adb.exe was not found.
    echo Install Android Platform Tools or add adb to PATH.
    goto :end
  )
)

echo ========================================
echo  Camera WiFi Manager - Install APK to device
echo ========================================
echo.
echo APK:
echo   %APK%
echo.
echo Connected devices:
"%ADB%" devices
if errorlevel 1 (
  echo.
  echo ERROR: Failed to run adb.
  goto :end
)

echo.
echo Installing existing APK without clearing app data...
echo Finish or cancel active downloads before installation.
"%ADB%" install -r "%APK%"
if errorlevel 1 (
  echo.
  echo FAILED: APK installation failed.
  echo Check that the device is connected, USB debugging is enabled,
  echo and the installed app uses the same signing key.
  goto :end
)

echo.
echo Stopping old process after successful installation...
"%ADB%" shell am force-stop %PACKAGE% >nul 2>nul
echo.
echo Installed package version:
"%ADB%" shell dumpsys package %PACKAGE% | findstr /C:"versionCode=" /C:"versionName="
if errorlevel 1 (
  echo WARNING: Could not read installed version for %PACKAGE%.
)

echo.
echo Starting a fresh Camera WiFi Manager process...
"%ADB%" shell monkey -p %PACKAGE% -c android.intent.category.LAUNCHER 1 >nul 2>nul
if errorlevel 1 (
  echo WARNING: APK installed, but automatic launch failed.
  echo          Start Camera WiFi Manager manually on the device.
) else (
  timeout /t 1 /nobreak >nul
  echo Running process:
  "%ADB%" shell pidof %PACKAGE%
)

echo.
echo ========================================
echo  Done! APK installed and restarted.
echo ========================================

set "EXIT_CODE=0"
goto :end

:usage
echo Usage: install.cmd [--test]

:end
pause
endlocal & exit /b %EXIT_CODE%
