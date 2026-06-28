@echo off
cd /d %~dp0
mvn test -Dcucumber.filter.tags="@blazedemo" > mvn_blazedemo_output.log 2>&1
