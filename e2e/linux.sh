#!/bin/bash
# Runs the app on X11 and types in it from the connected Android device.
echo "::notice title=android-boot::$(( $(date +%s) - BOOT ))s"
export DISPLAY=:7 LANG=C.UTF-8 LC_ALL=C.UTF-8
Xvfb :7 -screen 0 1000x700x24 -noreset & sleep 2
openbox & sleep 1
setxkbmap -rules evdev -model abnt2 -layout br
./target/release/teclado-helena > app.log 2>&1 & sleep 2
xterm -e sh -c 'cat > typed.txt' & sleep 2
xdotool search --class xterm windowfocus
IP=$(ip route get 1.1.1.1 | sed -n 's/.* src \([^ ]*\).*/\1/p')
OUT=$(node e2e/android.mjs "http://$IP:8080/" $KEYS 2>&1); RC=$?
echo "::notice title=linux-android-typed::rc=$RC $(jq -Rs . typed.txt) url=http://$IP:8080/ $(echo "$OUT" | tail -5 | tr '\n' ' ')"
[ "$(cat typed.txt)" = "olá ãçB" ]
