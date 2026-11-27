#!/usr/bin/env bash
# ui.sh dump | tap <text|id|desc> | has <text|id|desc> | shot <name>  (shots go to $OUT)
ADB=~/Android/Sdk/platform-tools/adb
DIR=$(dirname "$0")
OUT=${OUT:-$DIR/raw}
mkdir -p "$OUT"
dump() { $ADB shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1; $ADB pull /sdcard/ui.xml "$DIR/ui.xml" >/dev/null 2>&1; }
find_xy() {
  python3 -I - "$DIR/ui.xml" "$1" <<'PY'
import sys, re, xml.etree.ElementTree as ET
want = sys.argv[2]
for n in ET.parse(sys.argv[1]).iter('node'):
    if want in (n.get('text'), n.get('content-desc'), n.get('resource-id')):
        a, b, c, d = map(int, re.findall(r'\d+', n.get('bounds')))
        print((a + c) // 2, (b + d) // 2); break
PY
}
case "$1" in
  dump)
    dump
    python3 -I - "$DIR/ui.xml" <<'PY'
import sys, xml.etree.ElementTree as ET
for n in ET.parse(sys.argv[1]).iter('node'):
    t, d, r = n.get('text'), n.get('content-desc'), n.get('resource-id')
    if (t or d or r) and not (r or '').startswith('com.android.systemui'):
        print(f"{r or '-'} | {t or ''} | {d or ''} | {n.get('bounds')}")
PY
    ;;
  tap) dump; xy=$(find_xy "$2"); [ -z "$xy" ] && { echo "not found: $2"; exit 1; }; $ADB shell input tap $xy && echo "tapped $2" ;;
  has) dump; [ -n "$(find_xy "$2")" ] ;;
  shot) $ADB exec-out screencap -p > "$OUT/$2.png" && echo "shot $2" ;;
esac
