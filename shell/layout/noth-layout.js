// Noth OS — disposition du bureau (script de Plasma, lancé par install.sh)
//  - barre du haut : logo à points (lanceur), application active, menus, icônes système, heure à points
//  - dock en bas : centré, flottant, ajusté à son contenu
// @ICON@ est remplacé par install.sh par le chemin du logo.

// Retire les panneaux existants (la configuration d'origine est sauvegardée par install.sh)
panels().forEach(function (p) { p.remove(); });

// --- Barre du haut ---------------------------------------------------------
var bar = new Panel;
bar.location = "top";
bar.height = 32;
bar.hiding = "none";
bar.floating = false;

var launcher = bar.addWidget("org.kde.plasma.kickoff");
launcher.currentConfigGroup = ["General"];
launcher.writeConfig("icon", "@ICON@");

bar.addWidget("org.nothos.appname");
bar.addWidget("org.kde.plasma.appmenu");
bar.addWidget("org.kde.plasma.panelspacer");
bar.addWidget("org.kde.plasma.systemtray");
bar.addWidget("org.nothos.menuclock");

// --- Dock -----------------------------------------------------------------
var dock = new Panel;
dock.location = "bottom";
dock.height = 84;
dock.alignment = "center";
dock.lengthMode = "fit";
dock.floating = true;
dock.hiding = "none";
dock.addWidget("org.nothos.dock");
