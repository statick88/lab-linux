#!/usr/bin/env bash
# La tarea curricular Docker usa Compose v2 mediante `docker compose`.
set -euo pipefail

version="$(docker compose version --short)"
grep -Eq '^[0-9]+' <<<"$version"
echo 'docker_compose_cli_test: PASS'
