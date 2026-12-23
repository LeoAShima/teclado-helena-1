#!/bin/bash
# Types in the app running in the Windows VM from the connected Android device.
IP=$(ip route get 1.1.1.1 | sed -n 's/.* src \([^ ]*\).*/\1/p')
OUT=$(node e2e/android.mjs "http://$IP:8080/" $KEYS 2>&1); RC=$?
sleep 3
echo "::notice title=windows-vm-android-typed::rc=$RC $(jq -Rs . shared/typed.txt) $(echo "$OUT" | tail -5 | tr '\n' ' ')"
[ "$(tr -d '\r' < shared/typed.txt)" = "olá ãçB" ]
