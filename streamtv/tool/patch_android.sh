#!/usr/bin/env bash
# Configure le projet Android généré par `flutter create` : permissions, cleartext, minSdk.
set -euo pipefail
M=android/app/src/main/AndroidManifest.xml
grep -q 'android.permission.INTERNET' "$M" || \
  sed -i 's#<application#<uses-permission android:name="android.permission.INTERNET"/>\n    <uses-permission android:name="android.permission.WAKE_LOCK"/>\n    <application#' "$M"
sed -i 's#android:label="[^"]*"#android:label="StreamTV" android:usesCleartextTraffic="true"#' "$M"
for G in android/app/build.gradle android/app/build.gradle.kts; do
  [ -f "$G" ] && sed -i 's/minSdk = flutter.minSdkVersion/minSdk = 21/; s/minSdkVersion flutter.minSdkVersion/minSdkVersion 21/' "$G" || true
done
echo "Android configuré."
