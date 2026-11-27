#!/usr/bin/env bash
# rec.sh start <name> | rec.sh stop <name>   (clips go to $CLIPS)
A=~/Android/Sdk/platform-tools/adb; S=$(dirname "$0"); C=${CLIPS:-$S/clips}; mkdir -p $C
case "$1" in
  start) $A shell "rm -f /sdcard/$2.mp4; nohup screenrecord --bit-rate 8000000 --time-limit 60 /sdcard/$2.mp4 >/dev/null 2>&1 &"; sleep 0.8 ;;
  stop) $A shell pkill -INT screenrecord; sleep 1.5; $A exec-out screencap -p > $C/$2-end.png; $A pull /sdcard/$2.mp4 $C/$2.mp4 >/dev/null && echo "clip $2 $(ffprobe -v error -show_entries format=duration -of csv=p=0 $C/$2.mp4)s" ;;
esac
