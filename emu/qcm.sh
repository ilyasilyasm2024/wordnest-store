#!/usr/bin/env bash
# Prints the option id to tap for the current multiple-choice question ($1=wrong for a wrong one). Uses $ANSWERS (term<TAB>translation).
S=$(dirname "$0")
$S/ui.sh dump > $S/cur.txt
python3 -I - "$S/cur.txt" "$ANSWERS" "${1:-right}" <<'PY'
import sys
lines=open(sys.argv[1]).read().splitlines()
ans={}
for l in open(sys.argv[2]):
    t,f=l.rstrip('\n').split('\t'); ans.setdefault(t,[]).append(f)
term=next((l.split('|')[1].strip() for l in lines if l.startswith('choice-term ')),None)
opts=[(l.split('|')[0].strip().replace('-text',''),l.split('|')[1].strip()) for l in lines if l.startswith('choice-option-') and '-text' in l.split('|')[0]]
good=[o for o,t in opts if t in ans.get(term,[])]
bad=[o for o,t in opts if t not in ans.get(term,[])]
pick=(good if sys.argv[3]=='right' else bad) or [o for o,_ in opts]
print(pick[0] if pick else '')
PY
