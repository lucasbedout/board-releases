#!/bin/sh
# Installs Board from the latest release, or replaces the copy that is already there. Sessions and settings are kept. Usage:
#   curl -fsSL https://raw.githubusercontent.com/lucasbedout/board-releases/main/install.sh | sh
set -e
DEST="${BOARD_INSTALL_DIR:-/Applications}"
BASE="https://github.com/lucasbedout/board-releases/releases/latest/download"
[ "$(uname -s)" = Darwin ] && [ "$(uname -m)" = arm64 ] || { echo "Board needs a Mac with Apple Silicon." >&2; exit 1; }
[ -w "$DEST" ] || { echo "Cannot write to $DEST. Set BOARD_INSTALL_DIR to a folder you own, such as ~/Applications." >&2; exit 1; }
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
FEED="$(curl -fsSL "$BASE/latest.json")"
VERSION="$(printf '%s' "$FEED" | sed -n 's/.*"version":"\([0-9.]*\)".*/\1/p')"
URL="$(printf '%s' "$FEED" | sed -n 's/.*"url":"\([^"]*\)".*/\1/p')"
SUM="$(printf '%s' "$FEED" | sed -n 's/.*"sha256":"\([a-f0-9]*\)".*/\1/p')"
[ -n "$VERSION" ] && [ -n "$URL" ] && [ -n "$SUM" ] || { echo "Could not read the latest release." >&2; exit 1; }
echo "Downloading Board $VERSION"
curl -fsSL -o "$TMP/Board.zip" "$URL"
[ "$(shasum -a 256 "$TMP/Board.zip" | cut -d' ' -f1)" = "$SUM" ] || { echo "The download does not match the published checksum." >&2; exit 1; }
ditto -x -k "$TMP/Board.zip" "$TMP"
# Board is already here and open: quit it, and wait for it to be gone.
RUNNING="$(pgrep -f "$DEST/Board.app/Contents/MacOS/Board" || true)"
if [ -n "$RUNNING" ]; then
  echo "Quitting Board"
  kill $RUNNING 2>/dev/null || true
  i=0; while pgrep -f "$DEST/Board.app/Contents/MacOS/Board" >/dev/null && [ $i -lt 50 ]; do sleep 0.2; i=$((i+1)); done
  if pgrep -f "$DEST/Board.app/Contents/MacOS/Board" >/dev/null; then echo "Board did not quit. Quit it, then run this again." >&2; exit 1; fi
fi
rm -rf "$DEST/Board.app"
mv "$TMP/Board.app" "$DEST/Board.app"
echo "Installed Board $VERSION in $DEST"
[ -n "${BOARD_NO_OPEN:-}" ] || open "$DEST/Board.app"
