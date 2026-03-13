@echo off
echo Building Windows application...
set PATH=%PATH%;%~dp0
flutter build windows --release
echo Build complete!
pause
