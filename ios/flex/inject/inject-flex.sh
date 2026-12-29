#!/bin/sh
# inject-flex.sh — macOS/Linux host: inject FLEXAnon.dylib into a decrypted ipa. [MAHI68]
# usage: sh inject-flex.sh <decrypted.ipa> [FLEXAnon.dylib] [bundle-id]
# needs: unzip, zip, insert_dylib (or optool), ldid or codesign.
# an App Store ipa is FairPlay-encrypted — use a decrypted dump (bagbak /
# frida-ios-dump on a jailbroken device) before injecting.
set -eu
CALLER_DIR=$(pwd)
SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)
cd "$SCRIPT_DIR"
[ -f ./inject-defaults.sh ] && . ./inject-defaults.sh

resolve_input() {
  case "$1" in
    /*) printf '%s' "$1" ;;
    *)
      if [ -e "$CALLER_DIR/$1" ]; then printf '%s/%s' "$CALLER_DIR" "$1"
      elif [ -e "$SCRIPT_DIR/$1" ]; then printf '%s/%s' "$SCRIPT_DIR" "$1"
      else printf '%s/%s' "$CALLER_DIR" "$1"; fi
      ;;
  esac
}

IPA=${1:-${IPA_PATH:-}}
DYLIB=${2:-${DYLIB_PATH:-FLEXAnon.dylib}}
BUNDLE=${3:-${BUNDLE_ID:-}}
[ -n "$IPA" ] || { echo "[MAHI68] usage: sh inject-flex.sh <decrypted.ipa> [FLEXAnon.dylib] [bundle-id]"; exit 1; }
IPA=$(resolve_input "$IPA")
DYLIB=$(resolve_input "$DYLIB")
[ -f "$IPA" ] || { echo "[MAHI68] ipa not found: $IPA"; exit 1; }
[ -f "$DYLIB" ] || { echo "[MAHI68] dylib not found: $DYLIB (build it first: sh build-dylib.sh)"; exit 1; }

case "$IPA" in
  *.ipa|*.IPA) OUT=${OUT:-${IPA%.*}-flex.ipa} ;;
  *)           OUT=${OUT:-$IPA-flex.ipa} ;;
esac
case "$OUT" in
  /*) : ;;
  *)  OUT="$CALLER_DIR/$OUT" ;;
esac

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT INT TERM
unzip -q "$IPA" -d "$work"
APP=$(find "$work/Payload" -maxdepth 1 -name '*.app' -type d 2>/dev/null | head -n 1)
[ -n "$APP" ] || { echo "[MAHI68] no Payload/*.app in $IPA"; exit 1; }
plist="$APP/Info.plist"
[ -f "$plist" ] || { echo "[MAHI68] missing Info.plist in $APP"; exit 1; }

plist_get() {
  key=$1
  if [ -x /usr/libexec/PlistBuddy ]; then
    /usr/libexec/PlistBuddy -c "Print :$key" "$plist"
  elif command -v plutil >/dev/null 2>&1; then
    plutil -extract "$key" raw -o - "$plist"
  else
    python3 - "$plist" "$key" <<'PY'
import plistlib, sys
d = plistlib.load(open(sys.argv[1], 'rb'))
v = d[sys.argv[2]]
print(v.decode() if isinstance(v, bytes) else v)
PY
  fi
}

EXE_NAME=$(plist_get CFBundleExecutable)
APP_BID=$(plist_get CFBundleIdentifier)
EXE="$APP/$EXE_NAME"
[ -f "$EXE" ] || { echo "[MAHI68] executable not found: $EXE"; exit 1; }
if [ -n "$BUNDLE" ] && [ "$BUNDLE" != "$APP_BID" ]; then
  echo "[MAHI68] bundle mismatch: ipa is $APP_BID, expected $BUNDLE"; exit 1
fi

DYLIB_NAME=$(basename "$DYLIB")
mkdir -p "$APP/Frameworks"
cp "$DYLIB" "$APP/Frameworks/$DYLIB_NAME"
LOAD_PATH="@executable_path/Frameworks/$DYLIB_NAME"

if command -v insert_dylib >/dev/null 2>&1; then
  insert_dylib --strip-codesig --inplace "$LOAD_PATH" "$EXE" >/dev/null
elif command -v optool >/dev/null 2>&1; then
  optool install -c load -p "$LOAD_PATH" -t "$EXE" >/dev/null
else
  echo "[MAHI68] missing insert_dylib — install: https://github.com/tyilo/insert_dylib (or optool)"; exit 1
fi
echo "[MAHI68] injected $LOAD_PATH into $APP_BID ($EXE_NAME)"

if command -v ldid >/dev/null 2>&1; then
  ldid -S "$APP/Frameworks/$DYLIB_NAME"
  ldid -S "$EXE"
else
  codesign --force --sign - "$APP/Frameworks/$DYLIB_NAME"
  codesign --force --sign - "$APP"
fi
echo "[MAHI68] signed (ldid/codesign ad-hoc — re-sign with your own cert for a normal install)"

rm -f "$OUT"
( cd "$work" && zip -qry "$OUT" Payload )
echo "[MAHI68] written: $OUT"
echo "[MAHI68] install on a jailbroken device (Filza/dpkg) or TrollStore; trigger inside the app: shake or three-finger triple-tap"
