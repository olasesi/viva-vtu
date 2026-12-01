#!/bin/bash

# This file is executed by the official MySQL image's init process. It may be
# sourced rather than executed, so keep it POSIX-friendly and avoid strict flags
# that would leak into the parent shell.

BASE_DB="${MYSQL_DATABASE:-viva_vtu}"
DB_USER="${MYSQL_USER:-viva}"
ROOT_PASSWORD="${MYSQL_ROOT_PASSWORD:-}"

run_sql() {
  mysql --protocol=socket -uroot -p"${ROOT_PASSWORD}" -e "$1"
}

# Each microservice owns a separate database. The MySQL image only grants the
# application user access to MYSQL_DATABASE, so grant access to each one here.
for suffix in auth billing analytics; do
  database="${BASE_DB}_${suffix}"
  run_sql "CREATE DATABASE IF NOT EXISTS \`${database}\`; GRANT ALL PRIVILEGES ON \`${database}\`.* TO '${DB_USER}'@'%';"
done

run_sql "FLUSH PRIVILEGES;"
