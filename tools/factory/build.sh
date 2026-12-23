#!/usr/bin/env bash
# Builds everything in assets/arena and data/looks.json. Usage: build.sh <sources dir>
set -euo pipefail
cd "$(dirname "$0")/../.."
mkdir -p assets/arena
python tools/factory/looks.py
python tools/factory/skins.py "$1" assets/arena
python tools/factory/cloth.py assets/arena
python tools/factory/fighters.py "$1" gear assets/arena/gear.glb | grep -E "OUT"      # first one alone: it installs the add-on
python tools/factory/fighters.py "$1" man assets/arena/man.glb | grep -E "OUT"
pids=()
for b in brute lean woman; do python tools/factory/fighters.py "$1" "$b" "assets/arena/$b.glb" | grep -E "OUT" & pids+=($!); done
for p in "${pids[@]}"; do wait "$p"; done
pids=()
for b in wolf bear lion; do python tools/factory/beasts.py "$1" "$b" "assets/arena/$b.glb" | grep -E "OUT" & pids+=($!); done
for p in "${pids[@]}"; do wait "$p"; done
