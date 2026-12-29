#!/system/bin/sh
# [MAHI68] anon_knative post-fs-data — só garante cfg/log com perms.
MODDIR=${0%/*}
mkdir -p /data/adb/anon_phone 2>/dev/null
[ -f /data/adb/anon_phone/knative.cfg ] || : > /data/adb/anon_phone/knative.cfg
chmod 600 /data/adb/anon_phone/knative.cfg 2>/dev/null
exit 0
