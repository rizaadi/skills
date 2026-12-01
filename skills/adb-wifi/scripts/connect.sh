#!/usr/bin/env bash
# Written for the stock macOS bash 3.2: no mapfile, no arrays.
set -euo pipefail

DEFAULT_PORT=5555
CONNECT_TRIES=10

EXIT_USAGE=1
EXIT_DEVICE=2
EXIT_WIFI=3
EXIT_CONNECT=4

usage() {
  cat <<EOF
Usage: connect.sh [serial] [port]

Switch a USB-attached Android device to wireless adb (TCP/IP) and connect to it.

Arguments:
  serial   Device serial. Optional when exactly one device is on USB.
  port     TCP port. Default: $DEFAULT_PORT.

Output:
  stdout   The wireless device id (<ip>:<port>) on success. Nothing else.
  stderr   Progress and errors.

Exit codes:
  0  Connected.
  $EXIT_USAGE  Bad arguments, or adb is not on PATH.
  $EXIT_DEVICE  No USB device, more than one, unauthorized, or serial not found.
  $EXIT_WIFI  The device has no Wi-Fi IP.
  $EXIT_CONNECT  The device did not connect over Wi-Fi after $CONNECT_TRIES tries.

Examples:
  connect.sh
  connect.sh R58M12ABCDE
  connect.sh R58M12ABCDE 5556
EOF
}

log() {
  echo "$*" >&2
}

fail() {
  code="$1"
  shift
  log "Error: $*"
  exit "$code"
}

case "${1:-}" in
  -h | --help)
    usage
    exit 0
    ;;
esac

[ "$#" -le 2 ] || fail "$EXIT_USAGE" "too many arguments. Run connect.sh --help."

PORT="${2:-$DEFAULT_PORT}"
case "$PORT" in
  '' | *[!0-9]*) fail "$EXIT_USAGE" "port must be a number. Received: \"$PORT\"." ;;
esac

command -v adb >/dev/null 2>&1 ||
  fail "$EXIT_USAGE" "adb is not on PATH. Install Android platform-tools, then run again."

SERIAL="${1:-}"
if [ -z "$SERIAL" ]; then
  # USB-attached devices show a "usb:" transport. Wireless devices show
  # ip:port and no "usb:", so the filter excludes them.
  devices="$(adb devices -l)"
  usb_devices="$(printf '%s\n' "$devices" | awk '$2 == "device" && /usb:/ {print $1}')"
  unauthorized="$(printf '%s\n' "$devices" | awk '$2 == "unauthorized" {print $1}')"
  usb_count="$(printf '%s\n' "$usb_devices" | grep -c . || true)"

  if [ "$usb_count" -eq 0 ]; then
    [ -z "$unauthorized" ] ||
      fail "$EXIT_DEVICE" "device $unauthorized is unauthorized. Accept the USB debugging prompt on the phone, then run again."
    log "$devices"
    fail "$EXIT_DEVICE" "no USB-attached device. Connect the device with a USB cable, then run again."
  elif [ "$usb_count" -gt 1 ]; then
    log "$usb_devices"
    fail "$EXIT_DEVICE" "more than one USB device. Give one serial: connect.sh <serial>"
  fi
  SERIAL="$usb_devices"
else
  state="$(adb -s "$SERIAL" get-state 2>&1 || true)"
  [ "$state" = "device" ] ||
    fail "$EXIT_DEVICE" "device $SERIAL is not ready. adb says: $state"
fi

log "Using device: $SERIAL"

# Read the Wi-Fi IP from the "src" field of the wlan* route. This does not
# depend on the interface name (wlan0, wlan1, ...).
IP="$(adb -s "$SERIAL" shell ip route 2>/dev/null |
  awk '$0 ~ / dev wlan/ { for (i = 1; i < NF; i++) if ($i == "src") { print $(i + 1); exit } }' ||
  true)"
[ -n "$IP" ] ||
  fail "$EXIT_WIFI" "no Wi-Fi IP on $SERIAL. Connect the device to Wi-Fi, then run again."

log "Device Wi-Fi IP: $IP"
adb -s "$SERIAL" tcpip "$PORT" >&2

# The device needs some seconds to restart adbd in TCP mode. "adb connect"
# returns exit 0 also when it fails, so check the device state instead.
TARGET="$IP:$PORT"
i=1
while [ "$i" -le "$CONNECT_TRIES" ]; do
  sleep 1
  adb connect "$TARGET" >/dev/null 2>&1 || true
  if [ "$(adb -s "$TARGET" get-state 2>/dev/null || true)" = "device" ]; then
    log "Connected. You can now disconnect the USB cable."
    echo "$TARGET"
    exit 0
  fi
  i=$((i + 1))
done

adb connect "$TARGET" >&2 || true
fail "$EXIT_CONNECT" "could not connect to $TARGET. Put the device and this computer on the same Wi-Fi network, then run again."
