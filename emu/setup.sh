#!/usr/bin/env bash
# setup.sh <ui lang> <source> <target>: fresh app, onboarding (shots 01-05), 5 starter decks, writes deck ids to $S/ids-<ui>.sh
S=$(dirname "$0"); A=~/Android/Sdk/platform-tools/adb; UI=$1; SRC=$2; DST=$3
$A shell settings put global sysui_demo_allowed 1
for c in "enter" "clock -e hhmm 0941" "battery -e level 100 -e plugged false" "network -e wifi show -e level 4" "network -e mobile hide" "notifications -e visible false"; do set -- $c; $A shell am broadcast -a com.android.systemui.demo -e command $c >/dev/null; done
$A shell pm clear com.ilyasqb.wordnest; $A shell input keyevent KEYCODE_WAKEUP; $A shell wm dismiss-keyguard
$A shell monkey -p com.ilyasqb.wordnest -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1; sleep 12
$S/ui.sh tap language-option-$UI; sleep 1.5
# Arabic switches to right-to-left: the app asks to be reopened
if $S/ui.sh has android:id/button1; then $S/ui.sh tap android:id/button1; $A shell am force-stop com.ilyasqb.wordnest; $A shell monkey -p com.ilyasqb.wordnest -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1; sleep 10; fi
$S/ui.sh shot 01-onboarding
$S/ui.sh tap onboarding-next; sleep 1.5; $S/ui.sh shot 02-onboarding-how
$S/ui.sh tap onboarding-next; sleep 1.5
$S/ui.sh tap onboarding-source-$SRC; $S/ui.sh tap onboarding-target-$DST; sleep 1; $S/ui.sh shot 03-onboarding-setup
$S/ui.sh tap onboarding-next; sleep 1.5; $S/ui.sh shot 04-onboarding-starter
$S/ui.sh tap onboarding-starter-yes; sleep 0.5; $S/ui.sh tap onboarding-finish; sleep 3
$S/ui.sh tap "Navigate up"; sleep 1.5; $S/ui.sh tap open-starter; sleep 2; $S/ui.sh tap starter-source-$SRC; sleep 1; $S/ui.sh tap starter-target-$DST; sleep 1.5; $S/ui.sh shot 05-starter-browser
for id in food nature home travel clothes; do
  for i in $(seq 1 25); do
    if $S/ui.sh has starter-en-a1-$id-add; then $S/ui.sh tap starter-en-a1-$id-add; sleep 2.5; $A shell input keyevent KEYCODE_BACK; break; fi
    $A shell input swipe 540 1500 540 900 250; sleep 0.4
  done
  $S/ui.sh has open-starter && { $S/ui.sh tap open-starter >/dev/null; sleep 2; }
  $S/ui.sh tap starter-source-$SRC >/dev/null; $S/ui.sh tap starter-target-$DST >/dev/null; sleep 1
done
$S/ui.sh tap "Navigate up"; sleep 2
ids=""; for k in 1 2 3; do ids="$ids $($S/ui.sh dump | grep -oE '^deck-row-[0-9a-f-]+ ' )"; $A shell input swipe 540 1500 540 700 250; sleep 1; done
python3 -I - "$S/ids-$UI.sh" $ids <<'PY'
import sys
seen=[]
for i in sys.argv[2:]:
    if i not in seen: seen.append(i)
names=['CLOTHES','TRAVEL','HOME_','NATURE','FOOD','GREET']
with open(sys.argv[1],'w') as f:
    for n,i in zip(names,seen): f.write(f'{n}={i}\n')
    f.write('open_deck() { for i in 1 2 3 4; do $S/ui.sh tap $1 >/dev/null && return 0; $A shell input swipe 540 1500 540 700 250; sleep 0.8; done; return 1; }\n')
print(len(seen),'decks')
PY
cat $S/ids-$UI.sh | head -6
