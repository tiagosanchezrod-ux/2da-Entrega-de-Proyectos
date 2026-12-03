#!/bin/sh
# Runs inside the "runner" container. No input needed; exits non-zero on any error.
set -eu
export PGCLIENTENCODING=UTF8
PSQL="psql -X -q -v ON_ERROR_STOP=1"

echo "== Waiting for the database"
i=0
until psql -X -q -At -c "SELECT 1 FROM recepciones LIMIT 1" >/dev/null 2>&1; do
  i=$((i+1))
  if [ "$i" -gt 60 ]; then echo "Database not ready after 120 s" >&2; exit 1; fi
  sleep 2
done

echo
echo "== 1. Normalized schema and migrated data"
$PSQL -c "SELECT 'donantes' AS tabla, COUNT(*) AS filas FROM donantes UNION ALL SELECT 'recepciones', COUNT(*) FROM recepciones"
$PSQL -c "SELECT to_regclass('recepciones_planas') IS NULL AS tabla_plana_retirada"

echo "== 2. Relational algebra queries (Part 2), in order"
for f in /practica6-8/consultas/*.sql; do
  echo
  echo "---------- $(basename "$f")"
  awk '/^--/ { sub(/^-- ?/, ""); print; next } NF { exit }' "$f"
  $PSQL -f "$f"
done

echo
echo "== 3. RelaX group regenerated from the database"
$PSQL -At -f /practica6-8/relax/exportar-grupo.sql -o /practica6-8/relax/grupo.txt
grep -q '^donantes = {' /practica6-8/relax/grupo.txt
grep -q '^recepciones = {' /practica6-8/relax/grupo.txt
cat /practica6-8/relax/grupo.txt
echo
echo "== Done: all steps finished without errors"
