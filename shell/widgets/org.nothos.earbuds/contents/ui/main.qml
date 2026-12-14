pragma ComponentBehavior: Bound

/*
 * Noth OS — Écouteurs Nothing Ear
 *  - appareil et connexion : réels (Bluetooth)
 *  - batterie gauche / droite : réelle si l'outil « nothing-ear » est installé (étape 4), sinon « -- »
 *  - mode anti-bruit / transparence : interface prête, commande des écouteurs à l'étape 4
 */
import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as P5Support

PlasmoidItem {
    id: root

    readonly property string script: Qt.resolvedUrl("../code/earbuds.sh").toString().replace("file://", "")
    property string deviceName: "Nothing Ear"
    property bool paired: false
    property bool connected: false
    property int leftPct: -1
    property int rightPct: -1
    property int globalPct: -1
    property string mode: "anc"

    readonly property var modes: [
        { id: "anc", label: "Anti-bruit" },
        { id: "transp", label: "Transparence" },
        { id: "off", label: "Désactivé" }
    ]
    readonly property string modeLabel: ({ anc: "Anti-bruit", transp: "Transparence", off: "Mode normal" })[mode]

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation

    P5Support.DataSource {
        id: executable
        engine: "executable"
        connectedSources: []
        onNewData: (source, data) => {
            const out = (data["stdout"] || "").trim();
            if (out === "none" || out === "") {
                root.paired = false;
                root.connected = false;
            } else {
                const p = out.split("|");
                root.paired = true;
                root.deviceName = p[0] || "Nothing Ear";
                root.connected = p[1] === "1";
                root.leftPct = p[2] !== "" ? parseInt(p[2]) : -1;
                root.rightPct = p[3] !== "" ? parseInt(p[3]) : -1;
                root.globalPct = p[4] !== "" ? parseInt(p[4]) : -1;
            }
            disconnectSource(source);
        }
    }

    Timer {
        interval: 20000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: executable.connectSource("sh '" + root.script + "'")
    }

    component Bud: Item {
        id: bud
        property int value: -1
        property string label
        property bool mirrored: false
        property color mark: "#F2F2F2"
        width: 96
        height: 130

        Item {
            id: ringBox
            width: 96
            height: 96

            Repeater {
                model: 28
                delegate: Rectangle {
                    required property int index
                    readonly property real a: index / 28 * Math.PI * 2 - Math.PI / 2
                    readonly property bool lit: root.connected && bud.value >= 0 && index < Math.round(bud.value / 100 * 28)
                    width: 5
                    height: 5
                    radius: 2.5
                    x: 48 + 42 * Math.cos(a) - 2.5
                    y: 48 + 42 * Math.sin(a) - 2.5
                    color: !lit ? Qt.rgba(1, 1, 1, 0.13) : (bud.value <= 20 ? "#E3242B" : "#F2F2F2")
                }
            }

            // Écouteur : tête ronde + tige ponctuée, légèrement incliné
            Shape {
                width: 34
                height: 48
                x: 31
                y: 24
                opacity: root.connected ? 1 : 0.35
                rotation: bud.mirrored ? 10 : -10
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    scale: Qt.size(34 / 40, 48 / 56)
                    fillColor: "transparent"
                    strokeColor: "#F2F2F2"
                    strokeWidth: 1.7
                    capStyle: ShapePath.RoundCap
                    PathSvg { path: "M9 16a11 11 0 1 0 22 0a11 11 0 1 0-22 0M15 25v21a5 5 0 0 0 10 0V25" }
                }
                Rectangle { x: 20 * 34 / 40 - 2.5; y: 16 * 48 / 56 - 2.5; width: 5; height: 5; radius: 2.5; color: bud.mark }
                Repeater {
                    model: 3
                    delegate: Rectangle {
                        required property int index
                        x: 20 * 34 / 40 - 1.2
                        y: (33 + index * 6) * 48 / 56 - 1.2
                        width: 2.4; height: 2.4; radius: 1.2
                        color: "#8A8A8A"
                    }
                }
            }
        }

        Row {
            anchors.top: ringBox.bottom
            anchors.topMargin: 8
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 6
            Text {
                text: root.connected && bud.value >= 0 ? bud.value + "%" : "--"
                color: "#F2F2F2"
                font.family: "Doto"
                font.weight: Font.Black
                font.pixelSize: 26
            }
            Text {
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 5
                text: bud.label
                color: "#A8A8A8"
                font.family: "Space Grotesk"
                font.pixelSize: 11
                font.letterSpacing: 1.3
            }
        }
    }

    fullRepresentation: Item {
        Layout.minimumWidth: 280
        Layout.minimumHeight: 260
        Layout.preferredWidth: 300
        Layout.preferredHeight: 278

        Rectangle {
            anchors.fill: parent
            radius: 28
            color: Qt.rgba(40 / 255, 40 / 255, 40 / 255, 0.40)
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.14)

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 18
                spacing: 16

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2
                        Text {
                            text: root.deviceName
                            color: "#F2F2F2"
                            font.family: "Space Grotesk"
                            font.pixelSize: 15
                            font.weight: Font.DemiBold
                        }
                        Text {
                            Layout.fillWidth: true
                            text: !root.paired ? "Non appairés" : (root.connected ? "Connecté · " + root.modeLabel : "Déconnecté")
                            color: "#A8A8A8"
                            font.family: "Space Grotesk"
                            font.pixelSize: 12
                            elide: Text.ElideRight
                        }
                    }
                    Rectangle {
                        Layout.preferredWidth: 36
                        Layout.preferredHeight: 36
                        radius: 18
                        color: root.connected ? "#F2F2F2" : "transparent"
                        border.width: root.connected ? 0 : 1
                        border.color: Qt.rgba(1, 1, 1, 0.2)
                        Shape {
                            anchors.centerIn: parent
                            width: 16
                            height: 16
                            preferredRendererType: Shape.CurveRenderer
                            ShapePath {
                                scale: Qt.size(16 / 24, 16 / 24)
                                fillColor: "transparent"
                                strokeColor: root.connected ? "#0C0C0C" : "#F2F2F2"
                                strokeWidth: 2
                                capStyle: ShapePath.RoundCap
                                joinStyle: ShapePath.RoundJoin
                                PathSvg { path: "m7 7 10 10-5 5V2l5 5L7 17" }
                            }
                        }
                        MouseArea {
                            anchors.fill: parent
                            // Ouvre les réglages Bluetooth pour connecter / déconnecter
                            onClicked: executable.connectSource("systemsettings kcm_bluetooth")
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12
                    Item { Layout.fillWidth: true; Layout.preferredHeight: 130; Bud { anchors.horizontalCenter: parent.horizontalCenter; value: root.leftPct; label: "G"; mark: "#F2F2F2" } }
                    Item { Layout.fillWidth: true; Layout.preferredHeight: 130; Bud { anchors.horizontalCenter: parent.horizontalCenter; value: root.rightPct; label: "D"; mirrored: true; mark: "#E3242B" } }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 40
                    radius: 20
                    color: Qt.rgba(1, 1, 1, 0.06)
                    opacity: root.connected ? 1 : 0.35
                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 4
                        spacing: 4
                        Repeater {
                            model: root.modes
                            delegate: Rectangle {
                                id: modeBtn
                                required property var modelData
                                readonly property bool on: modelData.id === root.mode
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                radius: 16
                                color: on ? "#F2F2F2" : "transparent"
                                Text {
                                    anchors.centerIn: parent
                                    text: modeBtn.modelData.label
                                    color: modeBtn.on ? "#0C0C0C" : "#C8C8C8"
                                    font.family: "Space Grotesk"
                                    font.pixelSize: 11
                                    font.weight: Font.DemiBold
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    enabled: root.connected
                                    // TODO étape 4 : envoyer le mode aux écouteurs (protocole Nothing via nothing-ear)
                                    onClicked: root.mode = modeBtn.modelData.id
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
