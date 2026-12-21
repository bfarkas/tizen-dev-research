#!/usr/bin/env bash
# Build and sign the CleanFrame Tizen 4.0 adaptation.
#
# Checks out the pinned upstream commit, applies the Tizen 4.0 patch set to the
# generated checkout, signs with an existing Tizen SDK profile, and records the
# artifact hash. Nothing here contacts a TV.
#
#   TIZEN_PROFILE=myprofile ./build.sh
#   TIZEN_SDK="$HOME/tizen-studio" TIZEN_PROFILE=myprofile ./build.sh
#   CLEANFRAME_PACKAGE_ID=myframe001 TIZEN_PROFILE=myprofile ./build.sh
#
# The signed widget lands in out/ (ignored by git).
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORK="$HERE/.work"
SRC="$WORK/CleanFrame"
OUT="$HERE/out"

COMMIT="${CLEANFRAME_COMMIT:-58ac92a}"
REPO="${CLEANFRAME_REPO:-https://github.com/nthnclrk/CleanFrame}"
SDK="${TIZEN_SDK:-$HOME/tizen-studio}"
PACKAGE_ID="${CLEANFRAME_PACKAGE_ID:-cleantv001}"
APP_ID="${CLEANFRAME_APP_ID:-$PACKAGE_ID.CleanFrame}"

if [ -z "${TIZEN_PROFILE:-}" ]; then
  echo "Set TIZEN_PROFILE to a signing profile configured in Tizen Studio." >&2
  exit 1
fi
PROFILE="$TIZEN_PROFILE"

if ! [[ "$PACKAGE_ID" =~ ^[A-Za-z0-9]{10}$ ]]; then
  echo "CLEANFRAME_PACKAGE_ID must be exactly 10 alphanumeric characters." >&2
  exit 1
fi

command -v node >/dev/null || { echo "node not found" >&2; exit 1; }
command -v python3 >/dev/null || { echo "python3 not found" >&2; exit 1; }
TIZEN_CLI="$SDK/tools/ide/bin/tizen"
[ -x "$TIZEN_CLI" ] || { echo "Tizen CLI not found at $TIZEN_CLI (set TIZEN_SDK)" >&2; exit 1; }

mkdir -p "$WORK" "$OUT"

if [ ! -d "$SRC/.git" ]; then
  echo "==> cloning $REPO"
  git clone -q "$REPO" "$SRC"
fi

if ! git -C "$SRC" cat-file -e "$COMMIT^{commit}" 2>/dev/null; then
  echo "==> fetching $COMMIT"
  git -C "$SRC" fetch -q origin
fi

echo "==> checking out $COMMIT"
git -C "$SRC" checkout -q "$COMMIT"
# Always start from upstream files so the patches can be applied again.
git -C "$SRC" checkout -q -- app/config.xml app/device.js app/main.js

echo "==> applying Tizen 4.0 adaptations"
for patch in "$HERE"/patches/*.patch; do
  [ -e "$patch" ] || continue
  echo "    $(basename "$patch")"
  git -C "$SRC" apply "$patch"
done

echo "==> lowering required_version to 4.0 in the generated manifest"
python3 - "$SRC/app/config.xml" <<'PY'
import sys
from pathlib import Path
path = Path(sys.argv[1])
text = path.read_text()
if 'required_version="6.5"' not in text:
    raise SystemExit('unexpected manifest: required_version="6.5" not found')
path.write_text(text.replace('required_version="6.5"', 'required_version="4.0"'))
PY

echo "==> configuring local signing"
mkdir -p "$SRC/.local"
cat > "$SRC/.local/signing.json" <<EOF
{
  "sdk_path": "$SDK",
  "profile": "$PROFILE",
  "package_id": "$PACKAGE_ID",
  "app_id": "$APP_ID",
  "password_file": null
}
EOF

echo "==> installing build dependencies"
(cd "$SRC" && npm ci --no-audit --no-fund >/dev/null)

echo "==> packaging and signing"
(cd "$SRC" && PATH="$SDK/tools/ide/bin:$PATH" npm run package)

ARTIFACT="$OUT/CleanFrame-tizen4-$COMMIT.wgt"
cp "$SRC/dist/CleanFrame.wgt" "$ARTIFACT"

echo "==> validating manifest and signature"
python3 - "$ARTIFACT" "$APP_ID" <<'PY'
import sys, zipfile
import xml.etree.ElementTree as ET

archive, expected = sys.argv[1], sys.argv[2]
with zipfile.ZipFile(archive) as z:
    names = set(z.namelist())
    for required in ("config.xml", "author-signature.xml", "signature1.xml"):
        assert required in names, f"missing {required}"
    root = ET.fromstring(z.read("config.xml"))

app = root.find("{http://tizen.org/ns/widgets}application")
assert app is not None, "no tizen:application element"
assert app.get("id") == expected, f"app id {app.get('id')} != {expected}"
assert app.get("required_version") == "4.0", "required_version is not 4.0"
print(f"manifest: {app.get('id')} required_version={app.get('required_version')}")
PY

SHA=$(shasum -a 256 "$ARTIFACT" | awk '{print $1}')
BYTES=$(wc -c < "$ARTIFACT" | tr -d ' ')
TIZEN_VER=$("$TIZEN_CLI" version 2>/dev/null | head -1 | tr -d '\r')

cat > "$OUT/build.json" <<EOF
{
  "artifact": "$(basename "$ARTIFACT")",
  "sha256": "$SHA",
  "bytes": $BYTES,
  "cleanframe_commit": "$COMMIT",
  "cleanframe_version": "0.6.1",
  "package_id": "$PACKAGE_ID",
  "app_id": "$APP_ID",
  "required_version": "4.0",
  "tizen_cli": "$TIZEN_VER",
  "node": "$(node --version)",
  "signed": true,
  "installed_by_script": false,
  "note": "Build/sign only; install with tizen install."
}
EOF

echo
echo "artifact: $ARTIFACT"
echo "sha256:   $SHA"
echo "metadata: $OUT/build.json"
