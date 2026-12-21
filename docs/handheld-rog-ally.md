# ROG Ally (original, Z1 Extreme, battery-modded) — handheld add-on

Status: **notes and config drafts, not yet tested on the device.** Written on a
desktop; nothing here has been applied. Defaults follow CachyOS-Handheld
(https://github.com/CachyOS/CachyOS-Handheld), re-checked file by file.

Decided defaults: output `eDP-1`, **power-profiles-daemon** (no HHD/asusctl TDP
stack), **WirePlumber** (Debian's default PipeWire session manager), CachyOS-like
Plasma/handheld tweaks.

## Order of work
1. Windows: update the Ally MCU/controller firmware first. Kernel hid-asus warns
   when it is old, and ASUS fixed suspend/resume bugs in firmware.
2. Debian 13 + same packages/session as the desktop (see top-level README).
3. **Kernel:** trixie has 6.12. Mainline hid-asus Ally gamepad support and the
   s2idle delay quirk for the original Ally are newer; `asus-armoury` TDP is
   mainline from 6.19. Check `uname -r` and trixie-backports before assuming.
   (Unverified which exact kernel carries each fix.)
4. Controller: **InputPlumber** (CachyOS's choice for the Ally) from the upstream
   `.deb` (https://github.com/ShadowBlip/InputPlumber/releases), then
   `systemctl enable --now inputplumber`. Do not also run HHD.
5. `steam-powerbuttond` for the power button (CachyOS uses it); check whether a
   Debian package exists, otherwise skip and keep logind default.
6. Audio: `wireplumber pipewire-pulse` (already Debian defaults).
7. Power: keep `power-profiles-daemon`. TDP control beyond profiles needs the
   `asus-armoury` driver (6.19+) or a userspace tool; not decided.
8. Battery: mod cell may report odd capacity. Check `upower -i`, then consider a
   charge limit through asus-wmi sysfs (`charge_control_end_threshold`).
   Unverified for a modded pack.

## Files (in `handheld/`, copy to the Ally only)
| File | Install to | Source |
|---|---|---|
| `home-environment.d-50-gamescope.conf` | `~/.config/environment.d/50-gamescope.conf` | ours (eDP-1) |
| `etc/environment.d/handheld.conf` | `/etc/environment.d/` | CachyOS-Handheld, `DECKY_*` lines dropped |
| `etc/security/limits.d/memlock.conf` | `/etc/security/limits.d/` | CachyOS-Handheld |
| `etc/systemd/logind.conf.d/steam-deckify.conf` | `/etc/systemd/logind.conf.d/` | CachyOS-Handheld, `KillUserProcesses` removed |
| `etc/xdg/kscreenlockerrc` | `/etc/xdg/` | CachyOS-Handheld |
| `etc/xdg/powerdevilrc` | `/etc/xdg/` | CachyOS-Handheld |
| `etc/xdg/kwinrc` | `/etc/xdg/` (or per-user `~/.config/kwinrc`) | CachyOS idea, but maliit-keyboard instead of plasma-keyboard |

Not copied: CachyOS `kwinrc` (virtual keyboard), `kcminputrc` (pointer accel),
`kwinrulesrc`, Decky settings and the `deck` user/autologin file. Add the first
two if you want the on-screen keyboard and flat pointer acceleration.
Autologin uses our `User=` and the polkit switcher, not `deck`.

## Open questions
- Does the stock/backports kernel give a working gamepad and clean suspend on the
  original Ally, or do we need the out-of-tree driver?
- Is `steam-powerbuttond` available for Debian?
- TDP control path without HHD/asusctl.


## Steam Performance tab (TDP)

Steam's Quick Access > Performance tab gets its TDP and profile controls from `steamos-manager` (OpenGamingCollective fork; Bazzite and CachyOS Handheld use it). Debian has no package: build it with `tools/build-steamos-manager.sh` and install the .deb. On the Ally it matches `data/devices/rog-ally-series.toml` (RC71L) and writes `asus-armoury` `ppt_*` attributes (kernel 7.x). Tested over D-Bus: TdpLimit 15 -> ppt_pl1_spl/ppt_pl2_sppt 15, 30 restored. Not tested in the Steam UI.

### Desktop (TheMachine)

`desktop/usr/share/steamos-manager/devices/asus-tuf-b550m-plus-wifi.toml` is a custom device profile: Steam's TDP slider drives the RX 6700 XT's hwmon `power1_cap` (174-186 W) and the GPU performance levels are exposed. Install to `/usr/share/steamos-manager/devices/` (the daemon only reads that path) and restart `steamos-manager` (system and user). Tested over D-Bus: 180 W written to `power1_cap`, 186 W restored. Manual GPU clock logs `No such file or directory` (not investigated).
