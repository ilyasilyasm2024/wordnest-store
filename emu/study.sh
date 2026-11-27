#!/usr/bin/env bash
# study.sh <ui lang>: screenshots 06-27 (deck, flashcards, summary, QCM, write, listen, match, home, review, stats). Needs $OUT and $ANSWERS.
HSW="900 700 200 700"; [ "$1" = ar ] && HSW="200 700 900 700"
S=$(dirname "$0"); A=~/Android/Sdk/platform-tools/adb; UI=$1; . $S/ids-$UI.sh
back_home() { $A shell input swipe 540 1500 540 600 250; sleep 0.7; $S/ui.sh tap study-done >/dev/null || $S/ui.sh tap study-close >/dev/null; sleep 1.5; $S/ui.sh tap "Navigate up" >/dev/null; sleep 1.5; }
# flashcards (food)
open_deck $FOOD; sleep 2; $S/ui.sh shot 06-deck-modes
$A shell input swipe 540 1400 540 400 400; sleep 1.5; $S/ui.sh shot 07-deck-cards
$A shell input swipe 540 600 540 1700 300; $A shell input swipe 540 600 540 1700 300; sleep 1
$S/ui.sh tap mode-option-flashcard; $S/ui.sh tap study-deck; sleep 2.5; $S/ui.sh shot 08-flashcard-front
$S/ui.sh tap show-answer; sleep 1.5; $S/ui.sh shot 09-flashcard-back
n=0; for i in $(seq 1 14); do if $S/ui.sh has rate-good; then n=$((n+1)); if [ $n = 2 ] || [ $n = 5 ]; then $S/ui.sh tap rate-again >/dev/null; else $S/ui.sh tap rate-good >/dev/null; fi; sleep 1.5; elif $S/ui.sh has show-answer; then $S/ui.sh tap show-answer >/dev/null; sleep 1; else break; fi; done
$S/ui.sh shot 10-session-summary; $A shell input swipe 540 1500 540 500 300; sleep 1; $S/ui.sh shot 11-session-retry
$S/ui.sh tap study-done >/dev/null; sleep 1.5; $S/ui.sh tap "Navigate up" >/dev/null; sleep 1.5
# QCM (nature)
open_deck $NATURE; sleep 2; $S/ui.sh tap mode-option-choice >/dev/null; $S/ui.sh tap study-deck >/dev/null; sleep 2.5; $S/ui.sh shot 12-qcm
o=$($S/qcm.sh); $S/ui.sh tap $o >/dev/null; sleep 1; $S/ui.sh shot 13-qcm-correct; $S/ui.sh tap choice-continue >/dev/null; sleep 1.5
k=1; for i in $(seq 1 10); do o=$($S/qcm.sh $([ $k = 2 ] && echo wrong || echo right)); [ -z "$o" ] && break; $S/ui.sh tap $o >/dev/null; k=$((k+1)); sleep 1; [ $k = 3 ] && $S/ui.sh shot 14-qcm-wrong; $S/ui.sh tap choice-continue >/dev/null || break; sleep 1.5; done
back_home
# write (home)
open_deck $HOME_; sleep 2; $S/ui.sh tap mode-option-write >/dev/null; $S/ui.sh tap study-deck >/dev/null; sleep 2.5
$S/write.sh; sleep 0.5; $S/ui.sh shot 15-write-typing; $S/ui.sh tap write-check >/dev/null; sleep 1; $S/ui.sh shot 16-write-correct
$S/ui.sh tap write-continue >/dev/null; sleep 1.5
k=0; for i in $(seq 1 12); do $S/ui.sh has write-input || break; k=$((k+1)); if [ $k = 2 ]; then $S/write.sh typo; else $S/write.sh; fi; $S/ui.sh tap write-check >/dev/null; sleep 1; [ $k = 2 ] && $S/ui.sh shot 17-write-almost; $S/ui.sh tap write-continue >/dev/null || break; sleep 1.5; done
$S/ui.sh shot 18-goal-reached; back_home
# listen (travel): types the deck's words in order
open_deck $TRAVEL; sleep 2; $A shell input swipe $HSW 300; sleep 0.8; $S/ui.sh tap mode-option-listen >/dev/null; $S/ui.sh tap study-deck >/dev/null; sleep 3
k=0; while read -u 3 w; do $S/ui.sh has listen-input || break; k=$((k+1)); $S/ui.sh tap listen-input >/dev/null; $A shell input text "$(echo "$w" | sed 's/ /%s/g')" </dev/null; sleep 0.5; [ $k = 1 ] && $S/ui.sh shot 19-listen; $S/ui.sh tap listen-check >/dev/null; sleep 1; [ $k = 1 ] && $S/ui.sh shot 20-listen-result; $S/ui.sh tap listen-continue >/dev/null; sleep 1.5; [ $k = 8 ] && break; done 3< <(sed "s/ *([^)]*)//g" $S/travel-$UI.txt)
back_home
# match (greetings)
open_deck $GREET; sleep 2; $A shell input swipe $HSW 300; sleep 0.8; $S/ui.sh tap mode-option-match >/dev/null; $S/ui.sh tap study-deck >/dev/null; sleep 2.5; $S/ui.sh shot 21-match
SHOT=22-match-progress $S/match.sh; sleep 1; $S/ui.sh shot 23-match-done; $S/ui.sh tap match-continue >/dev/null; sleep 2
for r in 1 2 3; do $S/ui.sh has match-left-0 || break; $S/match.sh; sleep 1.5; $S/ui.sh tap match-continue >/dev/null; sleep 2; done
back_home
$A shell input swipe 540 700 540 1700 250; sleep 1; $S/ui.sh shot 24-decks-home
$S/ui.sh tap tab-review >/dev/null; sleep 2; $S/ui.sh shot 25-review
$S/ui.sh tap tab-stats >/dev/null; sleep 2; $S/ui.sh shot 26-stats; $A shell input swipe 540 1500 540 600 400; sleep 1; $S/ui.sh shot 27-stats-2
echo done study
