#!/bin/sh
set -eu

: "${LAB_PASSWORD:?LAB_PASSWORD is required}"
LAB_USER="${LAB_USER:-frame}"
LAB_SHARE="${LAB_SHARE:-FRAME}"

case "$LAB_USER" in
    frame) ;;
    *) echo "LAB_USER must be frame" >&2; exit 64 ;;
esac
case "$LAB_SHARE" in
    FRAME) ;;
    *) echo "LAB_SHARE must be FRAME" >&2; exit 64 ;;
esac
case "$LAB_PASSWORD" in
    *"
"*) echo "LAB_PASSWORD must be one line" >&2; exit 64 ;;
esac

printf '%s:%s\n' "$LAB_USER" "$LAB_PASSWORD" | /usr/sbin/chpasswd

rm -f /run/xrdp/xrdp.pid /run/xrdp/xrdp-sesman.pid
mkdir -p /run/dbus /run/xrdp
dbus-daemon --system --fork

/usr/sbin/xrdp-sesman --nodaemon &
sesman_pid=$!
/usr/sbin/xrdp --nodaemon &
xrdp_pid=$!
/usr/bin/python3 /usr/local/lib/frame-lab-server.py &
smb_pid=$!

mkdir -p /run/frame-lab
printf '%s\n' "$sesman_pid" > /run/frame-lab/sesman.pid
printf '%s\n' "$xrdp_pid" > /run/frame-lab/xrdp.pid
printf '%s\n' "$smb_pid" > /run/frame-lab/smb.pid

stop_all() {
    kill "$smb_pid" "$xrdp_pid" "$sesman_pid" 2>/dev/null || true
    wait "$smb_pid" "$xrdp_pid" "$sesman_pid" 2>/dev/null || true
}
trap stop_all INT TERM EXIT

while kill -0 "$smb_pid" "$xrdp_pid" "$sesman_pid" 2>/dev/null; do
    sleep 1
done
exit 1
