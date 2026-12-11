#!/bin/bash
# Installs Atelier (drawing & animation studio) into /Applications on this Mac.
# Run in Terminal:  curl -fsSL https://raw.githubusercontent.com/clarkremodesign-pixel/clarkremodesign-pixel.github.io/main/atelier/mac/install.sh | bash
set -e
BASE="https://raw.githubusercontent.com/clarkremodesign-pixel/clarkremodesign-pixel.github.io/main/atelier/mac"
case "$(uname -m)" in arm64) ARCH=arm64 ;; *) ARCH=x64 ;; esac
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
echo "Downloading Atelier for Mac ($ARCH)…"
: > "$TMP/Atelier.zip"
for i in 0 1 2 3 4 5; do
  if curl -fsSL "$BASE/Atelier-mac-$ARCH.zip.part$i" -o "$TMP/part" 2>/dev/null; then cat "$TMP/part" >> "$TMP/Atelier.zip"; printf '.'; else break; fi
done
echo
WANT="$(curl -fsSL "$BASE/Atelier-mac-$ARCH.sha256" | tr -d '[:space:]')"
GOT="$(shasum -a 256 "$TMP/Atelier.zip" | cut -d' ' -f1)"
[ "$WANT" = "$GOT" ] || { echo "Download was incomplete — please run the command again."; exit 1; }
echo "Installing…"
ditto -xk "$TMP/Atelier.zip" "$TMP/x"
osascript -e 'quit app "Atelier"' >/dev/null 2>&1 || true
DEST="/Applications"; [ -w "$DEST" ] || DEST="$HOME/Applications"; mkdir -p "$DEST"
rm -rf "$DEST/Atelier.app"; ditto "$TMP/x/Atelier.app" "$DEST/Atelier.app"
# the app isn't from the App Store: sign it for this Mac only and clear the download flag so macOS opens it
xattr -cr "$DEST/Atelier.app" 2>/dev/null || true
codesign --force --deep --sign - "$DEST/Atelier.app" >/dev/null 2>&1 || true
echo "✅ Atelier is installed in $DEST — opening it now."
open "$DEST/Atelier.app"
