#!/usr/bin/env bash
set -u
OUT=emu-out; mkdir -p $OUT
PKG=dev.thiqa.player
adb install -r thiqa-player-debug.apk | tee $OUT/install.txt
adb push test.mp4 /sdcard/Download/test.mp4
adb shell am broadcast -a android.intent.action.MEDIA_SCANNER_SCAN_FILE -d file:///sdcard/Download/test.mp4 >/dev/null
sleep 5
adb shell content query --uri content://media/external/video/media --projection _id:_display_name | tee $OUT/mediastore.txt
ID=$(grep test.mp4 $OUT/mediastore.txt | head -1 | sed -E 's/.*_id=([0-9]+).*/\1/')
CURI="content://media/external/video/media/$ID"
adb shell am start -W --grant-read-uri-permission -a android.intent.action.VIEW -d "$CURI" -t video/mp4 $PKG
sleep 25
adb exec-out screencap -p > $OUT/c0_playing.png
adb shell input tap 320 160
sleep 1
adb exec-out screencap -p > $OUT/c1_tap.png
sleep 1
adb exec-out screencap -p > $OUT/c2_tap.png
adb shell input swipe 300 200 300 100 200
sleep 1
adb exec-out screencap -p > $OUT/c3_swipe.png
adb shell wm size > $OUT/wm.txt
exit 0
