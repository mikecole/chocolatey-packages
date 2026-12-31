@echo off
call refreshenv >nul
cls
cd /d %TEMP%
(echo country,amount&echo Norway,120&echo Japan,80&echo Norway,45&echo Brazil,200&echo Japan,15)>sales.csv
echo ^> type sales.csv
type sales.csv
echo.
echo ^> q -H -d , "SELECT country, COUNT(*), SUM(amount) FROM sales.csv GROUP BY country"
q -H -d , "SELECT country, COUNT(*), SUM(amount) FROM sales.csv GROUP BY country"
echo.
q --version
pause
