@echo off
cd /d %~dp0
mvn test -Dcucumber.filter.tags="@hocvien" -Dcucumber.execution.dry-run=true > mvn_dry_run_yoedu_hocvien_output.log 2>&1
