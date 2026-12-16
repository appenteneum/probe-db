#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
docker rm -f motorkin-10-web motorkin-10-db >/dev/null 2>&1 || true
docker build --build-arg VERSION=2.0 -t motorkin-10/probe:2.0 .
docker volume create motorkin-10-data
docker run -d --name motorkin-10-db -p 8032:3306 \
  -e MARIADB_ROOT_PASSWORD=lab -e MARIADB_DATABASE=lab \
  -v motorkin-10-data:/var/lib/mysql mariadb:11
docker run -d --name motorkin-10-web -p 8030:5010 \
  --add-host host.docker.internal:host-gateway \
  -e DATABASE_URL=mysql://root:lab@host.docker.internal:8032/lab \
  motorkin-10/probe:2.0
SECONDS=0
until curl -sfm 3 localhost:8030/notes >/dev/null; do
  if [ "$SECONDS" -ge 60 ]; then
    echo "База данных не готова за 60 секунд" >&2
    exit 1
  fi
  sleep 2
done
curl -fsS localhost:8030/notes
