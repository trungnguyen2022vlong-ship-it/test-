@echo off
cd /d %~dp0
mvn test -Dcucumber.filter.tags="@yoeduapi" -Dcucumber.execution.dry-run=true > mvn_dry_run_yoedu_api_output.log 2>&1
