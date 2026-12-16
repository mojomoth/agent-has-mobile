#!/usr/bin/env bash
set -euo pipefail
trap './phone stop' EXIT
./phone start
./phone start
# Build a tiny local, permission-free test APK using only the runner's SDK.
tools=$(find "$ANDROID_HOME/build-tools" -mindepth 1 -maxdepth 1 -type d | sort -V | tail -1)
jar=$(find "$ANDROID_HOME/platforms" -name android.jar | sort -V | tail -1)
tmp=$(mktemp -d)
(
    cd "$tmp"
    cat > AndroidManifest.xml <<'XML'
<manifest xmlns:android="http://schemas.android.com/apk/res/android" package="org.example.agentphone">
  <uses-sdk android:minSdkVersion="23" android:targetSdkVersion="34"/>
  <application android:label="Agent Phone">
    <activity android:name=".Main" android:exported="true">
      <intent-filter>
        <action android:name="android.intent.action.MAIN"/>
        <category android:name="android.intent.category.LAUNCHER"/>
      </intent-filter>
    </activity>
  </application>
</manifest>
XML
    "$tools/aapt" package -M AndroidManifest.xml -I "$jar" -F demo.apk
    cat > Main.java <<'JAVA'
package org.example.agentphone;
public class Main extends android.app.Activity {
    public void onCreate(android.os.Bundle state) {
        super.onCreate(state);
        android.widget.EditText input = new android.widget.EditText(this);
        input.setHint("Enter text");
        setContentView(input);
        input.requestFocus();
    }
}
JAVA
    javac --release 8 -classpath "$jar" Main.java
    "$tools/d8" --lib "$jar" --min-api 23 Main.class
    zip -q demo.apk classes.dex
    keytool -genkeypair -keystore demo.jks -storepass android -keypass android \
        -alias demo -keyalg RSA -dname CN=Demo
    "$tools/apksigner" sign --ks demo.jks --ks-pass pass:android demo.apk
)
./phone install "$tmp/demo.apk"
adb="$HOME/.local/share/agent-has-mobile/sdk/platform-tools/adb"
"$adb" -s emulator-5580 shell pm path org.example.agentphone
./phone open org.example.agentphone
sleep 2
"$adb" -s emulator-5580 shell dumpsys activity activities | grep -iE 'resumed.*org.example.agentphone'
./phone type '안드로이드'
./phone ui | tee /tmp/app-ui
grep -q '안드로이드' /tmp/app-ui
./phone shot app.png

./phone settings
./phone ui | tee /tmp/phone-ui
grep -qi 'Network' /tmp/phone-ui
./phone shot settings.png
file settings.png | grep 'PNG image data'
./phone tap 'Network & internet'
./phone ui | tee /tmp/network-ui
grep -qi 'Airplane mode' /tmp/network-ui
./phone shot network.png
./phone swipe 360 950 360 400
./phone back
./phone home
