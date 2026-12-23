#!/bin/bash
# Types in the app running in the Windows VM from the connected Android device.
IP=$(ip route get 1.1.1.1 | sed -n 's/.* src \([^ ]*\).*/\1/p')
OUT=$(timeout 240 node e2e/android.mjs "http://$IP:8080/" $KEYS 2>&1); RC=$?
sleep 3
python3 e2e/windows-vm/screenshot.py windows.png || true
echo "$OUT"
echo "::notice title=windows-vm-android-typed::rc=$RC $(jq -Rs . shared/typed.txt) $(echo "$OUT" | head -3 | tr '\n' ' ')"
[ "$(tr -d '\r' < shared/typed.txt)" = "olá ãçB" ]
