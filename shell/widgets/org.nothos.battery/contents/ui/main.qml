/*
 * Noth OS — widget « BatteryCard » seul (le code de la carte est dans shell/components/BatteryCard.qml,
 * copié dans ce widget par install.sh)
 */
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

PlasmoidItem {
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation

    fullRepresentation: BatteryCard {
        Layout.minimumWidth: implicitWidth * 0.8
        Layout.minimumHeight: implicitHeight * 0.8
        Layout.preferredWidth: implicitWidth
        Layout.preferredHeight: implicitHeight
    }
}
