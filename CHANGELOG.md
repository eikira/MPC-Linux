# Changelog

## 0.6 — 2026-12-04
* Fixed: saved dropdown values unknown to the Options dialog (for example a mouse action written by an older version) are kept instead of silently being reset to "None". This is what broke the right mouse button after visiting Options.
* New: HW / SW badge in the status bar shows whether hardware decoding is in use for the playing file (tooltip names the method and codec); can be switched off under Options → Interface.
* Cleanup: removed unused code (an unused time parser, an unused setting, a dead parameter and variable).
* Fixed: `scripts/check.sh` now stops with a non-zero exit code on any problem.
* Updated bundled components: PySide6 6.12.1, python-build-standalone 20260901 (CPython 3.12.14) and newer GitHub Actions.

## 0.5 — 2026-12-01
First public release.

* MPC-HC style window, menus, key bindings, mouse actions, tree-style Options dialog.
* Short/long right-click menus, playlist context menu, favorites, recent files.
* Properties dialog with MediaInfo, thumbnail contact sheets, pan & scan, after-playback actions.
* Shuffle plays every item once; repeat modes.
* Packages: `.deb` (amd64, arm64), AppImage (x86_64, aarch64), Flatpak (x86_64, aarch64), source tarball.
* New penguin-and-play-button icon.
