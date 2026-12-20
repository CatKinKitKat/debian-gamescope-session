#!/bin/bash
# Build the two upstream tarballs (main + "steam" component) at pinned commits.
# Usage: tools/make-orig.sh [outdir]   (default: ..)
set -euo pipefail
OUT=$(realpath "${1:-..}")
MAIN_REPO=https://github.com/ChimeraOS/gamescope-session
MAIN_COMMIT=73d2da84ace7f41006a0f85bd2fdb19ef593a464
STEAM_REPO=https://github.com/ChimeraOS/gamescope-session-steam
STEAM_COMMIT=1a3fdb7fa15a4bba7204bef69702b7a10a297828
VER="0~git20260106.73d2da8"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
git clone -q "$MAIN_REPO" "$T/main"   && git -C "$T/main"  archive --prefix="gamescope-session-$VER/" "$MAIN_COMMIT" | xz -9 > "$OUT/gamescope-session_$VER.orig.tar.xz"
git clone -q "$STEAM_REPO" "$T/steam" && git -C "$T/steam" archive --prefix="steam/" "$STEAM_COMMIT" | xz -9 > "$OUT/gamescope-session_$VER.orig-steam.tar.xz"
ls -l "$OUT"/gamescope-session_*
