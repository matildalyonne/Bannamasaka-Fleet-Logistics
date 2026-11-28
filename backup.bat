@echo off
setlocal EnableExtensions
rem =====================================================================
rem  backup.bat - bfl backups (Windows)
rem
rem  backup.bat full      weekly   : full logical dump (data, procedures, triggers, views)
rem                                  + accounts and grants, encrypted
rem  backup.bat incr      daily    : new binary-log files since the last full (the increments)
rem  backup.bat physical  every 14 days : stops MySQL, copies the data folder, starts MySQL
rem  backup.bat prune     weekly   : deletes backups older than KEEP_DAYS, chain-safe
rem
rem  ONE-TIME SETUP (as the Windows user that will run the scheduled tasks):
rem   1. Run users.sql. It prints a random password for 'backup_svc'.
rem   2. Store that login so no password sits in this file:
rem        mysql_config_editor set --login-path=bfl_backup --host=localhost --user=backup_svc --password
rem   3. Set the encryption passphrase (long, and keep a copy somewhere safe or the
rem      backups cannot be opened):   setx BFL_BACKUP_KEY "your long passphrase"
rem      then open a NEW command window so it takes effect.
rem   4. Fix the SETTINGS below, then run each mode once by hand and check the log.
rem   5. Schedule (run in an Administrator window; -rp * asks for the Windows password):
rem        schtasks /create /tn "bfl full"     /tr "C:\bfl\backup.bat full"     /sc weekly /d SUN /st 01:00 /ru %USERNAME% /rp * /rl HIGHEST
rem        schtasks /create /tn "bfl incr"     /tr "C:\bfl\backup.bat incr"     /sc daily /st 02:00 /ru %USERNAME% /rp * /rl HIGHEST
rem        schtasks /create /tn "bfl physical" /tr "C:\bfl\backup.bat physical" /sc daily /mo 14 /st 03:00 /ru %USERNAME% /rp * /rl HIGHEST
rem        schtasks /create /tn "bfl prune"    /tr "C:\bfl\backup.bat prune"    /sc weekly /d SUN /st 04:00 /ru %USERNAME% /rp * /rl HIGHEST
rem
rem  WHY ADMINISTRATOR: only the physical backup needs it (to stop and start the MySQL
rem  service). The database login 'backup_svc' itself stays read-only.
rem
rem  RESTORE (disaster):
rem   1. Extract the newest full_*.7z with 7-Zip (it asks for the passphrase).
rem   2. mysql -u root -p < bfl_full_<stamp>.sql
rem      The first lines of that file hold the binary-log name and position the dump was taken at.
rem   3. Apply what happened since: extract the incr_*.7z files made after that full and run
rem        mysqlbinlog --start-position=<position from step 2> binlog.000005 binlog.000006 ... | mysql -u root -p
rem      (add --stop-datetime="2026-11-27 14:00:00" to stop just before a mistake).
rem   4. Accounts and grants: mysql -u root -p mysql < accounts_<stamp>.sql   then   FLUSH PRIVILEGES;
rem   5. Physical backup: stop the service, replace the data folder with the copy, start the service.
rem  TEST A RESTORE EVERY MONTH into a scratch schema, or you do not know the backups work.
rem
rem  NOTE: --source-data needs MySQL 8.0.26 or newer. On an older 8.0 use --master-data=2.
rem =====================================================================

rem ---------------- SETTINGS (edit) ----------------
set "MYSQL_BIN=C:\Program Files\MySQL\MySQL Server 8.0\bin"
set "SERVICE=MySQL80"
set "DATADIR=C:\ProgramData\MySQL\MySQL Server 8.0\Data"
set "CONFIG_FILE=C:\ProgramData\MySQL\MySQL Server 8.0\my.ini"
set "BACKUP_DIR=D:\bfl_backups"
set "OFFSITE_DIR=%USERPROFILE%\My Drive\bfl_backups"
set "SEVENZIP=C:\Program Files\7-Zip\7z.exe"
set "LOGIN_PATH=bfl_backup"
set "KEEP_DAYS=60"
rem OFFSITE_DIR is a folder inside Google Drive for desktop. Clear it (set "OFFSITE_DIR=") to skip offsite copies.
rem ---------------------------------------------------

set "MODE=%~1"
if "%MODE%"=="" goto usage
for /f %%i in ('powershell -NoProfile -Command "Get-Date -Format yyyyMMdd_HHmmss"') do set "STAMP=%%i"
if not exist "%BACKUP_DIR%" mkdir "%BACKUP_DIR%"
set "LOG=%BACKUP_DIR%\backup.log"
set "WORK=%BACKUP_DIR%\work"

if "%BFL_BACKUP_KEY%"=="" echo BFL_BACKUP_KEY is not set. See setup step 3.& exit /b 1
if not exist "%SEVENZIP%" echo 7-Zip not found at %SEVENZIP%& exit /b 1

call :log START %MODE%
if /i "%MODE%"=="full"     goto full
if /i "%MODE%"=="incr"     goto incr
if /i "%MODE%"=="physical" goto physical
if /i "%MODE%"=="prune"    goto prune
goto usage

:full
if exist "%WORK%" rmdir /s /q "%WORK%"
mkdir "%WORK%"
"%MYSQL_BIN%\mysqldump.exe" --login-path=%LOGIN_PATH% --single-transaction --routines --triggers --events --no-tablespaces --source-data=2 --databases bfl --result-file="%WORK%\bfl_full_%STAMP%.sql"
if errorlevel 1 goto fail
"%MYSQL_BIN%\mysqldump.exe" --login-path=%LOGIN_PATH% --single-transaction --no-tablespaces --result-file="%WORK%\accounts_%STAMP%.sql" mysql user db tables_priv columns_priv procs_priv global_grants role_edges default_roles password_history proxies_priv
if errorlevel 1 goto fail
set "SUBDIR=full"
set "ARCHIVE=full_%STAMP%.7z"
call :pack "%WORK%\*.sql"
if errorlevel 1 goto fail
goto done

:incr
if exist "%WORK%" rmdir /s /q "%WORK%"
mkdir "%WORK%\binlogs"
"%MYSQL_BIN%\mysqladmin.exe" --login-path=%LOGIN_PATH% flush-logs
if errorlevel 1 goto fail
rem copy the closed binary logs written since the newest full backup (the newest file is still being written, so it is skipped)
powershell -NoProfile -Command "$ref=(Get-ChildItem '%BACKUP_DIR%\full' -Filter *.7z -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 1).LastWriteTime; if (-not $ref) { $ref=[datetime]::MinValue }; Get-ChildItem '%DATADIR%' -Filter 'binlog.0*' | Sort-Object Name | Select-Object -SkipLast 1 | Where-Object { $_.LastWriteTime -ge $ref } | Copy-Item -Destination '%WORK%\binlogs'"
if errorlevel 1 goto fail
dir /b "%WORK%\binlogs\*" >nul 2>&1
if errorlevel 1 call :log nothing new to back up& rmdir /s /q "%WORK%"& goto done
set "SUBDIR=incr"
set "ARCHIVE=incr_%STAMP%.7z"
call :pack "%WORK%\binlogs\*"
if errorlevel 1 goto fail
goto done

:physical
if exist "%WORK%" rmdir /s /q "%WORK%"
mkdir "%WORK%"
net stop %SERVICE% >nul
if errorlevel 1 goto fail
robocopy "%DATADIR%" "%WORK%\data" /E /COPY:DAT /R:2 /W:5 /NFL /NDL /NJH /NJS >nul
set "RC=%errorlevel%"
net start %SERVICE% >nul
if %RC% GEQ 8 goto fail
if defined CONFIG_FILE copy /y "%CONFIG_FILE%" "%WORK%\" >nul
set "SUBDIR=physical"
set "ARCHIVE=physical_%STAMP%.7z"
call :pack "%WORK%\*"
if errorlevel 1 goto fail
goto done

:prune
rem keeps the 2 newest full and physical backups no matter how old; deletes older ones past KEEP_DAYS;
rem deletes increments only when they are older than the oldest full backup still kept
powershell -NoProfile -Command "foreach ($base in '%BACKUP_DIR%','%OFFSITE_DIR%') { if (-not $base) { continue }; $cut=(Get-Date).AddDays(-%KEEP_DAYS%); foreach ($t in 'full','physical') { $d=Join-Path $base $t; if (Test-Path $d) { Get-ChildItem $d -Filter *.7z | Sort-Object LastWriteTime -Descending | Select-Object -Skip 2 | Where-Object { $_.LastWriteTime -lt $cut } | Remove-Item -Force } }; $f=Join-Path $base 'full'; $i=Join-Path $base 'incr'; if ((Test-Path $f) -and (Test-Path $i)) { $oldest=(Get-ChildItem $f -Filter *.7z | Sort-Object LastWriteTime | Select-Object -First 1).LastWriteTime; if ($oldest) { Get-ChildItem $i -Filter *.7z | Where-Object { $_.LastWriteTime -lt $oldest } | Remove-Item -Force } } }"
if errorlevel 1 goto fail
goto done

rem ---------------- helpers ----------------
:pack
if not exist "%BACKUP_DIR%\%SUBDIR%" mkdir "%BACKUP_DIR%\%SUBDIR%"
"%SEVENZIP%" a -t7z -mhe=on "-p%BFL_BACKUP_KEY%" "%BACKUP_DIR%\%SUBDIR%\%ARCHIVE%" %1 >nul
if errorlevel 1 exit /b 1
if exist "%WORK%" rmdir /s /q "%WORK%"
if defined OFFSITE_DIR call :offsite
exit /b %errorlevel%

:offsite
if not exist "%OFFSITE_DIR%\%SUBDIR%" mkdir "%OFFSITE_DIR%\%SUBDIR%"
copy /y "%BACKUP_DIR%\%SUBDIR%\%ARCHIVE%" "%OFFSITE_DIR%\%SUBDIR%\" >nul
exit /b %errorlevel%

:log
echo %date% %time% %* >> "%LOG%"
exit /b 0

:usage
echo Usage: backup.bat full ^| incr ^| physical ^| prune
exit /b 1

:fail
call :log FAILED %MODE%
echo FAILED %MODE% - see %LOG%
exit /b 1

:done
call :log OK %MODE%
exit /b 0
