// Noth OS — widgets du bureau disposés comme la maquette (lancé par install.sh)
// Deux colonnes de 300 px (gauche et droite), à 32 px des bords et 28 px sous la barre du haut.
// Les colonnes gardent l'espacement exact de la maquette et se réduisent si l'écran est petit.

var TOP = 28;         // sous la barre du haut (les coordonnées du bureau commencent sous la barre)
var SIDE = 32;        // marge gauche / droite
var BOTTOM_GAP = 130; // dock (116) + un peu d'air

desktops().forEach(function (d) {
    var g = screenGeometry(d.screen);
    var h = Math.max(300, g.height - 34 - TOP - BOTTOM_GAP);

    var left = d.addWidget("org.nothos.column", SIDE, TOP, 300, h);
    left.currentConfigGroup = ["General"];
    left.writeConfig("side", "left");

    var right = d.addWidget("org.nothos.column", g.width - SIDE - 300, TOP, 300, h);
    right.currentConfigGroup = ["General"];
    right.writeConfig("side", "right");
});
