#!/usr/bin/env bash
# extras.sh <ui> <src> <dst> <ai topic> <word for AI suggest>: screenshots 28-41. The Gemini key is read from the chat transcript and only typed into the emulator.
S=$(dirname "$0"); A=~/Android/Sdk/platform-tools/adb; UI=$1; SRC=$2; DST=$3; TOPIC=$4; WORD=$5; . $S/ids-$UI.sh
find_down() { for i in $(seq 1 10); do $S/ui.sh has $1 && return 0; $A shell input swipe 540 1500 540 900 250; sleep 0.4; done; return 1; }
find_up() { for i in $(seq 1 10); do $S/ui.sh has $1 && return 0; $A shell input swipe 540 600 540 1400 250; sleep 0.4; done; return 1; }
# AI settings
$S/ui.sh tap tab-settings >/dev/null; sleep 1.5; find_down section-ai; $S/ui.sh tap section-ai >/dev/null; sleep 1.5; $S/ui.sh tap ai-provider-gemini >/dev/null; sleep 1.5
$S/ui.sh tap ai-key-input >/dev/null; sleep 0.5
K=$(grep -o 'AQ\.[A-Za-z0-9_-]\{30,\}' /home/iqabbal/.claude/projects/-home-iqabbal-Desktop-flash-card-react-native-app/1d51b0d6-dfdf-4870-9e6b-c3d85104aa77.jsonl | head -1); $A shell input text "$K"; unset K
$A shell input keyevent KEYCODE_BACK; sleep 1; $S/ui.sh tap ai-load-models >/dev/null; sleep 6
$S/ui.sh tap ai-model-gemini-3.5-flash-lite >/dev/null; sleep 1; find_down ai-save-test; $S/ui.sh tap ai-save-test >/dev/null; sleep 10
$S/ui.sh has ai-test-ok && echo "AI key OK" || echo "AI key NOT ok"
$A shell input swipe 540 1100 540 1500 250; sleep 1; $S/ui.sh shot 28-ai-settings
# AI deck
$S/ui.sh tap tab-decks >/dev/null; sleep 1.5; $S/ui.sh tap open-starter >/dev/null; sleep 2; $S/ui.sh tap open-ai-deck >/dev/null; sleep 2
$S/ui.sh tap ai-to-new >/dev/null; $S/ui.sh tap ai-topic >/dev/null; $A shell input text "$TOPIC"; $A shell input keyevent KEYCODE_BACK; sleep 0.5
$S/ui.sh tap ai-source-$SRC >/dev/null; $A shell input swipe 540 1400 540 1000 250; sleep 1; $S/ui.sh tap ai-target-$DST >/dev/null; sleep 0.5
$A shell input swipe 540 900 540 1600 250; sleep 0.8
$S/ui.sh dump > $S/cur.txt; y=$(grep "^ai-target-$DST " $S/cur.txt | grep -oE '\]\[[0-9]+,[0-9]+\]$' | head -1); x2=$(grep "^ai-target-$DST " $S/cur.txt | grep -oE '\[[0-9]+,[0-9]+\]' | head -1 | tr -d '[]' | cut -d, -f1)
ty=$(grep "^ai-target-$DST " $S/cur.txt | grep -oE '\[[0-9]+,[0-9]+\]' | head -1 | tr -d '[]' | cut -d, -f2)
[ -n "$x2" ] && [ "$x2" -gt 700 ] && { $A shell input swipe 900 $((ty+35)) 150 $((ty+35)) 400; sleep 1; }
$S/ui.sh shot 29-ai-deck-form
$S/ui.sh tap ai-generate >/dev/null; for i in $(seq 1 25); do sleep 3; $S/ui.sh dump > $S/cur.txt; grep -q "ai-card-0-term" $S/cur.txt && break; done
$A shell input swipe 540 1500 540 700 400; sleep 1; $S/ui.sh shot 30-ai-deck-result
$S/ui.sh dump | grep -E "ai-card-[0-3]-(term|translation)" | cut -d'|' -f1,2
$S/ui.sh tap "Navigate up" >/dev/null; sleep 1.5; $S/ui.sh tap "Navigate up" >/dev/null; sleep 1.5
# AI suggest in the card editor
$A shell input swipe 540 700 540 1700 250; sleep 1; open_deck $FOOD; sleep 2; $S/ui.sh tap add-card >/dev/null; sleep 2
$S/ui.sh tap card-term-input >/dev/null; $A shell input text "$WORD"; $A shell input keyevent KEYCODE_BACK; sleep 0.5
$S/ui.sh tap ai-suggest >/dev/null; for i in $(seq 1 12); do sleep 1; $S/ui.sh has ai-use-suggestion && break; done; sleep 1
$S/ui.sh shot 31-ai-suggest; $S/ui.sh tap ai-use-suggestion >/dev/null; sleep 1; $S/ui.sh shot 32-ai-used
$S/ui.sh dump | grep -E "card-(translation|example)" | cut -d'|' -f1,2
$A shell input swipe 540 1500 540 600 300; sleep 0.8; $S/ui.sh tap card-save >/dev/null; sleep 1.5
# word notifications
$S/ui.sh tap tab-settings >/dev/null || { $S/ui.sh tap "Navigate up" >/dev/null; sleep 1.5; $S/ui.sh tap tab-settings >/dev/null; }; sleep 1.5
find_up section-word-notifications || find_down section-word-notifications; $S/ui.sh has word-notif-on || $S/ui.sh tap section-word-notifications >/dev/null; sleep 1.5; find_down word-notif-on; $S/ui.sh tap word-notif-on >/dev/null; sleep 2.5
$A shell uiautomator dump /sdcard/ui.xml >/dev/null; $A pull /sdcard/ui.xml $S/ui.xml >/dev/null
xy=$(python3 -I -c "
import re,xml.etree.ElementTree as ET
for n in ET.parse('$S/ui.xml').iter('node'):
    if n.get('resource-id')=='com.android.permissioncontroller:id/permission_allow_button':
        a,b,c,d=map(int,re.findall(r'\d+',n.get('bounds'))); print((a+c)//2,(b+d)//2); break"); [ -n "$xy" ] && $A shell input tap $xy; sleep 2
$S/ui.sh tap word-notif-deck-${FOOD#deck-row-} >/dev/null; $S/ui.sh tap word-notif-deck-${NATURE#deck-row-} >/dev/null
$A shell input swipe 540 1400 540 800 300; sleep 1; $S/ui.sh tap word-notif-every-30 >/dev/null; sleep 3
# 1.3.3 can hit Android's 500 alarms limit when settings change fast (fixed for 1.3.4): off, wait, on
$S/ui.sh tap android:id/button1 >/dev/null 2>&1; $S/ui.sh tap OK >/dev/null 2>&1
find_up word-notif-off; $S/ui.sh tap word-notif-off >/dev/null; sleep 6; $S/ui.sh tap word-notif-on >/dev/null; sleep 30
echo "alarms: $($A shell dumpsys alarm | grep -A1 'com.ilyasqb.wordnest' | grep -c 'RTC_WAKEUP\|ELAPSED')"
$S/ui.sh has android:id/alertTitle && echo "ALERT still shown"
find_up word-notif-deck-${FOOD#deck-row-}; $S/ui.sh shot 33-word-notif
find_down word-notif-test; $S/ui.sh shot 34-word-notif-2
echo done extras-1
