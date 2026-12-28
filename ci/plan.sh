#!/bin/bash
# Resolves the newest upstream commit and its package version (the same formula as pkgver()
# in the PKGBUILD) and tells whether the newest release already holds that commit.
# Usage: ci/plan.sh [commit]   a given commit has to be on upstream's default branch
# Env: GH_TOKEN, GITHUB_REPOSITORY, GITHUB_OUTPUT.
set -euo pipefail
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
git clone -q --bare --filter=blob:none https://github.com/AprilNEA/OpenLogi.git "$tmp/up"
commit=${1:-$(git -C "$tmp/up" rev-parse HEAD)}
[[ $commit =~ ^[0-9a-f]{40}$ ]] && git -C "$tmp/up" merge-base --is-ancestor "$commit" HEAD ||
	{ echo "::error::not an upstream commit: $commit"; exit 1; }
pkgver=$(git -C "$tmp/up" describe --long --tags --abbrev=8 --match 'v[0-9]*' --exclude '*-*' "$commit" |
	sed -E 's/^v//; s/-([0-9]+)-g/.r\1.g/')
[[ $pkgver =~ ^[0-9]+(\.[0-9]+)+\.r[0-9]+\.g[0-9a-f]{8}$ ]] ||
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
