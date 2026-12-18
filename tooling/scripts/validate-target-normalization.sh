#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
CONTAINER="nexa-target-normalization-$$-$RANDOM"
cleanup() { docker rm -f "$CONTAINER" >/dev/null 2>&1 || true; }
trap cleanup EXIT

docker run --detach --rm --network none --name "$CONTAINER" \
  -e POSTGRES_PASSWORD=disposable-target-normalization postgres:18.4-alpine >/dev/null
ready=0
for _ in $(seq 1 40); do
  # The image starts a temporary socket-only server during initialization.
  # TCP readiness waits for the final PostgreSQL server.
  if docker exec "$CONTAINER" pg_isready -h 127.0.0.1 -U postgres >/dev/null 2>&1; then
    ready=1
    break
  fi
  sleep 1
done
test "$ready" -eq 1

docker exec -i "$CONTAINER" psql -U postgres -v ON_ERROR_STOP=1 -q \
  < "$ROOT_DIR/01-shared/data/master-target-relational-model.sql"
docker exec -i "$CONTAINER" psql -U postgres -v ON_ERROR_STOP=1 -q \
  < "$ROOT_DIR/tooling/scripts/validate-target-normalization.sql"
echo "TARGET NORMALIZATION SCOPE AND UNIQUENESS: PASS"
