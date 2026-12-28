#!/bin/bash
# Resolves the newest upstream commit and its package version (the same formula as pkgver()
# in the PKGBUILD) and tells whether the newest release already holds that commit.
# Env: GH_TOKEN, GITHUB_REPOSITORY, GITHUB_OUTPUT.
set -euo pipefail
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
git clone -q --bare --filter=blob:none https://github.com/AprilNEA/OpenLogi.git "$tmp/up"
commit=$(git -C "$tmp/up" rev-parse HEAD)
pkgver=$(git -C "$tmp/up" describe --long --tags --abbrev=8 --match 'v[0-9]*' --exclude '*-*' |
	sed -E 's/^v//; s/-([0-9]+)-g/.r\1.g/')
[[ $commit =~ ^[0-9a-f]{40}$ && $pkgver =~ ^[0-9]+(\.[0-9]+)+\.r[0-9]+\.g[0-9a-f]{8}$ ]] ||
	{ echo "::error::unexpected upstream data: $commit $pkgver"; exit 1; }
pkgrel=$(sed -n 's/^pkgrel=//p' PKGBUILD)
tag="v$pkgver-$pkgrel"
released=false
if gh release view "$tag" -R "$GITHUB_REPOSITORY" >/dev/null 2>&1; then released=true; fi
{
	echo "commit=$commit"
	echo "pkgver=$pkgver"
	echo "tag=$tag"
	echo "pkgfile=openlogi-git-$pkgver-$pkgrel-x86_64.pkg.tar.zst"
	echo "released=$released"
} | tee -a "$GITHUB_OUTPUT"
