#!/bin/bash
# capture-m1.sh — pantau shots/step.txt; tiap ganti langkah, tunggu 0.6 dtk,
# jepret PNG 720x1280, lalu ack. Berhenti sesudah lose.
set -u
cd ~/workspace/paper-warrior/m1/shots || exit 1
rm -f step.txt ack.txt *.png
last=""
while true; do
  if [ -f step.txt ]; then
    cur=$(cat step.txt)
    if [ "$cur" != "$last" ]; then
      last="$cur"
      sleep 0.6
      ffmpeg -y -v error -f x11grab -s 720x1280 -i :99 -frames:v 1 "$cur.png"
      echo "$cur" > ack.txt
      if [ "$cur" = "lose" ]; then
        echo "CAPTURE-DONE"
        break
      fi
    fi
  fi
  sleep 0.2
done
