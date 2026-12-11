#!/usr/bin/env bash
# Runs the migrations and the SQL checks on a throwaway postgres:16 container.
#
#   bash supabase/tests/run_sql_checks.sh
#
# Needs Docker. The container is removed at the end, even when a check fails.
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
supabase="$(dirname "$here")"
name="tasky-sql-checks-$$"

cleanup() { docker rm -f "$name" >/dev/null 2>&1 || true; }
trap cleanup EXIT

docker run -d --name "$name" -e POSTGRES_PASSWORD=checks postgres:16 >/dev/null
for _ in $(seq 1 60); do
  docker exec "$name" pg_isready -U postgres -q 2>/dev/null && break
  sleep 1
done
sleep 1

psql() { docker exec -i "$name" psql -U postgres -d postgres -X "$@"; }

echo '== Supabase stand-ins'
psql -v ON_ERROR_STOP=1 -q <"$here/supabase_stubs.sql"

# init.sql grants application_count before creating it (fixed by the
# 20261212000000 migration). Allow exactly that error and nothing else.
echo '== migrations/20261210000000_init.sql'
init_log="$(psql -q <"$supabase/migrations/20261210000000_init.sql" 2>&1 || true)"
errors="$(grep 'ERROR' <<<"$init_log" || true)"
if [ -n "$errors" ] && grep -qv 'function public.application_count(text) does not exist' <<<"$errors"; then
  echo "$init_log"
  echo 'init.sql failed with an unexpected error.' >&2
  exit 1
fi
[ -n "$errors" ] && echo "   (known: $errors)"

echo '== seed.sql'
psql -v ON_ERROR_STOP=1 -q <"$supabase/seed.sql" >/dev/null

for file in "$supabase"/migrations/2026121200*.sql; do
  echo "== migrations/$(basename "$file")"
  psql -v ON_ERROR_STOP=1 -q <"$file"
done

echo '== checks'
psql -v ON_ERROR_STOP=1 -q -t <"$here/auth_users_checks.sql" 2>&1 \
  | sed -e 's/^\(psql:<stdin>:[0-9]*: \)\{0,1\}NOTICE:  /   /' | grep -v '^\s*$'
