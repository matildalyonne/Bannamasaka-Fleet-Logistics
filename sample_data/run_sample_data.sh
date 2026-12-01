#!/bin/bash
# run_sample_data.sh - loads the sample data, running every file as the login it is meant for.
# Usage:   HOST=127.0.0.1 PORT=3306 ./run_sample_data.sh
# Needs a FRESH bfl database that has had: tables, constraints, triggers, views, procedures,
# update.sql, users.sql, monitoring.sql (in that order). Stops at the first failing file.
HOST=${HOST:-127.0.0.1}
PORT=${PORT:-3306}
LOG=${LOG:-sample_data_load.log}
cd "$(dirname "$0")" || exit 1
read -rsp "MySQL root password (just press Enter if root has none): " ROOTPW; echo
: > "$LOG"
steps=0
while IFS=, read -r kind login pw bind arg; do
  [ "$kind" = "kind" ] || [ -z "$kind" ] && continue
  [ "$pw" = "-" ] && pw=""
  [ "$login" = "root" ] && pw="$ROOTPW"
  bindopt=(); [ "$bind" != "-" ] && bindopt=(--bind-address="$bind")
  echo "== $kind $login $arg" >> "$LOG"
  if [ "$kind" = "pwchange" ]; then
    MYSQL_PWD="$pw" mysql -h "$HOST" -P "$PORT" -u "$login" "${bindopt[@]}" --connect-expired-password \
      -e "ALTER USER USER() IDENTIFIED BY '$arg' REPLACE '$pw'" >> "$LOG" 2>&1
  else
    MYSQL_PWD="$pw" mysql -h "$HOST" -P "$PORT" -u "$login" "${bindopt[@]}" --database bfl < "$arg" >> "$LOG" 2>&1
  fi
  if [ $? -ne 0 ]; then echo "FAILED: $kind $login $arg  (details in $LOG)"; tail -5 "$LOG"; exit 1; fi
  steps=$((steps+1))
  echo "ok  $login  ${arg}"
done < manifest.csv
echo "Done: $steps steps. Output of every step is in $LOG"
