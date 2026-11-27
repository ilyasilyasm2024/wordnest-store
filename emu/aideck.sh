#!/usr/bin/env bash
# aideck.sh <ui> <src> <dst> <topic> <check answers file col>: retries the AI deck until terms look like $SRC (term found in learnt-language word list or not in translation list). Shots 29/30.
S=$(dirname "$0"); A=~/Android/Sdk/platform-tools/adb; UI=$1; SRC=$2; DST=$3; TOPIC=$4
for try in 1 2 3 4; do
  $A shell monkey -p com.ilyasqb.wordnest -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1; sleep 2; for b in 1 2 3; do $S/ui.sh has tab-decks && break; $S/ui.sh tap "Navigate up" >/dev/null || $A shell input keyevent KEYCODE_BACK; sleep 1.2; done
  $S/ui.sh tap tab-decks >/dev/null; sleep 1.5; $S/ui.sh has open-ai-deck || { $S/ui.sh tap open-starter >/dev/null; sleep 2; }
  $S/ui.sh tap open-ai-deck >/dev/null; sleep 2
  $S/ui.sh tap ai-to-new >/dev/null; $S/ui.sh tap ai-topic >/dev/null; $A shell input text "$TOPIC"; $A shell input keyevent KEYCODE_BACK; sleep 0.5
  $S/ui.sh tap ai-source-$SRC >/dev/null; $A shell input swipe 540 1400 540 1000 250; sleep 1; $S/ui.sh tap ai-target-$DST >/dev/null; sleep 0.5
  $A shell input swipe 540 900 540 1600 250; sleep 0.8
  $S/ui.sh dump > $S/cur.txt; b=$(grep "^ai-target-$DST " $S/cur.txt | grep -oE '\[[0-9]+,[0-9]+\]' | head -1 | tr -d '[]')
  x=${b%,*}; y=${b#*,}; if [ "$UI" = ar ]; then [ -n "$x" ] && [ "$x" -lt 300 ] && { $A shell input swipe 150 $((y+35)) 900 $((y+35)) 400; sleep 1; }; else [ -n "$x" ] && [ "$x" -gt 600 ] && { $A shell input swipe 900 $((y+35)) 150 $((y+35)) 400; sleep 1; }; fi
  $S/ui.sh shot 29-ai-deck-form
  $S/ui.sh tap ai-generate >/dev/null; for i in $(seq 1 25); do sleep 3; $S/ui.sh dump > $S/cur.txt; grep -q "ai-card-0-term" $S/cur.txt && break; done
  $A shell input swipe 540 1500 540 700 400; sleep 1
  $S/ui.sh dump > $S/cur.txt; grep -E "ai-card-[0-9]+-(term|translation)" $S/cur.txt | cut -d'|' -f2 | paste - - | head -6
  if [ -z "$CHECK" ] || python3 -I - $S/cur.txt "$CHECK" <<'PY'
import sys,re
lines=open(sys.argv[1]).read().splitlines()
terms=[l.split('|')[1].strip() for l in lines if re.match(r'ai-card-\d+-term ',l)]
bad=[t for t in terms if re.search(sys.argv[2],t)]
print('terms',len(terms),'bad',bad); sys.exit(1 if bad or not terms else 0)
PY
  then $S/ui.sh shot 30-ai-deck-result; echo "AI deck OK on try $try"; $S/ui.sh tap "Navigate up" >/dev/null; sleep 1.5; $S/ui.sh tap "Navigate up" >/dev/null; sleep 1.5; exit 0; fi
  $S/ui.sh tap "Navigate up" >/dev/null; sleep 1.5; $S/ui.sh tap OK >/dev/null 2>&1; $S/ui.sh tap android:id/button1 >/dev/null 2>&1; sleep 1
done
echo "AI deck still wrong"
