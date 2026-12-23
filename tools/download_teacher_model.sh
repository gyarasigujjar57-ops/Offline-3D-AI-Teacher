#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEST_DIR="$REPO_ROOT/assets/characters"
DEST="$DEST_DIR/teacher.glb"
TMP="$DEST_DIR/teacher.glb.download"

URL="https://github.com/gyarasigujjar57-ops/Offline-3D-AI-Teacher/releases/download/teacher-v1/The_Gentleman.glb"
EXPECTED_SHA256="a6d2aba8896e2b8e3d34df9c89ad34fdc7c565ad46fad00f58be2f96e632b916"
EXPECTED_BYTES="32897436"

mkdir -p "$DEST_DIR"
rm -f "$TMP"
trap 'rm -f "$TMP"' EXIT

echo "Downloading original The Gentleman GLB..."
curl --fail --location --retry 3 --output "$TMP" "$URL"

ACTUAL_BYTES="$(wc -c < "$TMP" | tr -d ' ')"
if [[ "$ACTUAL_BYTES" != "$EXPECTED_BYTES" ]]; then
  echo "ERROR: file size mismatch (expected $EXPECTED_BYTES, got $ACTUAL_BYTES)." >&2
  exit 1
fi

if command -v sha256sum >/dev/null 2>&1; then
  ACTUAL_SHA256="$(sha256sum "$TMP" | awk '{print $1}')"
elif command -v shasum >/dev/null 2>&1; then
  ACTUAL_SHA256="$(shasum -a 256 "$TMP" | awk '{print $1}')"
else
  echo "ERROR: sha256sum or shasum is required to verify the downloaded model." >&2
  exit 1
fi

if [[ "$ACTUAL_SHA256" != "$EXPECTED_SHA256" ]]; then
  echo "ERROR: SHA-256 mismatch. The downloaded file is not the verified source asset." >&2
  exit 1
fi

mv "$TMP" "$DEST"
trap - EXIT
echo "Verified model installed at: assets/characters/teacher.glb"
echo "SHA-256: $ACTUAL_SHA256"
