#!/bin/bash
# Pins the PKGBUILD in the current directory: ci/pin.sh <commit> <pkgver>
set -euo pipefail
sed -i -E "s/^_commit=.*/_commit=$1/; s/^pkgver=.*/pkgver=$2/" PKGBUILD
grep -qx "_commit=$1" PKGBUILD && grep -qx "pkgver=$2" PKGBUILD
