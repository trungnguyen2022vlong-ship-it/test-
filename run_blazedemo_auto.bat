@echo off
cd /d %~dp0

call mvn test -Dcucumber.filter.tags="@blazedemo"
set TEST_EXIT_CODE=%ERRORLEVEL%

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\update_blazedemo_excel_results.ps1"
if ERRORLEVEL 1 exit /b %ERRORLEVEL%

exit /b %TEST_EXIT_CODE%
