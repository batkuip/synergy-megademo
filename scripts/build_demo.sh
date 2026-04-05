#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SOURCE_ARG="${1:?usage: build_demo.sh <source-file> [system-mode] [output-dir] [output-name]}"
SYSTEM_MODE="${2:-1}"
OUTPUT_DIR_ARG="${3:-}"
OUTPUT_NAME_ARG="${4:-}"

case "${SYSTEM_MODE}" in
  0|1)
    ;;
  *)
    echo "system mode must be 0 (.SYN) or 1 (.PRG), got: ${SYSTEM_MODE}" >&2
    exit 1
    ;;
esac

if [[ "${SOURCE_ARG}" = /* ]]; then
  SOURCE_FILE="${SOURCE_ARG}"
else
  SOURCE_FILE="${ROOT_DIR}/${SOURCE_ARG}"
fi
SOURCE_FILE="$(cd "$(dirname "${SOURCE_FILE}")" && pwd)/$(basename "${SOURCE_FILE}")"

if [[ ! -f "${SOURCE_FILE}" ]]; then
  if [[ "${SOURCE_FILE}" == *.converted.S ]]; then
    ORIGINAL_CANDIDATE="${SOURCE_FILE%.converted.S}.original.S"
    if [[ -f "${ORIGINAL_CANDIDATE}" ]]; then
      python3 "${ROOT_DIR}/tools/convert_turboasm.py" "${ORIGINAL_CANDIDATE}"
    fi
  fi
fi

if [[ ! -f "${SOURCE_FILE}" ]]; then
  echo "Missing source file: ${SOURCE_FILE}" >&2
  exit 1
fi

SOURCE_DIR="$(dirname "${SOURCE_FILE}")"
SOURCE_BASENAME="$(basename "${SOURCE_FILE}")"
SOURCE_STEM="${SOURCE_BASENAME%.*}"
OUTPUT_STEM="${SOURCE_STEM%.converted}"
TEMP_SOURCE=""
BUILD_SOURCE_FILE="${SOURCE_FILE}"
BUILD_SOURCE_DIR="${SOURCE_DIR}"
BUILD_SOURCE_BASENAME="${SOURCE_BASENAME}"
if [[ -n "${OUTPUT_DIR_ARG}" ]]; then
  if [[ "${OUTPUT_DIR_ARG}" = /* ]]; then
    BUILD_DIR="${OUTPUT_DIR_ARG}"
  else
    BUILD_DIR="${ROOT_DIR}/${OUTPUT_DIR_ARG}"
  fi
else
  BUILD_DIR="${ROOT_DIR}/build"
fi

if [[ "${SYSTEM_MODE}" = "1" ]]; then
  OUTPUT_EXT="PRG"
  if [[ "${RMAC_WITH_SYMBOLS:-0}" = "1" ]]; then
    RMAC_FORMAT_FLAG="-ps"
  else
    RMAC_FORMAT_FLAG="-p"
  fi
else
  OUTPUT_EXT="SYN"
  RMAC_FORMAT_FLAG="-fr"
fi

OUTPUT_NAME="${OUTPUT_NAME_ARG}"
if [[ -z "${OUTPUT_NAME}" ]]; then
  OUTPUT_NAME="$(
    perl -ne '
      if (/\bOUTPUT\b\s+["\x27]([^"\x27]+\.'"${OUTPUT_EXT}"')["\x27]/i) {
        $name = $1;
        $name =~ s{.*[\\/]}{};
        print "$name\n";
        exit 0;
      }
    ' "${SOURCE_FILE}"
  )"
fi

if [[ -z "${OUTPUT_NAME}" ]]; then
  OUTPUT_NAME="${OUTPUT_STEM}.${OUTPUT_EXT}"
fi

OUTPUT_FILE="${BUILD_DIR}/${OUTPUT_NAME}"

mkdir -p "${BUILD_DIR}"
RMAC_BIN="$("${ROOT_DIR}/scripts/install_rmac.sh")"
CONVERTER_DEFINE_ARGS=()

if [[ "${SOURCE_FILE}" == "${ROOT_DIR}/Rapido.ssd/Polygon/RAPFINAL.converted.S" ]] || [[ "${SOURCE_FILE}" == "${ROOT_DIR}/Rapido.ssd/Polygon/RAPFINAL.original.S" ]]; then
  CONVERTER_DEFINE_ARGS+=(-D "music=0")
fi

if [[ "${SOURCE_BASENAME}" == *.converted.S ]]; then
  ORIGINAL_CANDIDATE="${SOURCE_FILE%.converted.S}.original.S"
  if [[ -f "${ORIGINAL_CANDIDATE}" ]]; then
    TEMP_SOURCE="${SOURCE_DIR}/.${OUTPUT_STEM}.system${SYSTEM_MODE}.build.converted.S"
    python3 "${ROOT_DIR}/tools/convert_turboasm.py" -D "system=${SYSTEM_MODE}" "${CONVERTER_DEFINE_ARGS[@]}" -o "${TEMP_SOURCE}" "${ORIGINAL_CANDIDATE}"
    BUILD_SOURCE_FILE="${TEMP_SOURCE}"
    BUILD_SOURCE_DIR="${SOURCE_DIR}"
    BUILD_SOURCE_BASENAME="$(basename "${TEMP_SOURCE}")"
  fi
fi

cleanup() {
  if [[ -n "${TEMP_SOURCE}" ]]; then
    rm -f "${TEMP_SOURCE}"
  fi
}
trap cleanup EXIT

pushd "${BUILD_SOURCE_DIR}" >/dev/null
"${RMAC_BIN}" -4 -m68000 ${RMAC_FORMAT_FLAG:+"${RMAC_FORMAT_FLAG}"} -o "${OUTPUT_FILE}" "${BUILD_SOURCE_BASENAME}"
popd >/dev/null

echo "Built ${OUTPUT_FILE}"
