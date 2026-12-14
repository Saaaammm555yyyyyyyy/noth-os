/*
 * Noth OS — widget « WeatherCard » seul (le code de la carte est dans shell/components/WeatherCard.qml,
 * copié dans ce widget par install.sh)
 */
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

PlasmoidItem {
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation

    fullRepresentation: WeatherCard {
        Layout.minimumWidth: implicitWidth * 0.8
        Layout.minimumHeight: implicitHeight * 0.8
        Layout.preferredWidth: implicitWidth
        Layout.preferredHeight: implicitHeight
        city: Plasmoid.configuration.city
        latitude: Plasmoid.configuration.latitude
        longitude: Plasmoid.configuration.longitude
    }
}
