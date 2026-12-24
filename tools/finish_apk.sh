#!/bin/bash
# finish_apk.sh <apk>: one window on every Android, then aligned (16 KB pages too) and signed again with the key of the export.
set -e
B=$(ls -d "${ANDROID_HOME:-/usr/lib/android-sdk}"/build-tools/* | sort -V | tail -1)
python3 "$(dirname "$0")/one_window.py" "$1" "$1.tmp"
"$B/zipalign" -f -P 16 4 "$1.tmp" "$1"
rm "$1.tmp"
"$B/apksigner" sign --ks "$GODOT_ANDROID_KEYSTORE_RELEASE_PATH" --ks-key-alias "$GODOT_ANDROID_KEYSTORE_RELEASE_USER" \
	--ks-pass env:GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD --key-pass env:GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD "$1"
"$B/apksigner" verify --print-certs "$1" | head -2
"$B/zipalign" -c -P 16 4 "$1"
