#!/bin/bash
# run-m11b.sh — jalankan driver tes M1.1b di Xvfb :99 + capturer, lalu bereskan.
set -u
cd ~/workspace/paper-warrior/m1 || exit 1
rm -f shots/step4.txt shots/ack4.txt
# Xvfb lama di :99 dimatikan via PID eksplisit (bukan pkill -f).
OLD=$(ps -eo pid,args | awk '$0 ~ /Xvfb :99/ && $0 !~ /awk/ {print $1}')
if [ -n "$OLD" ]; then kill $OLD 2>/dev/null; sleep 1; fi
Xvfb :99 -screen 0 720x1280x24 +iglx &
XVFB_PID=$!
sleep 2
DISPLAY=:99 ~/workspace/dl/godot-4.3/Godot_v4.3-stable_linux.x86_64 --rendering-driver opengl3 -s driver_m11b.gd > shots/m11b.log 2>&1 &
GAME_PID=$!
timeout 90 ./capture_m11b.sh
wait $GAME_PID 2>/dev/null
kill $XVFB_PID 2>/dev/null
echo "RUN-M11B-DONE"
