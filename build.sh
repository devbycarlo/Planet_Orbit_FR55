#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
DEVICE="${1:-fr55}"
OUT="bin/PlanetOrbitFace.prg"
KEY="${DEVELOPER_KEY:-developer_key.der}"
if ! command -v monkeyc >/dev/null 2>&1; then
  echo "ERROR: Garmin Connect IQ SDK compiler 'monkeyc' was not found." >&2
  echo "Install the Connect IQ SDK and add its bin directory to PATH." >&2
  exit 127
fi
if [[ ! -f "$KEY" ]]; then
  echo "ERROR: Developer key not found: $KEY" >&2
  echo "Create developer_key.der as described in INSTALL.md." >&2
  exit 2
fi
mkdir -p bin
monkeyc -f monkey.jungle -o "$OUT" -d "$DEVICE" -y "$KEY" -w
test -s "$OUT"
echo "Build output: $OUT"
