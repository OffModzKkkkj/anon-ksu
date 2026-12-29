#!/system/bin/sh
# ============================================================================
# service.sh — KernelSU late_start service (root, every boot). [MAHI68]
# ============================================================================
# Boot-safe contract: exit immediately. No agent, no collector, no daemons,
# no data reads at boot unless /data/adb/anon_phone/autostart exists (opt-in).
#   CONFIG: /data/adb/anon.conf
#   LOG:    /data/local/tmp/anon.log
#   PID:    /data/local/tmp/anon.pid
#   GUARD:  /data/adb/anon_bootguard  (count, boot_id, SAFE_MODE, boot.log)
#   OPT-IN: /data/adb/anon_phone/autostart  (touch to allow bootsvc at boot)
# ============================================================================
MODDIR=${0%/*}
BG=${ANON_BG_DIR:-/data/adb/anon_bootguard}
FLAG=/data/adb/anon_phone/autostart

[ -f "$MODDIR/disable" ] && exit 0
[ -f "$BG/SAFE_MODE" ] && exit 0

export PATH=$MODDIR/tools/bin:/data/adb/ksu/bin:/system/bin:/system/xbin:$PATH

mkdir -p /data/adb/anon_phone 2>/dev/null
cat /proc/sys/kernel/random/boot_id > /data/adb/anon_phone/knative.boot 2>/dev/null
chmod 644 /data/adb/anon_phone/knative.boot 2>/dev/null

# bridge sync detached + bounded
if [ -f "$MODDIR/tools/bridge.sh" ]; then
  ( timeout 3 sh "$MODDIR/tools/bridge.sh" sync >/dev/null 2>&1 ) &
fi

# heavy background stack is strictly opt-in
if [ -f "$FLAG" ] && [ -f "$MODDIR/tools/bootsvc.sh" ]; then
  nohup sh "$MODDIR/tools/bootsvc.sh" "$MODDIR" >/dev/null 2>&1 < /dev/null &
fi

exit 0
