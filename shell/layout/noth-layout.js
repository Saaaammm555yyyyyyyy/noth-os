// Noth OS — disposition des barres (script de Plasma, lancé par install.sh)
//  - barre du haut : logo à points (menu système), application active, menus de l'application,
//    Wi-Fi / recherche / batterie, date et heure à points
//  - tiroir caché sur le bord droit : la zone de notification de Plasma (notifications, volume,
//    presse-papiers…), invisible tant que la souris ne pousse pas contre le bord droit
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

// --- Tiroir caché (bord droit) ---------------------------------------------
// La zone de notification doit exister : c'est elle qui affiche les notifications
// (téléphone compris) et gère les touches de volume. Elle n'apparaît que si la souris
// pousse contre le bord droit de l'écran.
var drawer = new Panel;
drawer.location = "right";
drawer.height = 40;
drawer.alignment = "center";
drawer.lengthMode = "fit";
drawer.floating = false;
drawer.hiding = "autohide";
drawer.addWidget("org.kde.plasma.systemtray");
