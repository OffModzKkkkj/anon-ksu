#!/system/bin/sh
# ============================================================================
# action.sh — KernelSU module Action button (one tap). [MAHI68]
# toggle: down -> up, up -> restart.
# ============================================================================
MODDIR=${0%/*}
CONF=/data/adb/anon.conf
LOG=/data/local/tmp/anon.log
PIDF=/data/local/tmp/anon.pid
BG=/data/adb/anon_bootguard
export PATH=$MODDIR/tools/bin:/data/adb/ksu/bin:/system/bin:/system/xbin:$PATH

if [ -f "$MODDIR/disable" ] || [ -f "$BG/SAFE_MODE" ]; then
  echo "[MAHI68] safe mode active — module auto-disabled after repeated failed boots"
  echo "[MAHI68] recover: sh $MODDIR/tools/bootguard.sh reset $MODDIR"
  exit 0
fi

[ -f "$CONF" ] && . "$CONF"

PID="$(cat "$PIDF" 2>/dev/null)"
case "$PID" in ''|*[!0-9]*) ;; *) kill "$PID" 2>/dev/null ;; esac
rm -f "$PIDF"
sleep 0.5

nohup sh "$MODDIR/anon/agent.sh" >> "$LOG" 2>&1 < /dev/null &
echo $! > "$PIDF"
sleep 1

PID="$(cat "$PIDF" 2>/dev/null)"
if [ -n "$PID" ] && [ -d "/proc/$PID" ]; then
  echo "[MAHI68] agent up"
else
  echo "[MAHI68] agent down — open WebUI"
fi
