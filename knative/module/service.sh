#!/system/bin/sh
# [MAHI68] anon_knative service — registra boot_id (o app usa pra saber se o
# módulo já carregou neste boot; diferente = reboot pendente).
MODDIR=${0%/*}
MARK=/data/adb/anon_phone/knative.boot
LOG=/data/adb/anon_phone/knative.log
mkdir -p /data/adb/anon_phone 2>/dev/null
cat /proc/sys/kernel/random/boot_id > "$MARK" 2>/dev/null
chmod 644 "$MARK" 2>/dev/null
echo "service boot_id=$(cat "$MARK" 2>/dev/null) mod=$MODDIR" >> "$LOG" 2>/dev/null
exit 0
