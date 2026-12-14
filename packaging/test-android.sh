set -eu
app=org.vurze.atlas.preview24
trap 'adb logcat -d >device.log; grep -E "MapleAtlas|SQLiteException|FATAL EXCEPTION|JNI DETECTED|Fatal signal" device.log | head -20 || true' EXIT
adb install Maple-*.apk
adb shell am start -W -n "$app/android.app.NativeActivity"
sleep 4
adb exec-out screencap -p >home.png
adb shell pidof "$app"
