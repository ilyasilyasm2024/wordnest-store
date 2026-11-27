#!/usr/bin/env bash
# Types the learnt word for the prompt shown in write mode ($1=typo to drop the last letter). Uses $ANSWERS.
S=$(dirname "$0"); A=~/Android/Sdk/platform-tools/adb
$S/ui.sh dump > $S/cur.txt
w=$(python3 -I - "$S/cur.txt" "$ANSWERS" <<'PY'
import sys
lines=open(sys.argv[1]).read().splitlines()
p=next((l.split('|')[1].strip() for l in lines if l.startswith('write-prompt ')),None)
for l in open(sys.argv[2]):
    t,f=l.rstrip('\n').split('\t')
    if f==p: print(t); break
PY
)
w=$(echo "$w" | sed "s/ *([^)]*)//g")
[ -z "$w" ] && { echo "no word"; exit 1; }
[ "$1" = typo ] && w="${w%?}"
$S/ui.sh tap write-input >/dev/null; sleep 0.3
$A shell input text "$(echo "$w" | sed 's/ /%s/g')"; sleep 0.3
echo "typed $w"
