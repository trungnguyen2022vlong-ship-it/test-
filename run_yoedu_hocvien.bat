@echo off
cd /d %~dp0

call mvn test -Dcucumber.filter.tags="@hocvien" > mvn_yoedu_hocvien_output.log 2>&1
set TEST_EXIT_CODE=%ERRORLEVEL%

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\update_yoedu_excel_results.ps1" >> mvn_yoedu_hocvien_output.log 2>&1
if ERRORLEVEL 1 exit /b %ERRORLEVEL%

exit /b %TEST_EXIT_CODE%
