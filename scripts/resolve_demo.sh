#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEMO_ARG="${1:?usage: resolve_demo.sh <demo-name>}"
DEMO_KEY="$(printf '%s' "${DEMO_ARG}" | tr '[:upper:]' '[:lower:]')"
DEMO_KEY="${DEMO_KEY%.ssd}"

case "${DEMO_KEY}" in
  credits)
    CANONICAL_DEMO="credits"
    ORIGINAL_SOURCE_PATH="Credits.ssd/CREDITS2.original.S"
    SOURCE_PATH="Credits.ssd/CREDITS2.converted.S"
    OUTPUT_DIR_ARG=""
    ;;
  mainmenu)
    CANONICAL_DEMO="mainmenu"
    ORIGINAL_SOURCE_PATH="Mainmenu.ssd/MAINMEN2.original.S"
    SOURCE_PATH="Mainmenu.ssd/MAINMEN2.converted.S"
    OUTPUT_DIR_ARG=""
    ;;
  pajaro)
    CANONICAL_DEMO="pajaro"
    ORIGINAL_SOURCE_PATH="Pajaro.ssd/PAJARO2.original.S"
    SOURCE_PATH="Pajaro.ssd/PAJARO2.converted.S"
    OUTPUT_DIR_ARG=""
    ;;
  rain)
    CANONICAL_DEMO="rain"
    ORIGINAL_SOURCE_PATH="Rain.ssd/RAIN.original.S"
    SOURCE_PATH="Rain.ssd/RAIN.converted.S"
    OUTPUT_DIR_ARG=""
    ;;
  crapman)
    CANONICAL_DEMO="crapman"
    ORIGINAL_SOURCE_PATH="Crapman.ssd/CRAPMAN.original.S"
    SOURCE_PATH="Crapman.ssd/CRAPMAN.converted.S"
    OUTPUT_DIR_ARG=""
    ;;
  hartbeat)
    CANONICAL_DEMO="hartbeat"
    ORIGINAL_SOURCE_PATH="HARTBEAT.SSD/HARTBEAT.original.S"
    SOURCE_PATH="HARTBEAT.SSD/HARTBEAT.converted.S"
    OUTPUT_DIR_ARG=""
    ;;
  himom)
    CANONICAL_DEMO="himom"
    ORIGINAL_SOURCE_PATH="Rapido.ssd/Himom/HIMOM.original.S"
    SOURCE_PATH="Rapido.ssd/Himom/HIMOM.converted.S"
    OUTPUT_DIR_ARG=""
    ;;
  logs)
    CANONICAL_DEMO="logs"
    ORIGINAL_SOURCE_PATH="Rapido.ssd/Logs/EXPLOG2.original.S"
    SOURCE_PATH="Rapido.ssd/Logs/EXPLOG2.converted.S"
    OUTPUT_DIR_ARG=""
    ;;
  polygon)
    CANONICAL_DEMO="polygon"
    ORIGINAL_SOURCE_PATH="Rapido.ssd/Polygon/RAPFINAL.original.S"
    SOURCE_PATH="Rapido.ssd/Polygon/RAPFINAL.converted.S"
    OUTPUT_DIR_ARG=""
    ;;
  *)
    echo "Unknown demo: ${DEMO_ARG}" >&2
    echo "Expected one of: credits, mainmenu, pajaro, rain, crapman, hartbeat, himom, logs, polygon" >&2
    exit 1
    ;;
esac

ORIGINAL_SOURCE_ABS="${ROOT_DIR}/${ORIGINAL_SOURCE_PATH}"
SOURCE_STEM="$(basename "${ORIGINAL_SOURCE_PATH}")"
SOURCE_STEM="${SOURCE_STEM%.original.S}"

OUTPUT_NAME="$(
  perl -ne '
    if (/\bOUTPUT\b\s+["\x27]([^"\x27]+\.PRG)["\x27]/i) {
      $name = $1;
      $name =~ s{.*[\\/]}{};
      print "$name\n";
      exit 0;
    }
  ' "${ORIGINAL_SOURCE_ABS}"
)"

if [[ -z "${OUTPUT_NAME}" ]]; then
  OUTPUT_NAME="${SOURCE_STEM}.PRG"
fi

BUILD_DIR_REL="build"

BUILD_DIR_ABS="${ROOT_DIR}/${BUILD_DIR_REL}"
OUTPUT_PRG_ABS="${BUILD_DIR_ABS}/${OUTPUT_NAME}"
HATARI_DIR_ABS="${BUILD_DIR_ABS}/hatari-hd"

printf 'CANONICAL_DEMO=%q\n' "${CANONICAL_DEMO}"
printf 'ORIGINAL_SOURCE_PATH=%q\n' "${ORIGINAL_SOURCE_PATH}"
printf 'SOURCE_PATH=%q\n' "${SOURCE_PATH}"
printf 'OUTPUT_DIR_ARG=%q\n' "${OUTPUT_DIR_ARG}"
printf 'BUILD_DIR_REL=%q\n' "${BUILD_DIR_REL}"
printf 'BUILD_DIR_ABS=%q\n' "${BUILD_DIR_ABS}"
printf 'OUTPUT_NAME=%q\n' "${OUTPUT_NAME}"
printf 'OUTPUT_PRG_ABS=%q\n' "${OUTPUT_PRG_ABS}"
printf 'HATARI_DIR_ABS=%q\n' "${HATARI_DIR_ABS}"
