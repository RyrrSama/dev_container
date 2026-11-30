#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
pushd "${SCRIPT_DIR}/../.." >/dev/null

docker compose -f compose/base.yml -f compose/volumes.yml -f compose/cuda.runtime.yml -f compose/rocky8.cuda.runtime.yml run --rm app "$@"

popd >/dev/null
