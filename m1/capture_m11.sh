#!/bin/bash
# capture-m11.sh — seperti capture2.sh tapi untuk step3.txt/ack3.txt (M1.1).
# Tidur cuma 0,15 dtk supaya jepretan tebasan kena masih di tengah ayunan.
# TIDAK menghapus *.png lama.
set -u
cd ~/workspace/paper-warrior/m1/shots || exit 1
rm -f step3.txt ack3.txt
last=""
while true; do
  if [ -f step3.txt ]; then
    cur=$(cat step3.txt)
    if [ "$cur" != "$last" ]; then
      last="$cur"
      sleep 0.15
      ffmpeg -y -v error -f x11grab -s 720x1280 -i :99 -frames:v 1 "$cur.png"
      echo "$cur" > ack3.txt
      if [ "$cur" = "m1-1-tebas-sesudah" ]; then
        echo "CAPTURE-M11-DONE"
        break
      fi
    fi
  fi
  sleep 0.1
done
