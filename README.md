# gamescope-session — Debian packaging

Debian source package that provides a SteamOS-style **Game Mode** session:
Steam Big Picture running in Gamescope as its own login session, with switching
to and from KDE Plasma (SDDM).

Upstream (both MIT):
- https://github.com/ChimeraOS/gamescope-session  → `gamescope-session-plus`
- https://github.com/ChimeraOS/gamescope-session-steam → `gamescope-session-steam`

Names follow upstream and Bazzite's packages (`gamescope-session-plus`,
`gamescope-session-steam`). Arch uses `gamescope-session-git` and
`gamescope-session-steam-git`; CachyOS ships its own fork as
`gamescope-session-cachyos` with SteamOS scripts instead.

This repo contains only `debian/` and a tarball helper (DEP-14 branch
`debian/latest`). Upstream sources are fetched by `tools/make-orig.sh`, which
creates the main orig tarball and the `steam` component tarball at pinned commits
(upstream has no tags or releases; version `0~git<date>.<hash>`).

## Debian changes
| Change | Why |
|---|---|
| `0001` bash shebang | `gamescope-session-plus` uses `declare`; `/bin/sh` is dash, so the session exited at once |
| `0002` gamescope in `/usr/games` | Debian installs gamescope in `/usr/games`; `GAMESCOPE_BIN` still overrides |
| `0003` clear stale units | stop/reset failed units before start (idea from CachyOS) |
| `0004`/`0005` interpreter paths | lintian: `/bin/bash`, `/usr/bin/env` |
| `debian/extra/*` | polkit-protected `steam-set-session` helper, `os-session-select` hook, KDE autostart reset |
| `gamescope-session.desktop` not installed | alias that shows two identical session entries |

Switching: Steam's "Switch to Desktop" → `/usr/bin/steamos-session-select` →
`/usr/lib/os-session-select` → `pkexec /usr/lib/steamos/steam-set-session` →
writes `/etc/sddm.conf.d/zz-steamos-autologin.conf` (only `Session=`).

## Build
    tools/make-orig.sh ..
    dpkg-buildpackage -us -uc
    lintian -i ../*.changes

`lintian` is clean apart from the placeholder ITP bug number.

## Known limitations
- KWallet cannot unlock under SDDM autologin (no password reaches PAM), so
  Chromium-based browsers can hang on the wallet prompt. Bazzite ships
  `[Wallet] Enabled=false` in /etc/skel and SteamOS users do the same; this
  package does not touch user wallet settings. Alternatives: autologin only into
  Game Mode and reach Plasma through the greeter, or unlock the wallet once on
  entering Plasma (a KDE autostart that opens `kdewallet`). CachyOS's
  `pam_systemd_loadkey` recipe only works with LUKS.
- Package is `contrib` because `steam-installer` is in contrib.
- `steamos-update`, `steamos-select-branch`, `jupiter-biosupdate` are ChimeraOS
  specific and shipped unchanged (they exit harmlessly elsewhere).

## Licensing
Upstream (ChimeraOS) is MIT, so `debian/*` and the patches stay Expat. Original files
here (`tools/`, `handheld/`, `docs/`, CI) are AGPL-3.0-or-later (see `LICENSE`).

## Install from CI
Download the `.deb` files from the Releases page, then:

    sudo apt install ./gamescope-session-plus_*.deb ./gamescope-session-steam_*.deb

Needs Debian 13 (trixie) with `contrib` enabled and gamescope >= 3.14
(trixie-backports has 3.16). For the Steam Performance tab (TDP, GPU controls) see
https://github.com/CatKinKitKat/steamos-manager-debian

## Before submitting to Debian
1. File the ITP (`reportbug wnpp`), see `docs/ITP-draft.txt`, put the bug number in `debian/changelog`.
2. Check wnpp for an existing RFP/ITP and whether the Debian Games Team wants it.
3. Test on a clean trixie and sid install (autopkgtest).
