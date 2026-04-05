#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEMO_ARG="${1:?usage: build_named_demo.sh <demo-name> [system-mode]}"
SYSTEM_MODE="${2:-1}"

eval "$("${ROOT_DIR}/scripts/resolve_demo.sh" "${DEMO_ARG}")"

if [[ -n "${OUTPUT_DIR_ARG}" ]]; then
  exec "${ROOT_DIR}/scripts/build_demo.sh" "${SOURCE_PATH}" "${SYSTEM_MODE}" "${OUTPUT_DIR_ARG}" "${OUTPUT_NAME}"
fi

exec "${ROOT_DIR}/scripts/build_demo.sh" "${SOURCE_PATH}" "${SYSTEM_MODE}" "" "${OUTPUT_NAME}"
