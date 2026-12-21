#!/bin/sh
# Build the steamos-manager .deb from OpenGamingCollective/steamos-manager (needs rustc/cargo >= 1.88 from
# trixie-backports, libudev-dev, libspeechd-dev (backports), libclang-dev, clang, pkg-config, build-essential).
set -e
HERE=$(cd "$(dirname "$0")/.." && pwd); W=${1:-$HOME/steamos-manager-build}
[ -d "$W/src" ] || git clone --depth 1 https://github.com/OpenGamingCollective/steamos-manager.git "$W/src"
cd "$W/src" && cargo build --release --locked --target-dir target
rm -rf "$W/stage"; make install DESTDIR="$W/stage"
# not shipped: sddm drop-in (different session switching here) and orca.service (owned by package orca)
rm -rf "$W/stage/usr/lib/systemd/system/sddm.service.d" "$W/stage/usr/lib/systemd/user/orca.service"
mkdir -p "$W/stage/DEBIAN"; cp "$HERE"/steamos-manager/DEBIAN/* "$W/stage/DEBIAN/"; chmod 755 "$W/stage/DEBIAN/postinst" "$W/stage/DEBIAN/prerm"
dpkg-deb --root-owner-group -b "$W/stage" "$W/steamos-manager_26.0.1-1~local1_amd64.deb"
