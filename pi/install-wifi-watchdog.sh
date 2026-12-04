#!/bin/sh
# Installs phev-wifi-watchdog on the Pi from this repository. Run as root:
#   curl -fsSL https://raw.githubusercontent.com/einarnoren/phev2mqtt-nxt/docker/pi/install-wifi-watchdog.sh | sh
# Remove again:
#   systemctl disable --now phev-wifi-watchdog.timer
#   rm /usr/local/bin/phev-wifi-watchdog /etc/systemd/system/phev-wifi-watchdog.*
set -eu
base=${BASE:-https://raw.githubusercontent.com/einarnoren/phev2mqtt-nxt/docker/pi}
curl -fsSL "$base/phev-wifi-watchdog" -o /usr/local/bin/phev-wifi-watchdog
chmod 755 /usr/local/bin/phev-wifi-watchdog
for f in phev-wifi-watchdog.service phev-wifi-watchdog.timer; do
	curl -fsSL "$base/$f" -o "/etc/systemd/system/$f"
done
systemctl daemon-reload
systemctl enable --now phev-wifi-watchdog.timer
echo "Installed. Log: journalctl -t phev-wifi-watchdog -f"
