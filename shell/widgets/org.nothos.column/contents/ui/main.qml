/*
 * Noth OS — Colonne de widgets du bureau
 * Reproduit exactement les colonnes de la maquette (largeur 300, écart 14 px) et les met
 * à l'échelle quand l'écran est plus petit que 1440 × 900, sans jamais les déformer.
 *  - side = "left"  : horloge, météo + batterie, musique, téléphone
 *  - side = "right" : réglages rapides, agenda, écouteurs (alignée à droite)
 */
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

PlasmoidItem {
    id: root

    readonly property bool isRight: Plasmoid.configuration.side === "right"
    // Hauteur de la colonne de gauche dans la maquette (62 → 774) : même échelle pour les deux colonnes
    readonly property real designHeight: 712
    readonly property real designWidth: 300

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation

    Component {
        id: leftColumn
        Column {
            spacing: 14
            DotClockCard { width: 300; height: 155 }
            Row {
                spacing: 14
                WeatherCard {
                    width: 143
                    height: 143
                    city: Plasmoid.configuration.city
                    latitude: Plasmoid.configuration.latitude
                    longitude: Plasmoid.configuration.longitude
                }
                BatteryCard { width: 143; height: 143 }
            }
            MusicCard { width: 300; height: 164 }
            PhoneCard { width: 300; height: 208 }
        }
    }

    Component {
        id: rightColumn
        Column {
            spacing: 14
            QuickSettingsCard { width: 300; height: 251 }
            AgendaCard { width: 300; height: 89 }
            EarbudsCard { width: 300; height: 278 }
        }
    }

    fullRepresentation: Item {
        id: area
        Layout.minimumWidth: 150
        Layout.minimumHeight: 300
        Layout.preferredWidth: root.designWidth
        Layout.preferredHeight: root.designHeight

        readonly property real s: Math.min(1, width / root.designWidth, height / root.designHeight)

        Loader {
            width: root.designWidth
            height: root.designHeight
            scale: area.s
            transformOrigin: Item.TopLeft
            x: root.isRight ? area.width - root.designWidth * area.s : 0
            sourceComponent: root.isRight ? rightColumn : leftColumn
        }
    }
}
