#!/bin/sh
set -eu
LMS_APP_USER="${LMS_APP_USER:-lms_app}"
psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" \
  --set=app_password="$LMS_APP_PASSWORD" --set=app_username="$LMS_APP_USER" <<'SQL'
CREATE ROLE :"app_username" LOGIN PASSWORD :'app_password' NOSUPERUSER NOCREATEDB NOCREATEROLE NOINHERIT NOBYPASSRLS;
GRANT CONNECT ON DATABASE lms TO :"app_username";
GRANT USAGE ON SCHEMA public TO :"app_username";
SQL
