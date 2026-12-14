set -eu
app=org.vurze.atlas.preview24
trap 'adb logcat -d >device.log; grep -E "MapleAtlas|SQLiteException|FATAL EXCEPTION|JNI DETECTED|Fatal signal" device.log | head -20 || true' EXIT
adb install Maple-*.apk
adb shell am start -W -n "$app/android.app.NativeActivity"
sleep 4
adb exec-out screencap -p >home.png
adb shell pidof "$app"
tap() { adb shell input tap "$1" "$2"; sleep 0.6; adb shell pidof "$app"; }
capture() { adb exec-out screencap -p > "$1.png"; }
tap 264 1110
capture guide
tap 385 1840
tap 875 479
capture search
tap 643 1840
capture quests
tap 925 1840
capture planner
tap 254 542
capture keypad
tap 137 418
tap 135 734
tap 816 894
capture edited
adb shell input swipe 572 1610 572 361 800
sleep 1
capture skills
adb shell am force-stop "$app"
adb shell am start -W -n "$app/android.app.NativeActivity"
sleep 2
adb shell pidof "$app"
capture restored
