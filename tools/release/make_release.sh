#!/bin/bash
# APGE vydání (ADR-306): z APGE.exe udělá instalátor + balík aktualizace pro GitHub Releases.
# Použití: ./make_release.sh <cesta k APGE.exe> <verze, např. 2026.12.1> [výstupní složka]
set -e
EXE="$1"; VER="$2"; OUT="${3:-dist}"
here="$(cd "$(dirname "$0")" && pwd)"
[ -f "$EXE" ] && [ -n "$VER" ] || { echo "použití: $0 APGE.exe VERZE [výstup]"; exit 1; }
mkdir -p "$OUT"; OUT="$(cd "$OUT" && pwd)"
stage="$(mktemp -d)"
cp "$EXE" "$stage/APGE.exe"
printf '%s' "$VER" > "$stage/apge_version.txt"
(cd "$stage" && rm -f "$OUT/APGE-update.zip" && zip -9 -q "$OUT/APGE-update.zip" APGE.exe apge_version.txt)
(cd "$here" && makensis -V2 -DVERSION="$VER" -DSRC="$stage" apge_setup.nsi && mv "APGE-Setup-$VER.exe" "$OUT/")
rm -rf "$stage"
(cd "$OUT" && sha256sum "APGE-Setup-$VER.exe" APGE-update.zip > SHA256SUMS.txt)
# ADR-440: git nepřijme soubor nad 100 MiB – velké soubory se do větve upload/<verze> nahrají po částech
# (<soubor>.part00, .part01 … po 45 MB); workflow publish-release.yml je před vytvořením vydání spojí a ověří SHA256.
for f in "APGE-Setup-$VER.exe" APGE-update.zip; do
  if [ "$(stat -c %s "$OUT/$f")" -gt 47185920 ]; then
    (cd "$OUT" && split -b 45m -d -a 2 "$f" "$f.part" && rm "$f")
  fi
done
(cd "$OUT" && ls -la)
