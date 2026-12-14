// Noth OS — disposition des barres (script de Plasma, lancé par install.sh)
//  - barre du haut : logo à points (menu système), application active, menus de l'application,
//    zone de notification réduite, Wi-Fi / recherche / batterie, date et heure à points
//  - dock en bas : centré, ajusté à son contenu ; il dessine lui-même son verre arrondi

// Retire les panneaux existants (la configuration d'origine est sauvegardée par install.sh)
panels().forEach(function (p) { p.remove(); });

// --- Barre du haut ---------------------------------------------------------
var bar = new Panel;
bar.location = "top";
bar.height = 34;
bar.hiding = "none";
bar.floating = false;

bar.addWidget("org.nothos.logo");
bar.addWidget("org.nothos.appname");
bar.addWidget("org.kde.plasma.appmenu");
bar.addWidget("org.kde.plasma.panelspacer");

// Zone de notification : gardée (notifications, volume, Bluetooth…) mais toutes ses icônes
// sont rangées derrière la petite flèche, pour n'afficher que Wi-Fi, recherche et batterie.
var tray = bar.addWidget("org.kde.plasma.systemtray");
try {
    var trayId = tray.readConfig("SystrayContainmentId");
    var trayContainment = desktopById(trayId);
    trayContainment.currentConfigGroup = ["General"];
    trayContainment.writeConfig("hiddenItems", [
        "org.kde.plasma.notifications", "org.kde.plasma.networkmanagement", "org.kde.plasma.battery",
        "org.kde.plasma.volume", "org.kde.plasma.clipboard", "org.kde.plasma.devicenotifier",
        "org.kde.plasma.bluetooth", "org.kde.plasma.brightness", "org.kde.plasma.keyboardindicator",
        "org.kde.kscreen", "org.kde.plasma.mediacontroller", "org.kde.plasma.printmanager",
        "org.kde.plasma.manage-inputmethod", "org.kde.plasma.keyboardlayout", "org.kde.plasma.cameraindicator",
        "org.kde.plasma.vault", "org.kde.discovernotifier", "org.kde.kdeconnect", "org.kde.plasma.weather",
        "org.kde.plasma.nightcolorcontrol", "org.kde.plasma.nightlight", "org.kde.plasma.powerprofiles"
    ]);
    trayContainment.writeConfig("shownItems", []);
    trayContainment.writeConfig("showAllItems", false);
} catch (e) {
    print("Noth OS : réglage de la zone de notification impossible : " + e);
}

bar.addWidget("org.nothos.status");
bar.addWidget("org.nothos.menuclock");

// --- Dock -----------------------------------------------------------------
var dock = new Panel;
dock.location = "bottom";
dock.height = 116;
dock.alignment = "center";
dock.lengthMode = "fit";
dock.floating = false;
dock.hiding = "none";
dock.addWidget("org.nothos.dock");
