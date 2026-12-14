#!/bin/sh
# Noth OS — état des réglages rapides
# Sortie : « wifi|bluetooth|sombre|luminosité »  (on/off, on/off, on/off, 0-100 ou vide)
wifi="off"
command -v nmcli >/dev/null 2>&1 && [ "$(nmcli radio wifi 2>/dev/null)" = "enabled" ] && wifi="on"
bt="off"
command -v bluetoothctl >/dev/null 2>&1 && bluetoothctl show 2>/dev/null | grep -q "Powered: yes" && bt="on"
dark="off"
scheme="$(kreadconfig6 --file kdeglobals --group General --key ColorScheme 2>/dev/null)"
case "$scheme" in *Dark*|*dark*|NothOS) dark="on" ;; esac
bright=""
if command -v brightnessctl >/dev/null 2>&1; then
    bright="$(brightnessctl -m 2>/dev/null | head -n 1 | cut -d, -f4 | tr -dc '0-9')"
fi
echo "$wifi|$bt|$dark|$bright"
