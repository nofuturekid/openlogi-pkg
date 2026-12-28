#!/bin/bash
# Installs the package in a fresh Arch container and starts the parts that need no display.
# Mounts: /dist (the package, read-only).
set -euo pipefail
echo '==> Smoke test'
pacman-key --init
pacman -Syu --noconfirm --disable-sandbox
pacman -U --noconfirm --disable-sandbox /dist/*.pkg.tar.zst
pacman -Qkk openlogi-git
for bin in openlogi openlogi-agent openlogi-desktop openlogi-overlay; do
	if ldd "/usr/bin/$bin" | grep 'not found'; then exit 1; fi
done
openlogi --version
if grep -rn '@BINDIR@' /usr/lib/systemd/user/openlogi-agent.service; then exit 1; fi
useradd -m tester
install -d -o tester -m 700 /run/user/tester
# The agent must still run after 10 s, answer the command line client and serve the tray menu
# (0002-linux-tray-icon.patch). No devices here.
runuser -u tester -- env HOME=/home/tester XDG_RUNTIME_DIR=/run/user/tester dbus-run-session bash -ec '
	openlogi-agent >/tmp/agent.log 2>&1 & pid=$!
	sleep 10
	cat /tmp/agent.log
	kill -0 $pid || { echo "agent exited early"; exit 1; }
	openlogi api status
	bus=$(busctl --user list --no-legend | awk -v pid=$pid "\$2 == pid { print \$1; exit }")
	busctl --user call "$bus" /StatusNotifierItem/Menu com.canonical.dbusmenu GetLayout iias -- 0 -1 0 |
		tee /tmp/menu
	grep -q "Quit OpenLogi" /tmp/menu
	kill $pid'
