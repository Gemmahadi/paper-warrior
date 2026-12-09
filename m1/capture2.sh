#!/bin/bash
# capture-m1-2.sh — seperti capture.sh tapi untuk step2.txt/ack2.txt.
set -u
cd ~/workspace/paper-warrior/m1/shots || exit 1
rm -f step2.txt ack2.txt
last=""
while true; do
  if [ -f step2.txt ]; then
    cur=$(cat step2.txt)
    if [ "$cur" != "$last" ]; then
      last="$cur"
      sleep 0.6
      ffmpeg -y -v error -f x11grab -s 720x1280 -i :99 -frames:v 1 "$cur.png"
      echo "$cur" > ack2.txt
      if [ "$cur" = "parry" ]; then
        echo "CAPTURE2-DONE"
        break
      fi
    fi
  fi
  sleep 0.2
done
