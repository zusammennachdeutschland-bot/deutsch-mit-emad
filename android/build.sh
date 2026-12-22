#!/usr/bin/env bash
# Builds and signs the APK without Gradle, using the Android SDK build-tools.
# Needs: JDK 17, Android SDK build-tools 34.0.0 and platforms/android-34.
# The signing keystore is NOT in this repo. Pass it in:
#   KEYSTORE=/path/to/release.jks KS_PASS_FILE=/path/to/pass.txt ./build.sh
set -euo pipefail
: "${ANDROID_HOME:?set ANDROID_HOME}"
: "${KEYSTORE:?set KEYSTORE to the signing keystore path}"
: "${KS_PASS_FILE:?set KS_PASS_FILE to a file with the store password}"
BT="$ANDROID_HOME/build-tools/34.0.0"
AJ="$ANDROID_HOME/platforms/android-34/android.jar"
cd "$(dirname "$0")/app"
OUT=../../build; rm -rf "$OUT"; mkdir -p "$OUT/gen" "$OUT/classes"
"$BT/aapt2" compile --dir src/main/res -o "$OUT/res.zip"
"$BT/aapt2" link -o "$OUT/base.apk" -I "$AJ" --manifest src/main/AndroidManifest.xml \
  --java "$OUT/gen" --min-sdk-version 23 --target-sdk-version 34 \
  --version-code 1 --version-name 1.0 "$OUT/res.zip"
javac -source 8 -target 8 -bootclasspath "$AJ" -classpath "$AJ" -d "$OUT/classes" \
  src/main/java/com/emadrashad/deutschmitemad/MainActivity.java \
  "$OUT/gen/com/emadrashad/deutschmitemad/R.java"
"$BT/d8" --lib "$AJ" --min-api 23 --output "$OUT" "$OUT"/classes/com/emadrashad/deutschmitemad/*.class
cp "$OUT/base.apk" "$OUT/unsigned.apk"; (cd "$OUT" && zip -q -j unsigned.apk classes.dex)
"$BT/zipalign" -f -p 4 "$OUT/unsigned.apk" "$OUT/aligned.apk"
printf "%s\n%s\n" "$(cat "$KS_PASS_FILE")" "$(cat "$KS_PASS_FILE")" > "$OUT/pw.txt"
"$BT/apksigner" sign --ks "$KEYSTORE" --ks-pass "file:$OUT/pw.txt" --key-pass "file:$OUT/pw.txt" \
  --ks-key-alias dme --out "$OUT/DeutschMitEmad-1.0.apk" "$OUT/aligned.apk"
rm -f "$OUT/pw.txt"
"$BT/apksigner" verify --print-certs "$OUT/DeutschMitEmad-1.0.apk"
