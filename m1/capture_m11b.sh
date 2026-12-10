#!/bin/bash
# capture-m11b.sh — seperti capture_m11.sh tapi untuk step4.txt/ack4.txt (M1.1b).
set -u
cd ~/workspace/paper-warrior/m1/shots || exit 1
rm -f step4.txt ack4.txt
last=""
while true; do
  if [ -f step4.txt ]; then
    cur=$(cat step4.txt)
    if [ "$cur" != "$last" ]; then
      last="$cur"
      sleep 0.15
      ffmpeg -y -v error -f x11grab -s 720x1280 -i :99 -frames:v 1 "$cur.png"
      echo "$cur" > ack4.txt
      if [ "$cur" = "m1-1b-tinta-pas-buang-kalah" ]; then
        echo "CAPTURE-M11B-DONE"
        break
      fi
    fi
  fi
  sleep 0.1
done
