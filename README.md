# MPC-Linux

A Media Player Classic–style video player for Linux: the familiar compact window, menus, keyboard shortcuts and mouse actions, running on top of [mpv](https://mpv.io) (libmpv) with a Qt 6 interface.

> **Status: 0.5, early release.** It is used daily and has an automated UI test suite, but expect rough edges. Bug reports are welcome.
>
> *Inspired by Media Player Classic – Home Cinema. MPC-Linux is an independent project written from scratch; it contains no code from MPC-HC (which is a Windows/DirectShow program) and is not affiliated with it.*

## Download

Get the file for your system from the [Releases page](../../releases/latest) and verify it against `SHA256SUMS.txt` if you like.

| You use | Download | How to install |
|---|---|---|
| Ubuntu, Debian, Mint, Pop!_OS … (Intel/AMD PC) | `mpc-linux_0.5_amd64.deb` | double-click, **Install** |
| same, on ARM (Raspberry Pi 5, Apple-silicon VM, ARM laptops) | `mpc-linux_0.5_arm64.deb` | double-click, **Install** |
| Any other distribution | `MPC-Linux-0.5-x86_64.AppImage` / `…-aarch64.AppImage` | right-click → Properties → *Allow executing as program*, then double-click |
| Fedora, Arch, openSUSE … with Flatpak | `MPC-Linux-0.5-x86_64.flatpak` / `…-aarch64.flatpak` | double-click, or `flatpak install --user <file>` |
| Source | `mpc-linux-0.5-source.tar.gz` | see [Building](#building) |

Everything the player needs is inside the package; the `.deb` installs without an internet connection (it only pulls `libmpv`, `mediainfo` and similar libraries from your distribution). If an AppImage will not start, your system lacks FUSE 2 (`sudo apt install libfuse2t64`, older releases `libfuse2`).

**Minimum system.** Python-based Qt wheels set the floor: **x86_64 needs glibc ≥ 2.34** (Ubuntu 22.04+, Debian 12+, Fedora 35+), **ARM64 needs glibc ≥ 2.39** (Ubuntu 24.04+, Debian 13+, Fedora 40+). The Flatpak has no such limit. Wayland and X11 both work (Qt runs through XWayland/xcb).

Uninstall: *Help → Uninstall MPC-Linux…* (deb), or `sudo apt remove mpc-linux`; delete the AppImage file; `flatpak uninstall io.github.mpclinux.MPCLinux`. Settings live in `~/.config/mpc-linux/` and can be deleted by hand.

## Features

* Classic MPC layout: menu bar, seek bar, transport buttons, status bar, always-on-top, borderless and fullscreen modes, playlist panel.
* Menus follow MPC-HC: File, View, Play, Navigate, Favorites, Help, plus the short and long right-click menus.
* MPC-HC style key bindings (Ctrl+O/Ctrl+Q open, Alt+1…4 zoom, Ctrl+←/→ frame step, Ctrl+↑/↓ playback rate, `[` / `]` A-B points, Ctrl+B A-B loop …), all re-assignable in *View → Options → Player → Keys*.
* Mouse actions per button (left, middle, right, X1/X2, wheel, Ctrl+wheel, double-click), configurable.
* Tree-style Options dialog (Player, Formats, Keys, Mouse, Interface, Playback, Fullscreen, Video, Audio, Subtitles, Decoders, External Tools …).
* Audio/subtitle/video track menus, external subtitles, dubbing (separate audio file), A-B loop, frame stepping, keyframe jumps, go-to-time, playback rate, aspect ratio presets, pan & scan, rotate/flip, custom shaders.
* After-playback actions (nothing, next in folder, close, exit, lock, suspend, hibernate, power off, log off, monitor off), per file or global.
* Playlist with shuffle (each item once), repeat modes, drag & drop, sort, save as `.m3u`.
* Favorites, recent files, resume position, screenshots, thumbnail contact sheets (needs `ffmpeg`).
* Properties dialog with full **MediaInfo** output (needs `mediainfo`; falls back to the player's own track data).
* Single-instance hand-over (open files from the file manager into the running player), command line options, URL/stream playback, disc/device opening.
* Dark and light themes.

Decoding, scaling and rendering are done by mpv, so hardware decoding (VA-API, NVDEC …) and HDR tone-mapping work as they do in mpv.

## Usage

```
mpc-linux [--fullscreen] [--new-instance] [file | folder | playlist | URL …]
```

Open files with *File → Open File* (Ctrl+O), drop them on the window, or associate the player with video files in your file manager (the package registers the MIME types).

## Building

All packaging scripts run on Linux and are driven from the repository root. Details, pitfalls and the rebuild recipe are in [AGENTS.md](AGENTS.md).

```bash
scripts/check.sh                                 # static checks
xvfb-run -a python3 tests/test_app.py            # UI tests (headless)
scripts/fetch-wheels.sh x86_64                   # or aarch64: bundled Qt/mpv wheels
packaging/deb/build-deb.sh amd64                 # → dist/mpc-linux_0.5_amd64.deb
packaging/appimage/build-appimage.sh x86_64      # → dist/MPC-Linux-0.5-x86_64.AppImage
scripts/flatpak-prepare.sh x86_64 && flatpak-builder …   # see AGENTS.md
scripts/make-source-tarball.sh                   # → dist/mpc-linux-0.5-source.tar.gz
```

Run straight from a checkout: `pip install PySide6-Essentials python-mpv`, install `libmpv2`, then `python3 src/mpc_linux.py`.

## License

GPL-3.0-or-later, see [LICENSE](LICENSE). The packages bundle Qt for Python (LGPL-3.0), python-mpv, mpv/libmpv (GPL-2.0-or-later) and others; see [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) for licenses and where to get their source. The corresponding source of every release is attached to it as `mpc-linux-<version>-source.tar.gz`.
