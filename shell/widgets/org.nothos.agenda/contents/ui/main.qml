/*
 * Noth OS — Carte agenda
 * v0.3 : affiche la journée. La lecture des événements (agenda KDE / Google) arrive dans une prochaine version.
 */
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

PlasmoidItem {
    id: root

    property date now: new Date()

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation

    Timer {
        interval: 60000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.now = new Date()
    }

    fullRepresentation: Item {
        Layout.minimumWidth: 260
        Layout.minimumHeight: 80
        Layout.preferredWidth: 300
        Layout.preferredHeight: 89

        Rectangle {
            anchors.fill: parent
            radius: 24
            color: Qt.rgba(40 / 255, 40 / 255, 40 / 255, 0.40)
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.14)

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 18
                anchors.rightMargin: 18
                anchors.topMargin: 16
                anchors.bottomMargin: 16
                spacing: 12

                Rectangle {
                    Layout.alignment: Qt.AlignTop
                    Layout.topMargin: 5
                    Layout.preferredWidth: 10
                    Layout.preferredHeight: 10
                    radius: 5
                    color: "#E3242B"
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2
                    Text {
                        text: "AGENDA · AUJOURD’HUI"
                        color: "#A8A8A8"
                        font.family: "Space Grotesk"
                        font.pixelSize: 11
                        font.letterSpacing: 1.3
                    }
                    Text {
                        Layout.fillWidth: true
                        text: "Aucun rendez-vous"
                        color: "#F2F2F2"
                        font.family: "Space Grotesk"
                        font.pixelSize: 15
                        font.weight: Font.DemiBold
                        elide: Text.ElideRight
                    }
                    Text {
                        Layout.fillWidth: true
                        text: root.now.toLocaleDateString(Qt.locale(), "dddd d MMMM")
                        color: "#BDBDBD"
                        font.family: "Space Grotesk"
                        font.pixelSize: 13
                        elide: Text.ElideRight
                    }
                }
            }
        }
    }
}
