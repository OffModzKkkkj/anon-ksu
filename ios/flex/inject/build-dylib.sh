#!/bin/sh
# build-dylib.sh — macOS + Xcode CLT: compile FLEXAnon.dylib (FLEX sources + loader). [MAHI68]
set -eu
cd "$(dirname "$0")"
FLEX_TAG=${FLEX_TAG:-5.22.10}
FLEX_SRC=${FLEX_SRC:-vendor/FLEX}

if [ ! -d "$FLEX_SRC/Classes" ]; then
  mkdir -p vendor
  if command -v git >/dev/null 2>&1; then
    git clone --depth 1 --branch "$FLEX_TAG" https://github.com/FLEXTool/FLEX.git "$FLEX_SRC"
  else
    t=$(mktemp -d)
    curl -fsSL "https://github.com/FLEXTool/FLEX/archive/refs/tags/$FLEX_TAG.tar.gz" -o "$t/f.tgz"
    mkdir -p "$FLEX_SRC"
    tar xzf "$t/f.tgz" -C "$FLEX_SRC" --strip-components=1
    rm -rf "$t"
  fi
fi

SDK=$(xcrun --sdk iphoneos --show-sdk-path)
CC=${CC:-$(xcrun --sdk iphoneos --find clang)}
ARCHS=${ARCHS:-"arm64 arm64e"}
ARCHFLAGS=""
for a in $ARCHS; do ARCHFLAGS="$ARCHFLAGS -arch $a"; done
INC=""
for d in $(find "$FLEX_SRC/Classes" -type d); do INC="$INC -I$d"; done
SRC=$(find "$FLEX_SRC/Classes" \( -name '*.m' -o -name '*.mm' -o -name '*.c' \) -print)

$CC $ARCHFLAGS -miphoneos-version-min=15.0 -isysroot "$SDK" \
  -dynamiclib -fobjc-arc -fblocks -O2 \
  -I"$FLEX_SRC/Classes" $INC \
  -Wno-deprecated-declarations -Wno-unsupported-availability-guard -Wno-strict-prototypes \
  $SRC FlexLoader.m \
  -framework UIKit -framework Foundation -framework CoreFoundation -framework CoreGraphics -framework ImageIO \
  -framework QuartzCore -framework WebKit -framework Security -framework SceneKit \
  -lz -lsqlite3 -lc++ \
  -install_name @loader_path/FLEXAnon.dylib \
  -o FLEXAnon.dylib

if command -v ldid >/dev/null 2>&1; then
  ldid -S FLEXAnon.dylib
else
  codesign --force --sign - FLEXAnon.dylib
fi
echo "[MAHI68] built FLEXAnon.dylib ($ARCHS) — next: sh inject-flex.sh <decrypted.ipa> FLEXAnon.dylib"
