@echo off
cd /d %~dp0
mvn test > mvn_output.log 2>&1
