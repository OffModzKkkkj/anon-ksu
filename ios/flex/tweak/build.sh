#!/bin/sh
# build.sh — host (macOS/Linux + Theos): fetch FLEX 5.22.10 and package FlexAnon. [MAHI68]
set -eu
cd "$(dirname "$0")"
: "${THEOS:?set THEOS to your Theos dir (e.g. export THEOS=$HOME/theos)}"
FLEX_TAG=${FLEX_TAG:-5.22.10}
if [ ! -d vendor/FLEX/Classes ]; then
  mkdir -p vendor
  if command -v git >/dev/null 2>&1; then
    git clone --depth 1 --branch "$FLEX_TAG" https://github.com/FLEXTool/FLEX.git vendor/FLEX
  else
    tmp=$(mktemp -d)
    curl -fsSL "https://github.com/FLEXTool/FLEX/archive/refs/tags/$FLEX_TAG.tar.gz" -o "$tmp/flex.tar.gz"
    mkdir -p vendor/FLEX
    tar xzf "$tmp/flex.tar.gz" -C vendor/FLEX --strip-components=1
    rm -rf "$tmp"
  fi
fi
make package FINALPACKAGE=1
echo "[MAHI68] built in packages/ — copy the .deb to the device, install (dpkg -i / Sileo / Zebra), respring."
echo "[MAHI68] trigger inside any app: shake, or three-finger triple-tap. Darwin toggle: notifyutil -p net.anon.flex.toggle"
