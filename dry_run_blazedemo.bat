@echo off
cd /d %~dp0
mvn test -Dcucumber.filter.tags="@blazedemo" -Dcucumber.execution.dry-run=true > mvn_dry_run_blazedemo_output.log 2>&1
