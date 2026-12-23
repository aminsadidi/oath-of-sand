#!/usr/bin/env bash
# Commits the given paths if they changed (used by the GitHub factory). save.sh <message> <paths...>
set -euo pipefail
msg="$1"; shift
git add -A -- "$@"
if git diff --cached --quiet; then echo "nothing new"; exit 0; fi
git -c user.name="github-actions[bot]" -c user.email="41898282+github-actions[bot]@users.noreply.github.com" commit -qm "$msg"
for i in 1 2 3 4; do git pull -q --rebase && git push -q && exit 0; sleep $((i * 4)); done
exit 1
