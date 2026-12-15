set -eu
app=org.vurze.atlas.release36
trap 'adb logcat -d >device.log; grep -E "MapleAtlas|SQLiteException|FATAL EXCEPTION|JNI DETECTED|Fatal signal" device.log | head -20 || true' EXIT
adb install Maple-*.apk
adb shell am start -W -n "$app/android.app.NativeActivity"
sleep 4
adb exec-out screencap -p >home.png
adb shell pidof "$app"
tap() { adb shell input tap "$1" "$2"; sleep 0.6; adb shell pidof "$app"; adb shell dumpsys window | grep -q "mCurrentFocus=.*$app"; }
capture() { adb exec-out screencap -p > "$1.png"; }
tap 264 1190
capture train
tap 147 82
tap 264 1395
capture gear
tap 147 82
tap 264 1590
capture next-quest
tap 147 82
tap 832 1000
capture alternate
if cmp -s home.png alternate.png || cmp -s train.png gear.png || cmp -s gear.png next-quest.png; then exit 1; fi
adb shell input swipe 572 1570 572 560 800
sleep 1
tap 264 1120
capture guide
tap 385 1680
tap 875 480
capture search
tap 930 221
tap 240 875
capture groups
tap 220 387
capture chairs
tap 240 1070
capture chair-detail
tap 916 87
capture bookmarked
if cmp -s groups.png chairs.png || cmp -s chairs.png chair-detail.png; then echo "Group navigation stalled"; exit 1; fi
tap 643 1680
capture quests
tap 925 1680
capture planner
tap 254 542
capture keypad
tap 137 418
tap 135 737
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
tap 222 840
capture saved
tap 215 338
capture reopened
tap 137 1680
tap 785 839
capture recent
if cmp -s saved.png recent.png || cmp -s chair-detail.png bookmarked.png; then
  echo "Save and return checks stalled"
  exit 1
fi

tap 136 1675
tap 850 118
capture tools
tap 635 90
capture journey
tap 350 420
capture navigator
tap 125 85
tap 340 667
capture chains
tap 340 667
capture chapter
tap 125 85
tap 125 85
tap 340 908
capture profits
tap 125 85
tap 340 1144
capture crafting
tap 340 907
capture pricing
tap 125 85
tap 125 85
tap 340 1370
capture completion
tap 125 85
tap 340 1545
capture timeline
tap 340 422
capture recorded
tap 340 660
capture checkpoints
if cmp -s checkpoints.png recorded.png || cmp -s checkpoints.png journey.png; then exit 1; fi
tap 888 85
if cmp -s journey.png timeline.png || cmp -s recorded.png navigator.png || cmp -s tools.png journey.png || cmp -s chains.png chapter.png || cmp -s crafting.png pricing.png || cmp -s recorded.png timeline.png; then exit 1; fi
tap 402 90
capture lab
tap 123 512
capture headgear
tap 345 900
capture try-item
tap 343 660
capture equipped
tap 330 668
capture scrolls
tap 338 672
capture trial
tap 896 86
tap 402 87
capture mannequin
tap 380 1386
capture comparison
tap 888 90
tap 402 87
tap 390 87
capture combat
tap 344 1140
capture timing
tap 338 907
capture faster
tap 888 90
tap 402 87
tap 620 87
capture advisor
tap 330 430
capture bosses
tap 330 430
capture boss
tap 340 907
capture survival
tap 340 1140
capture health
tap 330 430
capture defenses
tap 125 88
tap 125 88
tap 340 1140
capture optimizer
tap 330 430
capture full-set
tap 125 88
tap 125 88
tap 340 660
capture rotation
tap 330 430
capture sequence
tap 125 88
tap 125 88
tap 330 1370
capture progression
if cmp -s sequence.png rotation.png || cmp -s advisor.png progression.png || cmp -s optimizer.png full-set.png; then exit 1; fi
if cmp -s advisor.png bosses.png || cmp -s survival.png health.png || cmp -s optimizer.png rotation.png; then exit 1; fi
if cmp -s combat.png mannequin.png || cmp -s timing.png faster.png; then exit 1; fi
tap 888 90
if cmp -s tools.png lab.png || cmp -s lab.png headgear.png || cmp -s comparison.png mannequin.png; then exit 1; fi
tap 360 425
capture world
if cmp -s tools.png world.png; then exit 1; fi
tap 598 910
capture town
tap 434 635
capture start
tap 425 890
capture coordinates
tap 310 430
capture npcs
tap 560 430
tap 124 1250
tap 905 1250
capture zoomed
tap 140 88
tap 425 1125
tap 425 1360
capture trip
if cmp -s coordinates.png zoomed.png || cmp -s npcs.png zoomed.png; then exit 1; fi
tap 858 87
tap 426 664
capture farm
tap 317 1605
capture pan
tap 330 655
capture odds
tap 330 655
capture sample
if cmp -s pan.png odds.png || cmp -s odds.png sample.png; then exit 1; fi
tap 882 90
tap 317 900
tap 317 660
capture closet
tap 317 655
tap 317 426
capture collected
tap 882 90
adb shell input swipe 534 1500 534 350 700
sleep 1
tap 410 1040
capture settings
tap 414 421
capture night
tap 883 90
adb shell input swipe 534 1500 534 350 700
sleep 1
tap 410 1270
capture transfer
tap 414 421
sleep 2
tap 411 655
capture imported
tap 137 1680
capture new-profile
