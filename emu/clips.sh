#!/usr/bin/env bash
# clips.sh <ui> <ai word>: records flash, qcm, write, match, ai, stats clips into $CLIPS. Needs $ANSWERS.
HSW="900 700 200 700"; [ "$1" = ar ] && HSW="200 700 900 700"
S=$(dirname "$0"); A=~/Android/Sdk/platform-tools/adb; UI=$1; WORD=$2; . $S/ids-$UI.sh
home() { $A shell monkey -p com.ilyasqb.wordnest -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1; sleep 2; $S/ui.sh tap OK >/dev/null 2>&1; for b in 1 2 3 4; do $S/ui.sh has tab-decks && break; $S/ui.sh tap study-close >/dev/null || $S/ui.sh tap "Navigate up" >/dev/null || $A shell input keyevent KEYCODE_BACK; sleep 1.2; done; $S/ui.sh tap tab-decks >/dev/null; sleep 1; $A shell input swipe 540 700 540 1700 250; sleep 0.8; }
type_slow() { for ((i=0;i<${#1};i++)); do c="${1:$i:1}"; [ "$c" = " " ] && c="%s"; $A shell input text "$c"; done; }
# flashcards (clothes deck: new cards)
home; open_deck $CLOTHES; sleep 2; $S/ui.sh tap mode-option-flashcard >/dev/null; $S/ui.sh tap study-deck >/dev/null; sleep 2.5
$S/ui.sh dump > $S/cur.txt; sy=$(grep "^show-answer " $S/cur.txt | grep -oE '\[[0-9]+,[0-9]+\]\[[0-9]+,[0-9]+\]' | python3 -c "import sys,re;a,b,c,d=map(int,re.findall(r'\d+',sys.stdin.read()));print((a+c)//2,(b+d)//2)")
$S/rec.sh start flash; sleep 1.2; $A shell input tap $sy; sleep 2.4; $S/ui.sh tap rate-good >/dev/null; sleep 1.2; $A shell input tap $sy; sleep 2.6; $S/rec.sh stop flash
$S/ui.sh dump | grep -E "card-front-term|card-back-translation" | cut -d'|' -f2 | tr '\n' ' '; echo
# QCM (travel)
home; open_deck $TRAVEL; sleep 2; $S/ui.sh tap mode-option-choice >/dev/null; $S/ui.sh tap study-deck >/dev/null; sleep 2.5
o1=$($S/qcm.sh); grep "^choice-term " $S/cur.txt | cut -d'|' -f2; $S/rec.sh start qcm; sleep 1.2; $S/ui.sh tap $o1 >/dev/null; sleep 1.8; $S/ui.sh tap choice-continue >/dev/null; sleep 1.2
o2=$($S/qcm.sh); grep "^choice-term " $S/cur.txt | cut -d'|' -f2; $S/ui.sh tap $o2 >/dev/null; sleep 1.8; $S/rec.sh stop qcm
# write (greetings)
home; open_deck $GREET; sleep 2; $S/ui.sh tap mode-option-write >/dev/null; $S/ui.sh tap study-deck >/dev/null; sleep 2.5
$S/ui.sh dump > $S/cur.txt; p=$(grep "^write-prompt " $S/cur.txt | cut -d'|' -f2 | xargs); w=$(awk -F'\t' -v p="$p" '$2==p{print $1; exit}' $ANSWERS); echo "write: $p -> $w"
$S/rec.sh start write; sleep 1.2; $S/ui.sh tap write-input >/dev/null; sleep 0.5; type_slow "$w"; sleep 0.6; $S/ui.sh tap write-check >/dev/null; sleep 2.2; $S/rec.sh stop write
# match (food)
home; open_deck $FOOD; sleep 2; $A shell input swipe $HSW 300; sleep 0.8; $S/ui.sh tap mode-option-match >/dev/null; $S/ui.sh tap study-deck >/dev/null; sleep 2.5
$S/rec.sh start match; sleep 1; $S/match.sh; sleep 1.5; $S/rec.sh stop match; grep -E "match-left-[0-9]-text" $S/cur.txt | cut -d'|' -f2 | tr '\n' ' '; echo
# AI suggest (nature deck editor); WORD=- skips it
if [ "$WORD" != - ]; then
home; open_deck $NATURE; sleep 2; $S/ui.sh tap add-card >/dev/null; sleep 2
$S/rec.sh start ai; sleep 1; $S/ui.sh tap card-term-input >/dev/null; type_slow "$WORD"; $A shell input keyevent KEYCODE_BACK; sleep 0.5; $S/ui.sh tap ai-suggest >/dev/null
for i in $(seq 1 12); do sleep 1; $S/ui.sh has ai-use-suggestion && break; done; sleep 1.5; $S/ui.sh tap ai-use-suggestion >/dev/null; sleep 2; $S/rec.sh stop ai
$S/ui.sh dump | grep -E "card-translation-input|card-example-input" | cut -d'|' -f2
$A shell input keyevent KEYCODE_BACK; sleep 1; $S/ui.sh tap android:id/button1 >/dev/null 2>&1; $S/ui.sh tap "Navigate up" >/dev/null 2>&1; sleep 1
fi
# home + stats
home; $S/rec.sh start stats; sleep 1.5; $A shell input swipe 540 1500 540 700 900; sleep 1.5; $S/ui.sh tap tab-stats >/dev/null; sleep 2; $A shell input swipe 540 1500 540 600 1200; sleep 2; $S/rec.sh stop stats
$S/ui.sh dump | grep -iE "%" | cut -d'|' -f2 | head -3
