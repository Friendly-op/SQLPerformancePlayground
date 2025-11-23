@echo off
echo ----------------------------------------
echo  SQL PERFORMANCE PLAYGROUND - INIT DATA
echo ----------------------------------------

cd /d %~dp0

sqlcmd -S localhost -d SqlPerformancePlayground -i 00_init_all.sql

echo.
echo ✔ ALL SEED SCRIPTS COMPLETED
echo ----------------------------------------
pause
