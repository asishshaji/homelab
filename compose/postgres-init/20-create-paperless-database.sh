#!/bin/bash
set -Eeuo pipefail

for value in "$PAPERLESS_DB_NAME" "$PAPERLESS_DB_USER"; do
    if [[ ! "$value" =~ ^[a-zA-Z_][a-zA-Z0-9_]*$ ]]; then
        echo "Invalid database or role name: $value" >&2
        exit 1
    fi
done

psql --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" --set=ON_ERROR_STOP=1 \
    --set=db_user="$PAPERLESS_DB_USER" --set=db_password="$PAPERLESS_DB_PASSWORD" <<'SQL'
SELECT format(
    'CREATE ROLE %I LOGIN PASSWORD %L',
    :'db_user',
    :'db_password'
)
WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = :'db_user')
\gexec

SELECT format(
    'ALTER ROLE %I PASSWORD %L',
    :'db_user',
    :'db_password'
)
\gexec
SQL

if ! psql --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" --tuples-only --no-align \
    --set=db_name="$PAPERLESS_DB_NAME" \
    --command='SELECT 1 FROM pg_database WHERE datname = :'db_name'' | grep -q 1; then
    createdb --username "$POSTGRES_USER" --owner "$PAPERLESS_DB_USER" "$PAPERLESS_DB_NAME"
fi
