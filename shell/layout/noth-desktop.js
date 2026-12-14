// Noth OS — widgets du bureau, aux positions de la maquette (lancé par install.sh)
// Colonne de gauche à 32 px du bord, colonne de droite à 32 px du bord droit, largeur 300 px.

var LEFT = [
    // [widget, x, y, largeur, hauteur]
    ["org.nothos.dotclock", 32, 62, 300, 155],
    ["org.nothos.weather", 32, 231, 143, 143],
    ["org.nothos.battery", 189, 231, 143, 143],
    ["org.nothos.music", 32, 388, 300, 164],
    ["org.nothos.phone", 32, 566, 300, 208]
];
var RIGHT = [
    ["org.nothos.quicksettings", 62, 251],
    ["org.nothos.agenda", 327, 89],
    ["org.nothos.earbuds", 430, 278]
];

desktops().forEach(function (d) {
    // Retire les anciens widgets Noth OS pour repartir d'une disposition propre
    d.widgets().forEach(function (w) {
        if (w.type.indexOf("org.nothos.") === 0)
            w.remove();
    });

    var width = screenGeometry(d.screen).width;

    LEFT.forEach(function (it) {
        d.addWidget(it[0], it[1], it[2], it[3], it[4]);
    });
    RIGHT.forEach(function (it) {
        d.addWidget(it[0], width - 32 - 300, it[1], 300, it[2]);
    });
});
