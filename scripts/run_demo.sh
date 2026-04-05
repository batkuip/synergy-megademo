#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUTPUT_PRG="${1:?usage: run_demo.sh <output-prg> [hatari-dir]}"
HATARI_DIR_ARG="${2:-}"
shift $(( $# >= 2 ? 2 : $# >= 1 ? 1 : 0 ))

if [[ "${OUTPUT_PRG}" != /* ]]; then
  OUTPUT_PRG="${ROOT_DIR}/${OUTPUT_PRG}"
fi
OUTPUT_PRG="$(cd "$(dirname "${OUTPUT_PRG}")" && pwd)/$(basename "${OUTPUT_PRG}")"

if [[ ! -f "${OUTPUT_PRG}" ]]; then
  echo "Missing PRG: ${OUTPUT_PRG}" >&2
  exit 1
fi

if [[ -n "${HATARI_DIR_ARG}" ]]; then
  if [[ "${HATARI_DIR_ARG}" = /* ]]; then
    HATARI_DIR="${HATARI_DIR_ARG}"
  else
    HATARI_DIR="${ROOT_DIR}/${HATARI_DIR_ARG}"
  fi
else
  HATARI_DIR="$(dirname "${OUTPUT_PRG}")/hatari-hd"
fi

TOS_IMAGE="${HATARI_TOS_IMAGE:-${ROOT_DIR}/Tos_104.img}"
HATARI_MACHINE="${HATARI_MACHINE:-st}"
PROGRAM_NAME="$(basename "${OUTPUT_PRG}")"
HATARI_PRG="${HATARI_DIR}/${PROGRAM_NAME}"
HATARI_LOG="$(dirname "${OUTPUT_PRG}")/hatari.log"
HATARI_AUTO_DIR="${HATARI_DIR}/AUTO"
HATARI_MEMSIZE="${HATARI_MEMSIZE:-4}"
EXTRA_HATARI_ARGS=()

if [[ -n "${HATARI_EXTRA_ARGS:-}" ]]; then
  # Split like normal shell words so callers can pass extra Hatari flags through env.
  read -r -a EXTRA_HATARI_ARGS <<< "${HATARI_EXTRA_ARGS}"
fi

if [[ ! -f "${TOS_IMAGE}" ]]; then
  echo "Missing TOS image: ${TOS_IMAGE}" >&2
  exit 1
fi

mkdir -p "${HATARI_DIR}"
mkdir -p "${HATARI_AUTO_DIR}"
cp "${OUTPUT_PRG}" "${HATARI_PRG}"

exec hatari \
  --machine "${HATARI_MACHINE}" \
  --memsize "${HATARI_MEMSIZE}" \
  --confirm-quit false \
  --fast-boot true \
  --natfeats 1 \
  --tos "${TOS_IMAGE}" \
  --harddrive "${HATARI_DIR}" \
  --auto "C:\\${PROGRAM_NAME}" \
  --log-file "${HATARI_LOG}" \
  ${EXTRA_HATARI_ARGS+"${EXTRA_HATARI_ARGS[@]}"} \
  "$@"
