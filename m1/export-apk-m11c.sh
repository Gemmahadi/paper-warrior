#!/bin/bash
# Paper Warrior M1.1c APK tes — SATU exec: regen proxy + CA import + export (CA/kredensial berotasi).
# Pola: ~/workspace/warung-v0932-export.sh (terbukti). Debug-signed, bukan rilis Play.
# Pakai: export-apk-m11c.sh
export LANG=C.utf8 LC_ALL=C.utf8
set -u
PROJECT=~/workspace/paper-warrior/m1
OUT=~/workspace/your_files/PaperWarrior-M1.1c-test.apk
LOG=~/workspace/paper-warrior/m1/export-m11c-apk.log
JDK=~/workspace/cpn/dl/jdk-17.0.11+9
GODOT=~/workspace/dl/godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64

echo "== 1. regen gradle props =="
python3 ~/workspace/regen_gradle_props.py || exit 1

echo "== 2. heap + workers (sesudah regen, regen menimpa) =="
for f in ~/.gradle/gradle.properties /root/.gradle/gradle.properties; do
  [ -f "$f" ] || continue
  sed -i 's|^org.gradle.jvmargs=.*|org.gradle.jvmargs=-Xmx1024m -XX:MaxMetaspaceSize=256m -XX:+UseSerialGC -Dfile.encoding=UTF-8|' "$f"
  grep -q "^org.gradle.workers.max=" "$f" || echo "org.gradle.workers.max=1" >> "$f"
  sed -i 's|^org.gradle.workers.max=.*|org.gradle.workers.max=1|' "$f"
done

echo "== 3. android/build gradle.properties heap hemat =="
if [ -f "$PROJECT/android/build/gradle.properties" ]; then
  sed -i 's|^org.gradle.jvmargs=.*|org.gradle.jvmargs=-Xmx1024m -XX:MaxMetaspaceSize=256m -XX:+UseSerialGC -Djava.net.preferIPv4Stack=true -Dfile.encoding=UTF-8|' "$PROJECT/android/build/gradle.properties"
  grep -q "^org.gradle.workers.max=" "$PROJECT/android/build/gradle.properties" || echo "org.gradle.workers.max=1" >> "$PROJECT/android/build/gradle.properties"
fi

echo "== 4. CA egress -> cacerts JDK =="
"$JDK/bin/keytool" -delete -cacerts -alias hatch-egress-ca -storepass changeit 2>/dev/null
"$JDK/bin/keytool" -importcert -cacerts -alias hatch-egress-ca \
  -file /usr/local/share/ca-certificates/hatch-egress-ca.crt \
  -storepass changeit -noprompt || exit 1
echo "-- fingerprint file sistem --"
openssl x509 -in /usr/local/share/ca-certificates/hatch-egress-ca.crt -noout -fingerprint -sha256
echo "-- fingerprint cacerts --"
"$JDK/bin/keytool" -list -cacerts -alias hatch-egress-ca -storepass changeit 2>/dev/null | grep -i SHA256

echo "== 5. export (debug / Android) =="
export GRADLE_USER_HOME=/home/hatch/.gradle
export JAVA_HOME="$JDK"
export ANDROID_HOME=/home/hatch/workspace/cpn/dl/android_sdk
export JAVA_TOOL_OPTIONS="-Djava.net.preferIPv4Stack=true -Dfile.encoding=UTF-8 -Xmx1024m -XX:MaxMetaspaceSize=256m -XX:+UseSerialGC"
cd "$PROJECT"
rm -rf android/build/build 2>/dev/null
"$GODOT" --headless --path . --export-debug "Android" "$OUT" 2>&1 | tee "$LOG" | tail -25
echo "EXPORT_EXIT=${PIPESTATUS[0]}"
ls -la "$OUT" 2>/dev/null
