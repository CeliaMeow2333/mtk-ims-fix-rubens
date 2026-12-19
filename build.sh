#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
DIST_DIR="$ROOT_DIR/dist"
mkdir -p "$DIST_DIR"

# 1. Build Magisk module zip
(
  cd "$ROOT_DIR/magisk-module"
  zip -r "$DIST_DIR/mtk_ims_fix_magisk.zip" .
)
echo "Built Magisk module: $DIST_DIR/mtk_ims_fix_magisk.zip"

# 2. Build & sign LSPosed APK
KS="$ROOT_DIR/debug.keystore"
if [ ! -f "$KS" ]; then
  keytool -genkeypair -v -keystore "$KS" -storepass android -alias debug -keypass android \
    -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=Debug,O=MTKIMSFix,C=CN"
fi

apktool b -f -o "$DIST_DIR/mtk_ims_fix_unsigned.apk" "$ROOT_DIR/lsposed-module"
apksigner sign --ks "$KS" --ks-pass pass:android --key-pass pass:android \
  --out "$DIST_DIR/mtk_ims_fix.apk" "$DIST_DIR/mtk_ims_fix_unsigned.apk"
rm -f "$DIST_DIR/mtk_ims_fix_unsigned.apk" "$DIST_DIR/mtk_ims_fix.apk.idsig"

echo "Built LSPosed APK: $DIST_DIR/mtk_ims_fix.apk"
