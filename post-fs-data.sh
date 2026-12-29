#!/system/bin/sh
# ============================================================================
# post-fs-data.sh — KernelSU early boot (root, before zygote). [MAHI68]
# ============================================================================
# Boot-safe contract: this script must NEVER block the boot.
#   - only antibootloop bookkeeping + two file writes, all local, no sqlite,
#     no network, no daemons, no locks, no waits.
#   - any heavier job is detached AND bounded by `timeout`.
# bootguard runs first so a failed boot self-disables this module next boot.
# ============================================================================
MODDIR=${0%/*}
BG=${ANON_BG_DIR:-/data/adb/anon_bootguard}

[ -f "$MODDIR/disable" ] && exit 0
[ -f "$BG/SAFE_MODE" ] && exit 0

# 1) anti-bootloop: count real boots, trip safe mode on unconfirmed boot
sh "$MODDIR/tools/bootguard.sh" post-fs-data "$MODDIR"

# tripped just now? leave everything else off this boot too
[ -f "$MODDIR/disable" ] && exit 0

# 2) light state only
mkdir -p /data/adb/anon_phone 2>/dev/null
[ -f /data/adb/anon_phone/knative.cfg ] || : > /data/adb/anon_phone/knative.cfg
chmod 600 /data/adb/anon_phone/knative.cfg 2>/dev/null

# 3) bridge sync detached + bounded — boot never waits on it
if [ -f "$MODDIR/tools/bridge.sh" ]; then
  ( timeout 3 sh "$MODDIR/tools/bridge.sh" sync >/dev/null 2>&1 ) &
fi

exit 0
