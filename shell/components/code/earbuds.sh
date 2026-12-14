#!/bin/sh
# Noth OS — état des écouteurs Nothing
# Sortie : « none » ou « nom|connecté(1/0)|gauche|droite|global »  (pourcentages vides si inconnus)
command -v bluetoothctl >/dev/null 2>&1 || { echo "none"; exit 0; }
mac=""; name=""
# Premier appareil appairé dont le nom évoque des écouteurs Nothing / CMF
for m in $(bluetoothctl devices Paired 2>/dev/null | awk '{print $2}'); do
    n="$(bluetoothctl info "$m" 2>/dev/null | sed -n 's/^\s*Name: //p')"
    case "$n" in *Nothing*|*Ear*|*CMF*) mac="$m"; name="$n"; break ;; esac
done
[ -n "$mac" ] || { echo "none"; exit 0; }
info="$(bluetoothctl info "$mac" 2>/dev/null)"
conn=0; echo "$info" | grep -q "Connected: yes" && conn=1
global="$(echo "$info" | sed -n 's/.*Battery Percentage:.*(\([0-9]*\)).*/\1/p' | head -n 1)"
left=""; right=""
# Batterie détaillée gauche/droite si l'outil nothing-ear est installé
if [ "$conn" = 1 ] && command -v nothing-ear >/dev/null 2>&1; then
    out="$(nothing-ear 2>/dev/null)"
    left="$(echo "$out" | grep -i 'left' | grep -o '[0-9]\{1,3\}' | head -n 1)"
    right="$(echo "$out" | grep -i 'right' | grep -o '[0-9]\{1,3\}' | head -n 1)"
fi
echo "$name|$conn|$left|$right|$global"
