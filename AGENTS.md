# AGENTS.md — working on MPC-Linux

Facts a human or an AI agent needs to change, test and rebuild this project. Version: see `APP_VERSION` in `src/mpc_linux.py` (single source of truth; `scripts/version.sh` reads it).

## What it is
PySide6 (Qt 6) front end on libmpv through `python-mpv`. Video is drawn by `MpvWidget` (a `QOpenGLWidget` + `MpvRenderContext`), the rest is plain Qt widgets. Python ≥ 3.10. No MPC-HC code; behaviour (menus, keys, mouse actions) mimics MPC-HC from public documentation.

## Layout
```
src/mpc_linux.py     MainWindow, MpvWidget (mouse/wheel/drag), Settings, DEFAULTS, themes, single-instance socket, main()
src/mpc_menus.py     class Menus: every QAction (self.A), menu bar, popup menus, dynamic track menus
src/mpc_commands.py  class Commands: what actions do (open, zoom, pan&scan, after-playback, favorites, playlist ops …)
src/mpc_dialogs.py   Open, Go To, Favorites, Properties (MediaInfo), Thumbnails, Device, Text dialogs
src/mpc_options.py   Options dialog (tree + pages), ACTIONS list, ensure_desktop_entry()
src/mpc-linux.svg    icon source; src/mpc-linux.desktop  desktop entry (Exec=mpc-linux %F)
assets/              icon SVG + PNGs 16–512 (penguin + play button; original artwork)
packaging/           versions.env, metainfo, deb/, appimage/, flatpak/
scripts/             check.sh, fetch-wheels.sh, make-source-tarball.sh, version.sh, flatpak-prepare.sh
tests/test_app.py    headless UI test (17 checks)
.github/workflows/build.yml   CI: checks → deb ×2, AppImage ×2, Flatpak ×2 → release on `v*` tags
```
`class MainWindow(Commands, Menus, QMainWindow)` — the mixins share state through `self`. mpc_menus/mpc_commands must not import mpc_linux (circular); they use `self.MEDIA_SUFFIXES` / `self.win.MEDIA_FILTER`.

## Key mechanisms
* **Actions**: `Menus.mk(key, text, slot, shortcut, …)` creates one `QAction`, stores it in `self.A[key]`, and registers it for the Keys editor. The same object is reused in menu bar, popup menus and mouse actions (`run_mouse_action` → `self.A[name].trigger()`). Never create duplicate actions for one command.
* **Settings**: `Settings` (JSON at `~/.config/mpc-linux/settings.json`, honours `XDG_CONFIG_HOME`). Add new options to `DEFAULTS`; unknown keys are kept.
* **Mouse**: actions fire on button *release* (press only arms them); names are listed in `MOUSE_KEYS` and `mpc_options.ACTIONS`.
* **Menus**: popup menus (`player_menu`) are built once and cached. Never `deleteLater()` them — PySide transfers ownership of the shared QActions and they would die with the menu (this once broke right-click after closing the playlist).
* **`QMenu.addAction(action)` returns None** — keep your own reference.
* **Lambdas on checkable actions** receive the checked bool: use `lambda c, r=r: …`.
* **python-mpv** needs `LC_NUMERIC=C` (`main()` sets it before the first `MPV()`); libmpv is found with `ctypes.util.find_library('mpv')`. In an AppImage `_prefer_bundled_libmpv()` redirects that lookup to `$APPDIR/usr/lib`.
* **Shuffle/repeat**: `next_index()` in mpc_commands (`_played` set; reshuffles on repeat=playlist).
* **Single instance**: local socket; `instance_mode` setting (`existing` / `append` / `new`).

## Test and check
```bash
scripts/check.sh                          # py_compile, pyflakes, desktop-file-validate, appstreamcli, bash -n, yaml
xvfb-run -a python3 tests/test_app.py     # needs ffmpeg, libmpv2, xvfb; generates its own clips; prints RESULT: ALL PASSED (17/17)
```
Debian/Ubuntu deps for tests: `libmpv2 ffmpeg mediainfo xvfb libxcb-cursor0 libxkbcommon-x11-0 libxcb-icccm4 libxcb-keysyms1 libxcb-shape0 libxcb-image0 libxcb-render-util0 libxcb-xinerama0 libegl1 libgl1`, plus `pip install PySide6-Essentials python-mpv pyflakes` and `python3-yaml desktop-file-utils appstream`. Tests use `QT_QPA_PLATFORM=xcb`; right-clicks are sent with `QTest.mouseClick` and menu checks run from a `QTimer` because `QMenu.exec` blocks. Run Python with `-I` when handling untrusted files.

## Rebuilding the packages
Pinned versions: `packaging/versions.env` (PySide6 6.12.0, python-mpv 1.0.8, python-build-standalone 3.12.7 / 20241016). Version bump: change `APP_VERSION`, `CHANGELOG.md`, and the `<release>` entry in `packaging/io.github.mpclinux.MPCLinux.metainfo.xml`.

Wheel platform tags (why the minimums differ): PySide6 publishes `abi3` wheels for **x86_64 as `manylinux_2_34`** and for **aarch64 only as `manylinux_2_39`** → glibc ≥ 2.34 / ≥ 2.39. `scripts/fetch-wheels.sh <x86_64|aarch64>` downloads them (+ python-mpv) to `build/wheels/<arch>/`; this works from any host.

| Package | Command (repo root) | Needs on the build host |
|---|---|---|
| .deb | `packaging/deb/build-deb.sh amd64\|arm64` | dpkg-deb, wheels for that arch. Cross-arch works (nothing is compiled). |
| AppImage | `packaging/appimage/build-appimage.sh x86_64\|aarch64` | **same CPU architecture**, `libmpv2 mediainfo ffmpeg curl file`; downloads python-build-standalone, linuxdeploy, appimagetool. Uses `APPIMAGE_EXTRACT_AND_RUN=1` (no FUSE). Result ≈ 220 MB uncompressed tree. |
| Flatpak | `scripts/flatpak-prepare.sh <arch>` then `flatpak-builder --user --install-deps-from=flathub --force-clean --repo=build/flatpak-repo build/flatpak-dir packaging/flatpak/io.github.mpclinux.MPCLinux.yml`, then `flatpak build-bundle build/flatpak-repo dist/MPC-Linux-<ver>-<arch>.flatpak io.github.mpclinux.MPCLinux` | flatpak, flatpak-builder, Flathub runtime `org.freedesktop.Platform//24.08`; builds ffmpeg, libass, libplacebo, mpv from git tags (slow, ~30–60 min). Same-arch host. |
| source | `scripts/make-source-tarball.sh` | tar |

How the pieces work:
* **deb**: program in `/usr/lib/mpc-linux`, wheels in `/usr/share/mpc-linux/wheels`. `postinst` builds a venv offline; `/usr/bin/mpc-linux` is a launcher that re-creates `~/.cache/mpc-linux/venv` if missing and shows a zenity/notify-send message on failure. `postrm` removes the venv.
* **AppImage**: relocatable CPython unpacked into `AppDir/usr/python`, wheels installed with `--no-index`, libmpv + mediainfo + ffmpeg and their libraries copied by `linuxdeploy`, custom `AppRun` sets `APPDIR`, `LD_LIBRARY_PATH` and starts the bundled Python. Qt trimmed (qml, translations, examples).
* **Flatpak**: app-id `io.github.mpclinux.MPCLinux` (desktop file, icon and metainfo are renamed to it by `flatpak-prepare.sh`). No MediaInfo module — the Properties dialog falls back to mpv track data. The recipe is the least tested part (the x86_64 build was not run during development); CI marks it `continue-on-error`.
* **Replace the placeholders** `mpclinux` (GitHub user) and the app-id/URLs in the metainfo and manifest if the repository lives under another name (`scripts/set-github-user.sh` does this).

## Verification status of release files (0.6)
Built and tested on x86_64 Linux (Ubuntu-based sandbox): amd64 `.deb` (installed, venv imports PySide6 6.12.1, full UI test suite 17/17), x86_64 AppImage (full UI test suite run inside its bundled CPython 3.12.14 + PySide6 6.12.1), source tarball, `scripts/check.sh` (exits non-zero on problems; verified with an injected error). The UI tests also pass on system Python 3.13. Built but not executed on ARM hardware: arm64 `.deb`. Produced by CI only, never run during development: aarch64 AppImage and both Flatpaks (the 0.6 manifest also bumps mpv to v0.42.0 and libass to 0.17.5 without a test build; if the Flatpak job fails, revert those two tags to v0.39.0 / 0.17.3). Report problems with these on the issue tracker.

## Conventions
No code from GPL-incompatible sources; keep SPDX header (`GPL-3.0-or-later`) on source files; keep the code free of duplicate definitions (pyflakes is part of `check.sh`); no private test/cleanup logic in public code; user-visible strings in English.
