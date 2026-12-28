#!/bin/bash
# Runs in the Arch container as root: ci/in-container.sh build|test
# Installs the dependencies as root, then works as the unprivileged user "builder".
# Mounts: /pkg (writable copy of the repository without .git), /cache (cargo downloads and
# compiled dependencies), /out (receives the package), /ci (trusted scripts, read-only).
# Env: HOST_UID, HOST_GID: the runner user, who gets the mounts back.
set -euo pipefail
trap 'chown -R "$HOST_UID:$HOST_GID" /pkg /cache /out' EXIT
pacman-key --init
# No partial upgrades on Arch: every run uses the current toolchain.
pacman -Syu --noconfirm --needed --disable-sandbox git
useradd -m builder
mkdir -p /work /cache/cargo /cache/target
chown -R builder:builder /work /pkg /cache /out
runuser -u builder -- bash -c 'cd /pkg && makepkg --printsrcinfo' >/work/srcinfo
mapfile -t deps < <(sed -nE 's/^\s*(make)?depends = ([^ <>=]+).*/\2/p' /work/srcinfo | sort -u)
[ ${#deps[@]} -gt 10 ] || { echo "dependency parsing failed" >&2; exit 1; }
pacman -S --noconfirm --needed --disable-sandbox "${deps[@]}"

run() {
	runuser -u builder -- env HOME=/home/builder CARGO_HOME=/cache/cargo \
		OPENLOGI_TARGET_DIR=/cache/target BUILDDIR=/work SRCDEST=/work PKGDEST=/out "$@"
}
case $1 in
build)
	run bash -c 'cd /pkg && makepkg --noconfirm --nocheck'
	;;
test)
	# The same tests as upstream's Linux CI, on the patched source.
	run bash -c 'cd /pkg && makepkg --noconfirm --nobuild'
	echo '==> Starting tests'
	run bash -c 'cd /work/openlogi-git/src/openlogi &&
		cargo test --frozen --workspace --exclude openlogi-desktop --target-dir /cache/target'
	;;
*) exit 2 ;;
esac
