#!/usr/bin/env bash
# Emulator test: install APK, open a video via ACTION_VIEW cold and warm.
set -u
OUT=emu-out; mkdir -p $OUT
PKG=dev.thiqa.player
adb install -r thiqa-player-debug.apk 2>&1 | tee $OUT/install.txt
adb push test.mp4 /sdcard/Download/test.mp4
adb shell am broadcast -a android.intent.action.MEDIA_SCANNER_SCAN_FILE -d file:///sdcard/Download/test.mp4 >/dev/null
sleep 5
adb shell content query --uri content://media/external/video/media --projection _id:_display_name | tee $OUT/mediastore.txt
ID=$(grep test.mp4 $OUT/mediastore.txt | head -1 | sed -E 's/.*_id=([0-9]+).*/\1/')
echo "MediaStore id=$ID"
CURI="content://media/external/video/media/$ID"
echo "--- handlers for video/mp4 content URI" | tee $OUT/handlers.txt
adb shell cmd package query-activities --brief -a android.intent.action.VIEW -t video/mp4 -d "$CURI" | tee -a $OUT/handlers.txt
adb shell monkey -p $PKG -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1
sleep 25
adb exec-out screencap -p > $OUT/launcher.png
adb shell pm grant $PKG android.permission.POST_NOTIFICATIONS 2>/dev/null
adb logcat -c
# COLD start with content:// URI (explicit package so we test our filter)
adb shell am force-stop $PKG
adb shell am start -W --grant-read-uri-permission -a android.intent.action.VIEW -d "$CURI" -t video/mp4 $PKG | tee $OUT/cold_start.txt
sleep 25
adb exec-out screencap -p > $OUT/cold_content.png
sleep 6
adb exec-out screencap -p > $OUT/cold_content_b.png
adb logcat -d > $OUT/logcat_cold.txt
adb shell dumpsys activity activities | grep -E "mResumedActivity|topResumedActivity" | tee $OUT/resumed_cold.txt
# WARM: app is open, send a second VIEW with file URI
adb shell am start -W -a android.intent.action.VIEW -d "file:///sdcard/Download/test.mp4" -t video/mp4 $PKG | tee $OUT/warm_start.txt
sleep 20
adb exec-out screencap -p > $OUT/warm_file.png
adb logcat -d > $OUT/logcat_all.txt
adb shell dumpsys activity activities | grep -E "mResumedActivity|topResumedActivity" | tee $OUT/resumed_warm.txt
# WARM with content:// and read grant (what a file manager / gallery sends)
adb shell am start -W --grant-read-uri-permission -a android.intent.action.VIEW -d "$CURI" -t video/mp4 $PKG | tee $OUT/warm_content_start.txt
sleep 20
adb exec-out screencap -p > $OUT/warm_content.png
sleep 6
adb exec-out screencap -p > $OUT/warm_content_b.png
adb logcat -d > $OUT/logcat_all.txt
# Chooser style: no package, to see that the system resolves to us
adb shell am force-stop $PKG
adb shell am start -W -a android.intent.action.VIEW -d "$CURI" -t video/mp4 | tee $OUT/implicit_start.txt
sleep 5
adb exec-out screencap -p > $OUT/implicit.png
exit 0
