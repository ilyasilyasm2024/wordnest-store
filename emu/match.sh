#!/usr/bin/env bash
# Plays one round of the pairs game. SHOT=<name> takes a screenshot after 3 pairs. Uses $ANSWERS.
S=$(dirname "$0"); A=~/Android/Sdk/platform-tools/adb
$S/ui.sh dump > $S/cur.txt
python3 -I - $S/cur.txt "$ANSWERS" <<'EOF' > $S/pairs.txt
import sys,re
lines=open(sys.argv[1]).read().splitlines()
ans={}
for l in open(sys.argv[2]):
    t,f=l.rstrip('\n').split('\t'); ans.setdefault(t,set()).add(f)
def get(p):
    out=[]
    for l in lines:
        f=l.split('|')
        if l.startswith(p) and '-text' not in f[0]:
            a,b,c,d=map(int,re.findall(r'\d+',f[3])); out.append((f[2].strip(),(a+c)//2,(b+d)//2))
    return out
L=get('match-left-'); R=get('match-right-')
used=set()
for lt,lx,ly in L:
    for rt,rx,ry in R:
        if (rx,ry) not in used and rt in ans.get(lt,()): used.add((rx,ry)); print(lx,ly,rx,ry); break
EOF
n=0
while read -u 3 a b c d; do $A shell input tap $a $b </dev/null; sleep 0.4; $A shell input tap $c $d </dev/null; sleep 0.9; n=$((n+1)); [ $n = 3 ] && [ -n "$SHOT" ] && $S/ui.sh shot $SHOT; done 3< $S/pairs.txt
