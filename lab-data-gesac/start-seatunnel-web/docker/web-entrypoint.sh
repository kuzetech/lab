#!/usr/bin/env bash
set -euo pipefail
mysql_args=(--host="$WEB_DB_HOST" --port="$WEB_DB_PORT" --user="$WEB_DB_USER" --database="$WEB_DB_NAME")
tables=$(MYSQL_PWD="$WEB_DB_PASSWORD" mysql "${mysql_args[@]}" --batch --skip-column-names --execute="SHOW TABLES LIKE 'user_login_log'")
if [[ -z "$tables" ]]; then
  MYSQL_PWD="$WEB_DB_PASSWORD" mysql "${mysql_args[@]}" < "$SEATUNNEL_WEB_HOME/script/seatunnel_server_mysql.sql"
fi

mkdir -p "$SEATUNNEL_WEB_HOME/logs"
exec java -Xms128m -Xmx512m \
  -DSEATUNNEL_HOME="$SEATUNNEL_HOME" \
  -Dseatunnel-web.logs.path="$SEATUNNEL_WEB_HOME/logs" \
  -Dspring.config.location=classpath:application.yml \
  -cp "$SEATUNNEL_WEB_HOME/conf:$SEATUNNEL_WEB_HOME/libs/*:$SEATUNNEL_WEB_HOME/datasource/*" \
  org.apache.seatunnel.app.SeatunnelApplication
