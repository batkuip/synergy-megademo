#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VERSION="2.4.12"

case "$(uname -m)" in
  arm64)
    ARCHIVE="rmac-${VERSION}-osx-m1.zip"
    ;;
  x86_64)
    ARCHIVE="rmac-${VERSION}-osx.zip"
    ;;
  *)
    echo "Unsupported host architecture: $(uname -m)" >&2
    exit 1
    ;;
esac

DEST_DIR="${ROOT_DIR}/tools/vendor/rmac/${VERSION}"
BIN_PATH="${DEST_DIR}/rmac"
URL="https://rmac.is-slick.com/static/${ARCHIVE}"

if [[ -x "${BIN_PATH}" ]]; then
  echo "${BIN_PATH}"
  exit 0
fi

TMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/rmac.XXXXXX")"
trap 'rm -rf "${TMP_DIR}"' EXIT

mkdir -p "${DEST_DIR}"
curl -fsSL "${URL}" -o "${TMP_DIR}/${ARCHIVE}"
unzip -q "${TMP_DIR}/${ARCHIVE}" -d "${TMP_DIR}/unpack"

CANDIDATE="$(find "${TMP_DIR}/unpack" -type f -name rmac | head -n 1)"
if [[ -z "${CANDIDATE}" ]]; then
  echo "Failed to locate rmac in ${ARCHIVE}" >&2
  exit 1
fi

cp "${CANDIDATE}" "${BIN_PATH}"
chmod +x "${BIN_PATH}"

echo "${BIN_PATH}"
