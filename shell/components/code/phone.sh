#!/bin/sh
# Noth OS — état du téléphone via KDE Connect
# Sortie : « none » ou « id|nom|batterie|charge »  (batterie et charge peuvent être vides)
command -v kdeconnect-cli >/dev/null 2>&1 || { echo "none"; exit 0; }
line="$(kdeconnect-cli -a --id-name-only 2>/dev/null | head -n 1)"
[ -n "$line" ] || { echo "none"; exit 0; }
id="${line%% *}"
name="${line#* }"
path="/modules/kdeconnect/devices/$id/battery"
charge="$(gdbus call --session --dest org.kde.kdeconnect --object-path "$path" \
    --method org.freedesktop.DBus.Properties.Get org.kde.kdeconnect.device.battery charge 2>/dev/null | tr -dc '0-9')"
charging="$(gdbus call --session --dest org.kde.kdeconnect --object-path "$path" \
    --method org.freedesktop.DBus.Properties.Get org.kde.kdeconnect.device.battery isCharging 2>/dev/null | grep -c true)"
echo "$id|$name|$charge|$charging"
