# openlogi-pkg

Unofficial Arch Linux package `openlogi-git`: the newest development state of
[OpenLogi](https://github.com/AprilNEA/OpenLogi) plus the patches below, built daily on GitHub
Actions. Not affiliated with the OpenLogi project; please do not report problems with this package
there unless they also happen with an official release.

## Patches

- `0001-default-dpi-toggle-to-smartshift.patch`: the button behind the MX Master wheel toggles
  SmartShift by default instead of cycling DPI presets, which does nothing without presets
  ([#2083](https://github.com/AprilNEA/OpenLogi/issues/2083)). Side effect: a dedicated DPI button
  on other mice has the same new default. Bindings set in the app are not affected.
- `0002-linux-tray-icon.patch`: a tray icon on Linux
  ([#2131](https://github.com/AprilNEA/OpenLogi/issues/2131)) that lists the devices with their
  battery, opens the main window and quits OpenLogi. GNOME shows it only with the AppIndicator
  extension. `show_in_menu_bar = false` under `[app_settings]` in `config.toml` turns it off after a
  restart of the agent. Opening closes a window that is already open and starts a new one, because a
  Wayland program cannot raise another program's window.

A patch that no longer applies fails the build, which opens the issue "Build failed".

## Builds

`build.yml` runs every night and on demand. It runs upstream's Linux tests, builds the package and
checks it in a fresh container. Releases are created only while the repository variable `PUBLISH` is
`true`; otherwise the package is a workflow artifact. The newest 10 releases are kept.

The version is `<last stable release>.r<commits since>.g<commit>`. Raise `pkgrel` in the PKGBUILD to
rebuild the same upstream commit after a packaging change.

The packaging files are under the 0BSD license, OpenLogi itself is MIT or Apache-2.0.
