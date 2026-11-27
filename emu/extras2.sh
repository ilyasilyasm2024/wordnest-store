#!/usr/bin/env bash
# extras2.sh <ui>: heads-up notification (35 + notif.mp4 in $CLIPS), share (36), methods (37-38), dark (39-40), light card (41). Starts on the word notifications settings.
S=$(dirname "$0"); A=~/Android/Sdk/platform-tools/adb; UI=$1; . $S/ids-$UI.sh
find_down() { for i in $(seq 1 10); do $S/ui.sh has $1 && return 0; $A shell input swipe 540 1500 540 900 250; sleep 0.4; done; return 1; }
find_up() { for i in $(seq 1 10); do $S/ui.sh has $1 && return 0; $A shell input swipe 540 600 540 1400 250; sleep 0.4; done; return 1; }
launch() { $A shell monkey -p com.ilyasqb.wordnest -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1; sleep 2; $S/ui.sh tap OK >/dev/null 2>&1; }
find_down word-notif-test
$A shell am broadcast -a com.android.systemui.demo -e command notifications -e visible true >/dev/null; $A logcat -c
$A shell "rm -f /sdcard/notif.mp4; nohup screenrecord --bit-rate 8000000 --time-limit 16 /sdcard/notif.mp4 >/dev/null 2>&1 &"; sleep 1
$S/ui.sh tap word-notif-test >/dev/null; sleep 0.6; $S/ui.sh tap OK >/dev/null; $A shell input keyevent KEYCODE_HOME; sleep 17
mkdir -p $CLIPS; $A pull /sdcard/notif.mp4 $CLIPS/notif.mp4 >/dev/null; echo "headsup: $($A logcat -d | grep -c HeadsUpPinned)"
F=$S/frames-$UI; rm -rf $F; mkdir -p $F; ffmpeg -loglevel error -i $CLIPS/notif.mp4 -vf fps=2 $F/f%02d.png
$A shell am broadcast -a com.android.systemui.demo -e command notifications -e visible false >/dev/null
# share
launch; $S/ui.sh tap tab-decks >/dev/null; sleep 1.5; open_deck $NATURE; sleep 2; $S/ui.sh tap share-deck >/dev/null; sleep 2; $S/ui.sh shot 36-share
$A shell input keyevent KEYCODE_BACK; sleep 1; $A shell input keyevent KEYCODE_BACK; sleep 1
# methods
launch; $S/ui.sh tap tab-settings >/dev/null; sleep 1.5; find_up section-memorization || find_down section-memorization
$S/ui.sh has method-sm2 || $S/ui.sh tap section-memorization >/dev/null; sleep 1.5; $S/ui.sh shot 37-method-sm2
$S/ui.sh tap method-leitner >/dev/null; sleep 1.5; $S/ui.sh dump > $S/cur.txt
y=$(grep "^section-memorization " $S/cur.txt | grep -o "\[[0-9]*,[0-9]*\]" | head -1 | tr -d '[]' | cut -d, -f2); [ -n "$y" ] && [ $y -gt 300 ] && $A shell input swipe 540 $y 540 250 400; sleep 1
$S/ui.sh shot 38-method-leitner; $S/ui.sh tap method-sm2 >/dev/null; sleep 1
# dark
find_up section-appearance; $S/ui.sh tap section-appearance >/dev/null; sleep 1; $S/ui.sh tap theme-option-dark >/dev/null; sleep 1.5
$S/ui.sh tap tab-decks >/dev/null; sleep 1.5; $A shell input swipe 540 700 540 1700 250; sleep 1; $S/ui.sh shot 39-decks-dark
open_deck $NATURE; sleep 2; $S/ui.sh tap mode-option-flashcard >/dev/null; $S/ui.sh tap study-deck >/dev/null; sleep 2.5; $S/ui.sh tap show-answer >/dev/null; sleep 1.5; $S/ui.sh shot 40-flashcard-dark
$S/ui.sh tap study-close >/dev/null; sleep 1.5; $S/ui.sh tap "Navigate up" >/dev/null; sleep 1
# light again
$S/ui.sh tap tab-settings >/dev/null; sleep 1.5; for i in $(seq 1 8); do $S/ui.sh has theme-option-light && break; $S/ui.sh has section-appearance && $S/ui.sh tap section-appearance >/dev/null; $A shell input swipe 540 600 540 1400 250; sleep 0.4; done
$S/ui.sh tap theme-option-light >/dev/null; sleep 1; $S/ui.sh tap tab-decks >/dev/null; sleep 1.5
open_deck $NATURE; sleep 2; $S/ui.sh tap mode-option-flashcard >/dev/null; $S/ui.sh tap study-deck >/dev/null; sleep 2.5; $S/ui.sh tap show-answer >/dev/null; sleep 1.5
$S/ui.sh tap rate-good >/dev/null; sleep 1.5; $S/ui.sh tap show-answer >/dev/null; sleep 1.5; $S/ui.sh shot 41-flashcard-light
$S/ui.sh dump | grep card-back-translation | cut -d'|' -f2
echo done extras2
