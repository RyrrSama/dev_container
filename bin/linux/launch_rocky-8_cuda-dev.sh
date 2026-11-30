#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
pushd "${SCRIPT_DIR}/../.." >/dev/null

docker compose -f compose/base.yml -f compose/dev.override.yml -f compose/dev.volumes.yml -f compose/cuda.dev.yml -f compose/rocky8.cuda.dev.yml run --rm app "$@"

popd >/dev/null
