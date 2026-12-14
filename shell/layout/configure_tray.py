#!/usr/bin/env python3
"""
Noth OS — range toutes les icônes de la zone de notification de Plasma.

La zone de notification reste active (notifications, volume, presse-papiers…), mais aucune
icône n'est affichée dans la barre du haut : seules les icônes Noth OS (Wi-Fi, recherche,
batterie) restent visibles, comme sur la maquette.

À lancer pendant que plasmashell est arrêté (sinon il réécrit le fichier en quittant) :
    python3 configure_tray.py ~/.config/plasma-org.kde.plasma.desktop-appletsrc
"""
import re
import sys

HIDDEN = [
    "org.kde.plasma.notifications", "org.kde.plasma.networkmanagement", "org.kde.plasma.battery",
    "org.kde.plasma.volume", "org.kde.plasma.clipboard", "org.kde.plasma.devicenotifier",
    "org.kde.plasma.bluetooth", "org.kde.plasma.brightness", "org.kde.plasma.keyboardindicator",
    "org.kde.kscreen", "org.kde.plasma.mediacontroller", "org.kde.plasma.printmanager",
    "org.kde.plasma.manage-inputmethod", "org.kde.plasma.keyboardlayout", "org.kde.plasma.cameraindicator",
    "org.kde.plasma.vault", "org.kde.discovernotifier", "org.kde.plasma.weather",
    "org.kde.plasma.nightcolorcontrol", "org.kde.plasma.nightlight", "org.kde.plasma.powerprofiles",
    "org.kde.plasma.kclock", "org.kde.kdeconnect", "org.kde.plasma.pass",
    # icônes d'applications (StatusNotifierItem) fréquentes
    "kdeconnect", "KDE Connect Indicator", "org.kde.kdeconnect.app", "Discover Notifier_org.kde.DiscoverNotifier",
    "org.kde.DiscoverNotifier", "Klipper", "chrome_status_icon_1", "steam", "discord", "spotify-client",
]


def main(path: str) -> int:
    with open(path, encoding="utf-8") as f:
        lines = f.read().splitlines()

    # Repère les sections et les conteneurs de la zone de notification
    section_re = re.compile(r"^\[(.+)\]$")
    sections = {}  # nom de section -> (début, fin)
    order = []
    current = None
    for i, line in enumerate(lines):
        m = section_re.match(line)
        if m:
            if current is not None:
                sections[current] = (sections[current][0], i)
            current = line
            sections[current] = (i, len(lines))
            order.append(current)

    tray_ids = []
    for name in order:
        m = re.match(r"^\[Containments\]\[(\d+)\]$", name)
        if not m:
            continue
        start, end = sections[name]
        if any(l.strip() == "plugin=org.kde.plasma.private.systemtray" for l in lines[start + 1:end]):
            tray_ids.append(m.group(1))

    if not tray_ids:
        print("Noth OS : aucune zone de notification trouvée.")
        return 0

    values = {
        "hiddenItems": ",".join(HIDDEN),
        "shownItems": "",
        "showAllItems": "false",
    }

    for tid in tray_ids:
        header = f"[Containments][{tid}][General]"
        if header in sections:
            start, end = sections[header]
            body = [l for l in lines[start + 1:end] if l.split("=", 1)[0] not in values]
            while body and body[-1].strip() == "":
                body.pop()
            new = [header] + body + [f"{k}={v}" for k, v in values.items()] + [""]
            lines = lines[:start] + new + lines[end:]
        else:
            lines += ["", header] + [f"{k}={v}" for k, v in values.items()]
        # recalcule les positions après modification
        sections.clear()
        order.clear()
        current = None
        for i, line in enumerate(lines):
            m = section_re.match(line)
            if m:
                if current is not None:
                    sections[current] = (sections[current][0], i)
                current = line
                sections[current] = (i, len(lines))
                order.append(current)

    with open(path, "w", encoding="utf-8") as f:
        f.write("\n".join(lines).rstrip("\n") + "\n")
    print(f"Noth OS : zone de notification réglée ({len(tray_ids)}).")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1]))
