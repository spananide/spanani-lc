#!/bin/bash
# Copies the store UI (single source: spanani-store/SpananiUI) into this app.
# LC keeps its own SettingsView.swift (certificate, renewal, advanced) and SpananiBundle comes from the store copy.
# Usage: scripts/sync-ui.sh [path to spanani-store]   (default: ../spanani-store)
set -euo pipefail
cd "$(dirname "$0")/.."
SRC="${1:-../spanani-store}/SpananiUI/Sources/SpananiUI"
DST="LiveContainerSwiftUI/SpananiUI"
[ -d "$SRC" ] || { echo "store UI not found at $SRC" >&2; exit 1; }

for f in "$SRC"/*.swift; do
    name=$(basename "$f")
    [ "$name" = "SettingsView.swift" ] && continue
    cp "$f" "$DST/$name"
done
cp "$SRC"/Resources/* "$DST/Resources/"
echo "synced from $(git -C "$SRC" rev-parse --short HEAD 2>/dev/null || echo '?')"
