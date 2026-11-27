#!/usr/bin/env bash
# notif.sh <ui>: opens word notifications settings, sends a test, records the heads-up to $CLIPS/notif.mp4, frames in $S/frames-<ui>
S=$(dirname "$0"); A=~/Android/Sdk/platform-tools/adb; UI=$1
find_down() { for i in $(seq 1 12); do $S/ui.sh has $1 && return 0; $A shell input swipe 540 1500 540 900 250; sleep 0.4; done; return 1; }
$A shell monkey -p com.ilyasqb.wordnest -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1; sleep 2; $S/ui.sh tap OK >/dev/null 2>&1
for b in 1 2 3; do $S/ui.sh has tab-settings && break; $S/ui.sh tap "Navigate up" >/dev/null || $A shell input keyevent KEYCODE_BACK; sleep 1.2; done
$S/ui.sh tap tab-settings >/dev/null; sleep 1.5; for i in 1 2 3 4; do $A shell input swipe 540 600 540 1500 200; done
find_down section-word-notifications; $S/ui.sh dump | grep -qE "^word-notif-(on|off|test|every)" || $S/ui.sh tap section-word-notifications >/dev/null; sleep 1.5
find_down word-notif-test || { echo "no test button"; exit 1; }
$A shell am broadcast -a com.android.systemui.demo -e command notifications -e visible true >/dev/null; $A logcat -c
$A shell "rm -f /sdcard/notif.mp4; nohup screenrecord --bit-rate 8000000 --time-limit 16 /sdcard/notif.mp4 >/dev/null 2>&1 &"; sleep 1
$S/ui.sh tap word-notif-test >/dev/null; sleep 0.6; $S/ui.sh tap OK >/dev/null; $A shell input keyevent KEYCODE_HOME; sleep 17
mkdir -p $CLIPS; $A pull /sdcard/notif.mp4 $CLIPS/notif.mp4 >/dev/null; echo "headsup: $($A logcat -d | grep -c HeadsUpPinned)"
F=$S/frames-$UI; rm -rf $F; mkdir -p $F; ffmpeg -loglevel error -i $CLIPS/notif.mp4 -vf fps=2 $F/f%02d.png
$A shell am broadcast -a com.android.systemui.demo -e command notifications -e visible false >/dev/null
ffmpeg -loglevel error -y -i $CLIPS/notif.mp4 -vf "fps=1,scale=150:-1,tile=8x2" -frames:v 1 $S/notif-$UI.png
