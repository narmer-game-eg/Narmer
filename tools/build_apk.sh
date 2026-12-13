#!/bin/bash
# Builds the release APK. The signing password is read from a file kept outside the project
# directory, injected into export_presets.cfg only for the length of the build, and blanked
# again afterwards, so the project folder never holds the key to future updates.
set -e
PROJ=/downloads/narmer
PASSFILE=/downloads/gt/narmer-signing/pass.txt
GODOT=/downloads/gt/Godot_v4.3-stable_linux.x86_64
OUT=${1:-$PROJ/build/Narmer_1.0.apk}

[ -r "$PASSFILE" ] || { echo "signing password file missing: $PASSFILE" >&2; exit 1; }
PW=$(tr -d '\n' < "$PASSFILE")

cleanup() {
  sed -e 's|^keystore/release_password=.*|keystore/release_password=""|' \
      "$PROJ/export_presets.template.cfg" > "$PROJ/export_presets.cfg"
}
trap cleanup EXIT

python3 - "$PROJ/export_presets.template.cfg" "$PROJ/export_presets.cfg" "$PW" <<'PY'
import sys
tpl, out, pw = sys.argv[1], sys.argv[2], sys.argv[3]
s = open(tpl).read().replace('__SIGNING_PASSWORD__', pw)
open(out, 'w').write(s)
PY

"$GODOT" --headless --path "$PROJ" --export-release "Android" "$OUT"
echo "built $OUT"
