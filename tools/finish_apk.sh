#!/bin/bash
# finish_apk.sh <apk>: repairs of the engine for real phones (patch_apk.py, android/), then aligned (16 KB pages too) and signed again with the key of the export.
set -e
B=$(ls -d "${ANDROID_HOME:-/usr/lib/android-sdk}"/build-tools/* | sort -V | tail -1)
HERE=$(cd "$(dirname "$0")" && pwd); D=$(mktemp -d); JAR=$(ls -d "${ANDROID_HOME:-/usr/lib/android-sdk}"/platforms/*/android.jar | sort -V | tail -1)
javac -nowarn -source 17 -target 17 -cp "$JAR" -d "$D/c" "$HERE/android/GLSurfaceView.java"
"$B/d8" --release --min-api 24 --lib "$JAR" --output "$D" "$D"/c/org/godotengine/godot/gl/*.class
python3 "$HERE/patch_apk.py" "$1" "$1.tmp" "$D/classes.dex"
"$B/zipalign" -f -P 16 4 "$1.tmp" "$1"
rm "$1.tmp"
"$B/apksigner" sign --ks "$GODOT_ANDROID_KEYSTORE_RELEASE_PATH" --ks-key-alias "$GODOT_ANDROID_KEYSTORE_RELEASE_USER" \
	--ks-pass env:GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD --key-pass env:GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD "$1"
"$B/apksigner" verify --print-certs "$1" | head -2
"$B/zipalign" -c -P 16 4 "$1"
