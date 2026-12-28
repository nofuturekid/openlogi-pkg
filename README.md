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

When upstream breaks a patch, the [auto-port](#auto-port) repairs it.

## Builds

`build.yml` runs every night and on demand. It runs upstream's Linux tests, builds the package and
checks it in a fresh container. Releases are created only while the repository variable `PUBLISH` is
`true`; otherwise the package is a workflow artifact. The newest 10 releases are kept.

The version is `<last stable release>.r<commits since>.g<commit>`. Raise `pkgrel` in the PKGBUILD to
rebuild the same upstream commit after a packaging change.

`main` accepts only signed commits with a green `required` check; the rules shared by all repositories
are in [repo-standards](https://github.com/nofuturekid/repo-standards).

## Auto-port

A failed build opens the issue "Build failed". If a patch may be the cause (it does not apply, the
code does not compile, or a test fails), the build starts `auto-port.yml`, once per issue (label
`auto-port`). The mechanism comes from
[bambu-studio-pkg](https://github.com/nofuturekid/bambu-studio-pkg):

1. **Port**: Claude (through the Agent SDK, [claude-workflows](https://github.com/nofuturekid/claude-workflows)) applies the patches to the failed upstream commit, resolves conflicts and
   fixes what the patches break. It has no shell, no network tool and a read-only token; git is
   reachable only through the checked operations of `ci/port/port_mcp.py`. It can change or drop
   patches, not add any.
2. **Publish**, without Claude: takes only the patch files, derives the PKGBUILD from them
   (`ci/auto-port/pkgbuild.py`) and commits both to `port/<upstream commit>`.
3. **Test and build** of exactly that commit (`package.yml`, the same as every night).
4. **Independent review** by a second Claude run that can only read: `MERGE` or `REJECT`.
5. **Gate** (`ci/auto-port/gate.sh`, from `main`): tests and build passed, the review said `MERGE`,
   nothing but the patches and the derived PKGBUILD differs, `main` has not moved.
6. If something fails, one fix round with the findings, then it gives up. If all holds, the
   port is squash-merged through a pull request and the normal build releases it. The outcome is commented on the
   issue.

Landing needs the repository settings *Allow GitHub Actions to create and approve pull requests* and
squash merging.

No human looks at a port before it is released. Upstream text can try to steer the Claude jobs; the
gate limits that to the content of the patch files, and the review judges those.

It stores no API key: GitHub's identity token is exchanged for a short-lived one (workload identity
federation). The rule `openlogi-auto-port` in the Claude Console accepts only dispatched runs on `main`
of this repository; its ids are in the repository variables `ANTHROPIC_FEDERATION_RULE_ID`,
`ANTHROPIC_ORGANIZATION_ID`, `ANTHROPIC_SERVICE_ACCOUNT_ID` and `ANTHROPIC_WORKSPACE_ID`.

To test it, run
`auto-port` by hand with an upstream commit and `dry_run`. To stop it, disable the workflow. To retry
after it gave up, remove the label `auto-port` from the issue and run `build` again.

The packaging files are under the 0BSD license, OpenLogi itself is MIT or Apache-2.0.
