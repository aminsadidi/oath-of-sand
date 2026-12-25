#!/bin/bash
# build.sh <out.apk> <private key, PKCS8 base64> <keystore>: the shop that stands in for Myket on emulated phones (see Till.java).
set -e
SDK="${ANDROID_HOME:-/usr/lib/android-sdk}"; B=$(ls -d "$SDK"/build-tools/* | sort -V | tail -1); JAR=$(ls -d "$SDK"/platforms/*/android.jar | sort -V | tail -1)
HERE=$(cd "$(dirname "$0")" && pwd); D=$(mktemp -d)
echo "package ir.mservices.market; final class Key { static final String PRIVATE = \"$2\"; }" > "$D/Key.java"
javac -nowarn -source 17 -target 17 -cp "$JAR" -d "$D/c" "$HERE"/*.java "$D/Key.java"
"$B/d8" --release --min-api 24 --lib "$JAR" --output "$D" $(find "$D/c" -name "*.class")
"$B/aapt2" link --manifest "$HERE/AndroidManifest.xml" -I "$JAR" -o "$D/a.apk"
python3 -c "import sys, zipfile; zipfile.ZipFile(sys.argv[1], 'a').write(sys.argv[2], 'classes.dex')" "$D/a.apk" "$D/classes.dex"
"$B/zipalign" -f 4 "$D/a.apk" "$1"
"$B/apksigner" sign --ks "$3" --ks-key-alias test --ks-pass pass:testpass --key-pass pass:testpass "$1"
