#!/usr/bin/env bash
# clips2.sh <ui> [qcm] [write]: re-record the QCM clip (2 questions) and/or the write clip (skips prompts with 2 possible answers)
S=$(dirname "$0"); A=~/Android/Sdk/platform-tools/adb; UI=$1; shift; . $S/ids-$UI.sh
home() { $A shell monkey -p com.ilyasqb.wordnest -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1; sleep 2; $S/ui.sh tap OK >/dev/null 2>&1; for b in 1 2 3 4; do $S/ui.sh has tab-decks && break; $S/ui.sh tap study-close >/dev/null || $S/ui.sh tap "Navigate up" >/dev/null || $A shell input keyevent KEYCODE_BACK; sleep 1.2; done; $S/ui.sh tap tab-decks >/dev/null; sleep 1; $A shell input swipe 540 700 540 1700 250; sleep 0.8; }
type_slow() { for ((i=0;i<${#1};i++)); do c="${1:$i:1}"; [ "$c" = " " ] && c="%s"; $A shell input text "$c"; done; }
xy() { grep "^$1 " $S/cur.txt | head -1 | grep -oE '\[[0-9]+,[0-9]+\]\[[0-9]+,[0-9]+\]' | python3 -c "import sys,re;a,b,c,d=map(int,re.findall(r'\d+',sys.stdin.read()));print((a+c)//2,(b+d)//2)"; }
for what in "$@"; do
if [ $what = qcm ]; then
  home; open_deck $HOME_; sleep 2; $S/ui.sh tap mode-option-choice >/dev/null; $S/ui.sh tap study-deck >/dev/null; sleep 2.5
  o1=$($S/qcm.sh); t1=$(grep "^choice-term " $S/cur.txt | cut -d'|' -f2); p1=$(xy $o1)
  $S/rec.sh start qcm; sleep 1.2; $A shell input tap $p1; sleep 1.8; $S/ui.sh dump > $S/cur.txt; $A shell input tap $(xy choice-continue); sleep 1.2
  o2=$($S/qcm.sh); t2=$(grep "^choice-term " $S/cur.txt | cut -d'|' -f2); $A shell input tap $(xy $o2); sleep 3.5; $S/rec.sh stop qcm; sleep 1; $A exec-out screencap -p > $CLIPS/qcm-end.png
  $S/ui.sh dump | grep -E "choice-feedback" | cut -d'|' -f2; echo "qcm: $t1 / $t2"
fi
if [ $what = write ]; then
  home; open_deck $NATURE; sleep 2; $S/ui.sh tap mode-option-write >/dev/null; $S/ui.sh tap study-deck >/dev/null; sleep 2.5
  for k in 1 2 3 4 5; do
    $S/ui.sh dump > $S/cur.txt; p=$(grep "^write-prompt " $S/cur.txt | cut -d'|' -f2 | xargs); n=$(awk -F'\t' -v p="$p" '$2==p' $ANSWERS | wc -l); w=$(awk -F'\t' -v p="$p" '$2==p{print $1; exit}' $ANSWERS)
    [ "$n" = 1 ] && LC_ALL=C grep -qv '[^ -~]' <<< "$w" && break
    $S/ui.sh tap write-input >/dev/null; $A shell input text "$(echo "$w" | sed 's/ /%s/g')"; $S/ui.sh tap write-check >/dev/null; sleep 1; $S/ui.sh tap write-continue >/dev/null; sleep 1.5
  done
  echo "write: $p -> $w"
  $S/rec.sh start write; sleep 1.2; $S/ui.sh tap write-input >/dev/null; sleep 0.5; type_slow "$w"; sleep 0.6; $S/ui.sh tap write-check >/dev/null; sleep 2.2; $S/rec.sh stop write; sleep 1; $A exec-out screencap -p > $CLIPS/write-end.png
  $S/ui.sh dump | grep -E "write-feedback" | cut -d'|' -f2
fi
done
