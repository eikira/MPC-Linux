# Publishing on GitHub — the short version

You need a free GitHub account and Git (`sudo apt install git`). Everything else is automated.

## 1. Put your name in (once)
In a terminal inside the repository folder:
```bash
scripts/set-github-user.sh YOUR-GITHUB-NAME
```
This replaces the placeholder `mpclinux` in the links, the Flatpak/AppStream ID and the file names.

## 2. Create the repository
On github.com: **+ → New repository**, name it `mpc-linux`, *Public*, do **not** add a README/license (they already exist). Then:
```bash
git init -b main
git add .
git commit -m "MPC-Linux 0.5"
git remote add origin https://github.com/YOUR-GITHUB-NAME/mpc-linux.git
git push -u origin main
```
(GitHub asks you to sign in; use a *Personal access token* as the password, or `gh auth login`.)

Optional on the repo page: add a description, the topics `video-player mpv qt linux`, and a screenshot to the README.

## 3. Let GitHub build all packages
After the push open the **Actions** tab: the *build* workflow checks the code and builds the `.deb`, AppImage and Flatpak files for x86_64 and ARM64 (about 10 min; the Flatpaks take up to an hour). Fix-ups, if a job is red, are almost always in the job's log — the Flatpak jobs are allowed to fail without blocking a release.

## 4. Publish release 0.5
```bash
git tag v0.5
git push origin v0.5
```
The workflow builds everything again and creates the release at *Releases* with all files, `SHA256SUMS.txt` and the source tarball `mpc-linux-0.5-source.tar.gz`. Edit the release text if you like (copy from `CHANGELOG.md`). Anyone can now download from the Releases page.

**No CI?** Build locally instead (see README → Building, and `AGENTS.md`), then on the repo page choose *Releases → Draft a new release*, tag `v0.5`, and drag in the files from `dist/`.

## 5. Next versions
Change `APP_VERSION` in `src/mpc_linux.py`, add an entry to `CHANGELOG.md` and a `<release>` to the metainfo file, commit, tag `v0.6`, push the tag.

## Good to know
* Keep `LICENSE` and `THIRD_PARTY_NOTICES.md`; the source tarball on each release is what satisfies the GPL/LGPL source obligations for the bundled parts.
* The name "Media Player Classic" is not used as a product name; the README only says "inspired by".
* Flathub submission is a separate, optional step (needs the app-id to match a domain or `io.github.<user>`); see https://docs.flathub.org/docs/for-app-authors/submission
