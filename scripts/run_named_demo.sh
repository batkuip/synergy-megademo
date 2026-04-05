#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEMO_ARG="${1:?usage: run_named_demo.sh <demo-name> [hatari-args...]}"
shift

eval "$("${ROOT_DIR}/scripts/resolve_demo.sh" "${DEMO_ARG}")"

if [[ ! -f "${OUTPUT_PRG_ABS}" ]]; then
  "${ROOT_DIR}/scripts/build_named_demo.sh" "${DEMO_ARG}" 1
fi

if [[ -z "${HATARI_MEMSIZE:-}" ]]; then
  export HATARI_MEMSIZE=4
fi

if [[ "${CANONICAL_DEMO}" == "polygon" ]]; then
  if [[ -z "${HATARI_MACHINE:-}" ]]; then
    export HATARI_MACHINE=ste
  fi
  if [[ -z "${HATARI_TOS_IMAGE:-}" ]]; then
    if [[ -f "${ROOT_DIR}/TOS_162.img" ]]; then
      export HATARI_TOS_IMAGE="${ROOT_DIR}/TOS_162.img"
    elif [[ -f "${ROOT_DIR}/Tos_162.img" ]]; then
      export HATARI_TOS_IMAGE="${ROOT_DIR}/Tos_162.img"
    fi
  fi
fi

exec "${ROOT_DIR}/scripts/run_demo.sh" "${OUTPUT_PRG_ABS}" "${HATARI_DIR_ABS}" "$@"
