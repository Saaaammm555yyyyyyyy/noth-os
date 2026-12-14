pragma ComponentBehavior: Bound

/*
 * Noth OS — Batterie en anneau de 32 points
 * Données : moteur « powermanagement » de Plasma. Sans batterie (PC fixe, VM) : « SECTEUR ».
 */
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as P5Support

PlasmoidItem {
    id: root

    readonly property var battery: pmSource.data["Battery"] || ({})
    readonly property bool hasBattery: battery["Has Battery"] === true
    readonly property int percent: hasBattery ? Number(battery["Percent"] || 0) : 0
    readonly property bool charging: battery["State"] === "Charging"

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation

    P5Support.DataSource {
        id: pmSource
        engine: "powermanagement"
        connectedSources: ["Battery", "AC Adapter"]
        interval: 30000
    }

    fullRepresentation: Item {
        Layout.minimumWidth: 120
        Layout.minimumHeight: 120
        Layout.preferredWidth: 143
        Layout.preferredHeight: 143

        Rectangle {
            anchors.fill: parent
            radius: 28
            color: Qt.rgba(40 / 255, 40 / 255, 40 / 255, 0.40)
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.14)

            Item {
                id: ring
                width: 108
                height: 108
                anchors.centerIn: parent

                Repeater {
                    model: 32
                    delegate: Rectangle {
                        required property int index
                        readonly property real a: index / 32 * Math.PI * 2 - Math.PI / 2
                        readonly property bool lit: root.hasBattery ? index < Math.round(root.percent / 100 * 32) : true
                        width: 6
                        height: 6
                        radius: 3
                        x: 54 + 46 * Math.cos(a) - 3
                        y: 54 + 46 * Math.sin(a) - 3
                        color: !lit ? "#3A3A3A" : (root.hasBattery && root.percent <= 20 && !root.charging ? "#E3242B" : "#F2F2F2")
                    }
                }

                Column {
                    anchors.centerIn: parent
                    spacing: 0
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: root.hasBattery ? root.percent + "%" : "AC"
                        color: "#F2F2F2"
                        font.family: "Doto"
                        font.weight: Font.Black
                        font.pixelSize: 30
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: !root.hasBattery ? "SECTEUR" : (root.charging ? "EN CHARGE" : "BATTERIE")
                        color: "#A8A8A8"
                        font.family: "Space Grotesk"
                        font.pixelSize: 11
                        font.letterSpacing: 1.1
                    }
                }
            }
        }
    }
}
