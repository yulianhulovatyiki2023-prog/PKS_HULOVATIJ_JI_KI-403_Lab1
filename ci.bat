@echo off
rem Складання та тестування проєкту (Windows). Викликається з GitHub Actions.
cd /d "%~dp0"

cmake -S . -B build
if errorlevel 1 exit /b 1
cmake --build build --config Release
if errorlevel 1 exit /b 1
ctest --test-dir build --output-on-failure -C Release
if errorlevel 1 exit /b 1
build\Release\hello.exe
if errorlevel 1 exit /b 1
