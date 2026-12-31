# Maintainer: nofuturekid
# Development snapshot of OpenLogi with the patches of this repository, built daily by
# .github/workflows/build.yml, which replaces _commit and pkgver in its own copy (ci/pin.sh);
# nothing is committed back.
pkgname=openlogi-git
pkgver=0.9.1.r37.gc1eeb4de
pkgrel=2
pkgdesc='Local-first companion for Logitech HID++ devices (development snapshot)'
arch=(x86_64)
url='https://github.com/AprilNEA/OpenLogi'
license=('MIT OR Apache-2.0')
depends=(dbus fontconfig freetype2 gcc-libs glibc hicolor-icon-theme libglvnd libxcb libxkbcommon
         libxkbcommon-x11 systemd-libs vulkan-icd-loader wayland)
makedepends=(cargo clang git pkgconf)
provides=("openlogi=$pkgver")
conflicts=(openlogi)
# Rust does its own LTO (upstream's release profile); makepkg's flags only break the C parts.
options=(!lto !debug)
_commit=c1eeb4de3a60cc2f5e073feffb48b52fa56c021e
# One entry per line in this form: ci/port/series.sh and ci/auto-port/pkgbuild.py read it.
source=(
	"openlogi::git+https://github.com/AprilNEA/OpenLogi.git#commit=$_commit"
	'0001-default-dpi-toggle-to-smartshift.patch'
	'0002-linux-tray-icon.patch'
)
sha256sums=('SKIP'
            'b046d884bd48ba0db2c915628e8e6a19f41390b31a1d902a9ee30c12eaee179a'
            'f946d041b40eccefd40d9724a8cd6e98f8b2812b83324368801f2eb36436c6fc')

# <last stable release>.r<commits since>.g<commit>: always newer than that release and older
# than the next one. Beta tags are ignored.
pkgver() {
  cd openlogi
  git describe --long --tags --abbrev=8 --match 'v[0-9]*' --exclude '*-*' |
    sed -E 's/^v//; s/-([0-9]+)-g/.r\1.g/'
}

prepare() {
  cd openlogi
  patch -Np1 < "$srcdir"/0001-default-dpi-toggle-to-smartshift.patch
  patch -Np1 < "$srcdir"/0002-linux-tray-icon.patch
  cargo fetch --locked --target x86_64-unknown-linux-gnu
}

build() {
  cd openlogi
  cargo build --release --frozen --target-dir "${OPENLOGI_TARGET_DIR:-target}" \
    -p openlogi -p openlogi-agent -p openlogi-desktop -p openlogi-overlay
}

package() {
  cd openlogi
  local bin size
  for bin in openlogi openlogi-agent openlogi-desktop openlogi-overlay; do
    install -Dm755 "${OPENLOGI_TARGET_DIR:-target}/release/$bin" "$pkgdir/usr/bin/$bin"
  done
  install -Dm644 packaging/linux/desktop/openlogi.desktop -t "$pkgdir/usr/share/applications"
  install -Dm644 packaging/linux/udev/70-openlogi.rules -t "$pkgdir/usr/lib/udev/rules.d"
  install -Dm644 packaging/linux/systemd/openlogi-agent.service -t "$pkgdir/usr/lib/systemd/user"
  sed -i 's|@BINDIR@|/usr/bin|g' "$pkgdir/usr/lib/systemd/user/openlogi-agent.service"
  install -Dm644 design/icon/openlogi.png "$pkgdir/usr/share/icons/hicolor/1024x1024/apps/openlogi.png"
  for size in 16 32 48 64 128 256 512; do
    install -Dm644 "design/icon/openlogi-$size.png" \
      "$pkgdir/usr/share/icons/hicolor/${size}x$size/apps/openlogi.png"
  done
  install -Dm644 LICENSE-APACHE LICENSE-MIT -t "$pkgdir/usr/share/licenses/$pkgname"
}
