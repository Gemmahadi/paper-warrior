#!/bin/bash
# regression_ack.sh <stepfile> <ackfile> <laststep> — jawab ack TANPA jepret,
# buat jalanin driver lama (driver_test.gd / driver_test2.gd) tanpa
# menghapus screenshot yang sudah ada (capture.sh me-rm *.png!).
set -u
cd ~/workspace/paper-warrior/m1/shots || exit 1
STEP="$1"; ACK="$2"; LAST="$3"
rm -f "$STEP" "$ACK"
last=""
while true; do
  if [ -f "$STEP" ]; then
    cur=$(cat "$STEP")
    if [ "$cur" != "$last" ]; then
      last="$cur"
      echo "$cur" > "$ACK"
      if [ "$cur" = "$LAST" ]; then echo "ACK-DONE $cur"; break; fi
    fi
  fi
  sleep 0.1
done
