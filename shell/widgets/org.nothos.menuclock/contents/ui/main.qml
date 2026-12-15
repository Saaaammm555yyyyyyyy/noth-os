/*
 * Noth OS — Date et heure de la barre du haut, en police à points (Doto)
 * Exemple : LUN. 14 DÉC. 21:51
 */
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

PlasmoidItem {
    id: root

    property date now: new Date()
    // Sans les points des abréviations (« MAR. », « DÉC. ») : « MAR 15 DÉC 11:56 »
    readonly property string label: (now.toLocaleDateString(Qt.locale(), "ddd d MMM").replace(/\./g, "") + " " + Qt.formatTime(now, "HH:mm")).toUpperCase()

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    toolTipMainText: now.toLocaleDateString(Qt.locale(), "dddd d MMMM yyyy")
    toolTipSubText: Qt.formatTime(now, "HH:mm")

    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.now = new Date()
    }

    fullRepresentation: Item {
        Layout.minimumWidth: clockText.implicitWidth + 32
        Layout.preferredWidth: Layout.minimumWidth
        Layout.fillHeight: true

        Text {
            id: clockText
            anchors.verticalCenter: parent.verticalCenter
            anchors.right: parent.right
            anchors.rightMargin: 14
            text: root.label
            color: "#F2F2F2"
            font.family: "Doto"
            font.weight: Font.Black
            font.pixelSize: 15
            font.letterSpacing: 0.6
            // Rendu Qt en niveaux de gris : pas de franges colorées sur les points (lissage sous-pixel)
            renderType: Text.QtRendering
            font.hintingPreference: Font.PreferNoHinting
        }
    }
}
