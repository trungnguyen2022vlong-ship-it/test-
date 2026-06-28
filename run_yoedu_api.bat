@echo off
cd /d %~dp0

echo WARNING: @yoeduapi can update/delete real YoEdu data.
set /p CONFIRM=Type YES to continue: 
if /I not "%CONFIRM%"=="YES" exit /b 1

call mvn test -Dcucumber.filter.tags="@yoeduapi" > mvn_yoedu_api_output.log 2>&1
set TEST_EXIT_CODE=%ERRORLEVEL%

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\update_yoedu_excel_results.ps1" >> mvn_yoedu_api_output.log 2>&1
if ERRORLEVEL 1 exit /b %ERRORLEVEL%

exit /b %TEST_EXIT_CODE%
