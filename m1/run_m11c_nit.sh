#!/bin/bash
# run-m11c-nit.sh — jalankan driver nit-fix M1.1c di Xvfb :99 + capturer.
set -u
cd ~/workspace/paper-warrior/m1 || exit 1
rm -f shots/step5.txt shots/ack5.txt
OLD=$(ps -eo pid,args | awk '$0 ~ /Xvfb :99/ && $0 !~ /awk/ {print $1}')
if [ -n "$OLD" ]; then kill $OLD 2>/dev/null; sleep 1; fi
Xvfb :99 -screen 0 720x1280x24 +iglx &
XVFB_PID=$!
sleep 2
DISPLAY=:99 ~/workspace/dl/godot-4.3/Godot_v4.3-stable_linux.x86_64 --rendering-driver opengl3 -s driver_m11c_nit.gd > shots/m11c-nit.log 2>&1 &
GAME_PID=$!
timeout 120 ./capture_m11c_nit.sh
wait $GAME_PID 2>/dev/null
kill $XVFB_PID 2>/dev/null
echo "RUN-M11C-NIT-DONE"
