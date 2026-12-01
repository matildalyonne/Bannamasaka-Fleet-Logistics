@echo off
setlocal EnableExtensions
rem =====================================================================
rem  run_sample_data.bat - loads the sample data, running every file as the login it is for.
rem  Reads manifest.csv (kind,login,password,bind,arg) one line at a time.
rem
rem  Needs a FRESH bfl database that has had: tables, constraints, triggers, views, procedures,
rem  update.sql, users.sql, monitoring.sql (in that order). Stops at the first failing file.
rem  Optional settings (set before running):  MYSQL_BIN, HOST, PORT
rem  NOTE: written for Windows but not run on Windows by the author; try it on a throwaway database first.
rem =====================================================================
if "%MYSQL_BIN%"=="" set "MYSQL_BIN=C:\Program Files\MySQL\MySQL Server 8.0\bin"
if "%HOST%"=="" set "HOST=127.0.0.1"
if "%PORT%"=="" set "PORT=3306"
cd /d "%~dp0"
set "LOG=%~dp0sample_data_load.log"
type nul > "%LOG%"
set "FAIL="
set "STEPS=0"
set /p ROOTPW=MySQL root password (press Enter if root has none): 

for /f "usebackq skip=1 tokens=1-5 delims=," %%a in ("manifest.csv") do call :step "%%a" "%%b" "%%c" "%%d" "%%e"

if defined FAIL (
  echo.
  echo FAILED at: %FAIL%
  echo See %LOG% for the error.
  exit /b 1
)
echo.
echo Done: %STEPS% steps. The output of every step is in %LOG%
exit /b 0

:step
if defined FAIL goto :eof
set "KIND=%~1"
set "LOGIN=%~2"
set "PW=%~3"
set "BIND=%~4"
set "ARG=%~5"
if "%PW%"=="-" set "PW="
if /i "%LOGIN%"=="root" set "PW=%ROOTPW%"
set "BINDOPT="
if not "%BIND%"=="-" set "BINDOPT=--bind-address=%BIND%"
set "MYSQL_PWD=%PW%"
echo == %KIND% %LOGIN% %ARG%>>"%LOG%"
if /i "%KIND%"=="pwchange" goto :pwchange
"%MYSQL_BIN%\mysql.exe" -h %HOST% -P %PORT% -u %LOGIN% %BINDOPT% --database bfl < "%ARG%" >> "%LOG%" 2>&1
goto :after
:pwchange
"%MYSQL_BIN%\mysql.exe" -h %HOST% -P %PORT% -u %LOGIN% %BINDOPT% --connect-expired-password -e "ALTER USER USER() IDENTIFIED BY '%ARG%' REPLACE '%PW%'" >> "%LOG%" 2>&1
:after
if errorlevel 1 set "FAIL=%KIND% %LOGIN% %ARG%" & goto :eof
set /a STEPS+=1
echo ok  %LOGIN%  %ARG%
goto :eof
