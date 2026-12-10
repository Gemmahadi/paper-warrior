#!/bin/bash
# capture-m11c.sh — seperti capture_m11b.sh tapi untuk step5.txt/ack5.txt (M1.1c).
set -u
cd ~/workspace/paper-warrior/m1/shots || exit 1
rm -f step5.txt ack5.txt
last=""
while true; do
  if [ -f step5.txt ]; then
    cur=$(cat step5.txt)
    if [ "$cur" != "$last" ]; then
      last="$cur"
      sleep 0.15
      ffmpeg -y -v error -f x11grab -s 720x1280 -i :99 -frames:v 1 "$cur.png"
      echo "$cur" > ack5.txt
      if [ "$cur" = "m1-1c-mati-hp0-kalah-nitfix" ]; then
        echo "CAPTURE-M11C-NIT-DONE"
        break
      fi
    fi
  fi
  sleep 0.1
done
