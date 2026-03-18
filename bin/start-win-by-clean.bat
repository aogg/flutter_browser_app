cd /d "%~dp0"
cd ..
set PATH=%PATH%;%~dp0

:: 终止可能占用 build 目录的进程
taskkill /f /im cmake.exe 2>nul
taskkill /f /im MSBuild.exe 2>nul
taskkill /f /im dart.exe 2>nul

:: 强制删除 build 和 .dart_tool 目录
if exist build rmdir /s /q build 2>nul
if exist .dart_tool rmdir /s /q .dart_tool 2>nul

call flutter clean

echo "开始启动"
call flutter run -d windows