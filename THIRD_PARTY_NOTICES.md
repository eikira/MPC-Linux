# Third-party software

MPC-Linux itself is GPL-3.0-or-later (see `LICENSE`). Release packages bundle or depend on the following. Their licenses apply to them; source code is available from the listed locations (and, for the exact bundled versions, from the version numbers in `packaging/versions.env`).

| Component | Used as | License | Source |
|---|---|---|---|
| Qt 6 / PySide6 (Qt for Python) | UI toolkit, bundled as wheels (`PySide6-Essentials`, `shiboken6`) in all packages | LGPL-3.0 (Qt Essentials); shiboken6 LGPL-3.0 | https://code.qt.io/cgit/pyside/pyside-setup.git · https://download.qt.io/official_releases/QtForPython/ |
| python-mpv | Python binding for libmpv, bundled wheel | GPL-2.0-or-later / LGPL-2.1-or-later | https://github.com/jaseg/python-mpv |
| mpv / libmpv | playback engine; system package (deb), bundled (AppImage), built from source (Flatpak) | GPL-2.0-or-later (LGPL-2.1+ when built with `-Dgpl=false`) | https://github.com/mpv-player/mpv |
| FFmpeg | decoding (inside libmpv), thumbnails; system package / bundled / built in Flatpak | GPL-2.0-or-later as configured by the Flatpak; LGPL-2.1+ otherwise | https://ffmpeg.org/download.html |
| libass, libplacebo and other mpv dependencies | subtitles / rendering | ISC · LGPL-2.1+ · various | https://github.com/libass/libass · https://code.videolan.org/videolan/libplacebo |
| MediaInfo | Properties → Media Info; system package / bundled in AppImage | BSD-2-Clause | https://mediaarea.net/en/MediaInfo |
| CPython (python-build-standalone) | Python runtime inside the AppImage | PSF-2.0 | https://github.com/astral-sh/python-build-standalone |
| xcb-util-cursor | Qt xcb platform support (Flatpak) | MIT | https://gitlab.freedesktop.org/xorg/lib/libxcb-cursor |

**LGPL note.** Qt and PySide6 are LGPL-3.0 libraries used unmodified as separate wheels (Python packages), so you can replace them: in the `.deb` they sit under `/usr/share/mpc-linux/wheels` and the venv in `~/.cache/mpc-linux`; in the AppImage under `usr/python/lib/python3.12/site-packages` (unpack with `--appimage-extract`); in the Flatpak under `/app/venv`.

Python-build-standalone, FFmpeg, mpv and the Qt wheels contain further components under their own licenses; consult the bundled `.dist-info` and `share/doc` folders.
