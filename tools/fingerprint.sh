#!/bin/bash
# Plays schools of every kind for some seasons and prints one line for everything that came out, down to the last byte of the saves.
# Rewriting code without changing the game must not change this line. Usage: tools/fingerprint.sh [seasons]
cd "$(dirname "$0")/.." || exit 1
out=$(mktemp -d)
for k in 0 1 2 3; do
  kinds=""; [ $k = 3 ] && kinds="use350,swap350,purse150"
  godot --headless --path . -s res://tools/crowd_sim.gd -- $((k * 6)) 6 "${1:-3}" 600 $kinds > "$out/$k.txt" 2>&1 &
done
wait
grep -h "SCRIPT ERROR\|^BAD" "$out"/*.txt | sort | uniq -c | head
cat "$out"/{0,1,2,3}.txt | grep "^S " | sed -E 's/"(ms|mem)":[0-9]+,?//g' > "$out/all"
echo "$(wc -l < "$out/all") seasons $(sha256sum < "$out/all" | cut -c1-24)"
rm -r "$out"
