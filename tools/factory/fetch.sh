#!/usr/bin/env bash
# Downloads the free (CC0) sources of the fighter factory. Usage: fetch.sh <dir>
set -euo pipefail
mkdir -p "$1"; cd "$1"
get() { # file sha256 url
  if ! echo "$2  $1" | sha256sum -c --status 2>/dev/null; then curl -fsSL --retry 5 --retry-all-errors -C - -o "$1" "$3" || curl -fsSL --retry 5 -o "$1" "$3"; fi
  echo "$2  $1" | sha256sum -c -
}
get mpfb.zip c075b3e9b94b8e5556a5f03f4653602d02ea306de08126e8f55ed6dee28a2dad "https://extensions.blender.org/download/sha256:c075b3e9b94b8e5556a5f03f4653602d02ea306de08126e8f55ed6dee28a2dad/add-on-mpfb-v2.0.18.zip" &
get makehuman.zip b542127a8e25547c7c29c19f2d1d2adb9a664c80396ecd694095dbc8028a0107 "https://files.makehumancommunity.org/asset_packs/makehuman_system_assets/makehuman_system_assets_cc0.zip" &
get ual1.zip 18ff1a7215f4852b320203e8aaf02a1578b5c8eef9027fbaedfcedc7b85a3ac2 "https://opengameart.org/sites/default/files/universal_animation_librarystandard.zip" &
get ual2.zip ec0e40d6d78fe9aaad59e322f40865a8675c22f0745e291622e54520391a9217 "https://opengameart.org/sites/default/files/universal_animation_library_2standard.zip" &
for j in $(jobs -p); do wait "$j"; done
for z in makehuman ual1 ual2; do [ -d "$z" ] || unzip -oq "$z.zip" -d "$z"; done
