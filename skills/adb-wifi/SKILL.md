---
name: adb-wifi
description: Connect a USB-attached Android device to adb over Wi-Fi. Use when the user wants wireless adb, or wants to unplug the USB cable while the app runs on the phone.
license: MIT
compatibility: Requires adb (Android platform-tools) and bash on macOS or Linux.
---

# Adb Wi-Fi

1. Run `bash scripts/connect.sh` from the skill directory. For a serial or a port, read `bash scripts/connect.sh --help`.
2. On exit 0, stdout is the wireless device id (`<ip>:<port>`). Tell the user the id, and that they can unplug the USB cable.
3. On exit 1, correct the arguments. If adb is not on PATH, tell the user to install Android platform-tools.
4. On exit 2, 3 or 4, the user must change something on the phone or the network. Give the user the `Error:` line from stderr, and wait for them to make the change before you run the script again.

The step is done when the user has the wireless device id, or the error line.

## Gotchas

- `adb devices` shows the phone twice while the cable is in: once as the USB serial and once as `<ip>:<port>`. For each tool that takes a device id (`adb -s`, `flutter run -d`, `scrcpy -s`), use `<ip>:<port>`. The USB serial stops when the user unplugs the cable.
- TCP mode stays on until the phone restarts. After a restart, or when the phone changes to a different Wi-Fi network, run the script again.
- While TCP mode is on, the phone accepts adb connections from the network. Android still asks for RSA authorization. On a public or shared Wi-Fi, stop wireless adb after use: `adb disconnect <ip>:<port>`, then `adb -s <serial> usb`.
