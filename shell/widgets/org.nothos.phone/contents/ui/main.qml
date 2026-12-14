pragma ComponentBehavior: Bound

/*
 * Noth OS — Téléphone (Nothing Phone) via KDE Connect
 *  - nom, connexion et batterie réels (KDE Connect doit être appairé avec le téléphone)
 *  - cloche : ouvre KDE Connect (les notifications du téléphone arrivent déjà sur le bureau)
 *  - point d'accès et mode sonnerie : interface prête ; l'action sur le téléphone arrive à l'étape 4
 */
import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as P5Support

PlasmoidItem {
    id: root

    readonly property string script: Qt.resolvedUrl("../code/phone.sh").toString().replace("file://", "")
    property string deviceId: ""
    property string deviceName: "Nothing Phone (1)"
    property int charge: -1
    property bool isCharging: false
    property bool hotspot: false
    property string sound: "ring"
    property bool soundOpen: false
    property date now: new Date()

    readonly property bool connected: deviceId !== ""
    readonly property var soundModes: [
        { id: "ring", label: "Son", d: "M11 5 6 9H2v6h4l5 4zM15.5 8.5a5 5 0 0 1 0 7M19 5a10 10 0 0 1 0 14" },
        { id: "vibrate", label: "Vibreur", d: "M9 3h6a1.5 1.5 0 0 1 1.5 1.5v15A1.5 1.5 0 0 1 15 21H9a1.5 1.5 0 0 1-1.5-1.5v-15A1.5 1.5 0 0 1 9 3zM3.5 8v8M20.5 8v8" },
        { id: "silent", label: "Silencieux", d: "M11 5 6 9H2v6h4l5 4zM16 9l6 6M22 9l-6 6" }
    ]
    readonly property var soundDef: soundModes.find(m => m.id === sound) || soundModes[0]

    function run(cmd) {
        executable.connectSource(cmd);
    }

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation

    P5Support.DataSource {
        id: executable
        engine: "executable"
        connectedSources: []
        onNewData: (source, data) => {
            if (source.indexOf("phone.sh") !== -1) {
                const out = (data["stdout"] || "").trim();
                if (out === "none" || out === "") {
                    root.deviceId = "";
                    root.charge = -1;
                } else {
                    const p = out.split("|");
                    root.deviceId = p[0];
                    root.deviceName = p[1] || "Téléphone";
                    root.charge = p[2] !== "" ? parseInt(p[2]) : -1;
                    root.isCharging = p[3] === "1";
                }
            }
            disconnectSource(source);
        }
    }

    Timer {
        interval: 15000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            root.now = new Date();
            root.run("sh '" + root.script + "'");
        }
    }

    component Glyph: Shape {
        id: glyph
        property string d
        property color tint: "#F2F2F2"
        property real size: 16
        width: size
        height: size
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            scale: Qt.size(glyph.size / 24, glyph.size / 24)
            fillColor: "transparent"
            strokeColor: glyph.tint
            strokeWidth: 2
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg { path: glyph.d }
        }
    }

    fullRepresentation: Item {
        Layout.minimumWidth: 280
        Layout.minimumHeight: 190
        Layout.preferredWidth: 300
        Layout.preferredHeight: 208

        Rectangle {
            anchors.fill: parent
            radius: 28
            color: Qt.rgba(40 / 255, 40 / 255, 40 / 255, 0.40)
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.14)

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 18
                spacing: 14

                RowLayout {
                    spacing: 16
                    Layout.fillWidth: true

                    // Téléphone dessiné, heure à points sur l'écran
                    Rectangle {
                        Layout.preferredWidth: 62
                        Layout.preferredHeight: 118
                        radius: 12
                        color: "#0A0A0A"
                        border.width: 1.5
                        border.color: Qt.rgba(1, 1, 1, 0.75)
                        Rectangle {
                            anchors.fill: parent
                            anchors.margins: 4
                            radius: 8.5
                            color: "#141414"
                            Rectangle { x: 7; y: 6; width: 5; height: 5; radius: 2.5; color: "#2E2E2E" }
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                y: 34
                                text: Qt.formatTime(root.now, "HH:mm")
                                color: "#F2F2F2"
                                font.family: "Doto"
                                font.weight: Font.Black
                                font.pixelSize: 15
                            }
                            Row {
                                anchors.horizontalCenter: parent.horizontalCenter
                                y: 58
                                spacing: 3
                                Rectangle { width: 3; height: 3; radius: 1.5; color: "#E3242B" }
                                Rectangle { width: 3; height: 3; radius: 1.5; color: "#F2F2F2" }
                                Rectangle { width: 3; height: 3; radius: 1.5; color: "#F2F2F2" }
                            }
                            Rectangle { anchors.horizontalCenter: parent.horizontalCenter; anchors.bottom: parent.bottom; anchors.bottomMargin: 5; width: 14; height: 2; radius: 1; color: "#3A3A3A" }
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 8
                        ColumnLayout {
                            spacing: 2
                            Text {
                                Layout.fillWidth: true
                                text: root.deviceName
                                color: "#F2F2F2"
                                font.family: "Space Grotesk"
                                font.pixelSize: 15
                                font.weight: Font.DemiBold
                                elide: Text.ElideRight
                            }
                            Text {
                                Layout.fillWidth: true
                                text: !root.connected ? "Non connecté"
                                      : (root.hotspot ? "Point d’accès actif" : "Connecté") + " · " + root.soundDef.label
                                color: "#A8A8A8"
                                font.family: "Space Grotesk"
                                font.pixelSize: 12
                                wrapMode: Text.WordWrap
                            }
                        }
                        RowLayout {
                            spacing: 8
                            Text {
                                text: root.charge >= 0 ? root.charge + "%" : "--"
                                color: "#F2F2F2"
                                font.family: "Doto"
                                font.weight: Font.Black
                                font.pixelSize: 36
                            }
                            Text {
                                text: root.isCharging ? "EN CHARGE" : "BATTERIE"
                                color: "#A8A8A8"
                                font.family: "Space Grotesk"
                                font.pixelSize: 11
                                font.letterSpacing: 1.1
                            }
                        }
                        Row {
                            spacing: 3.3
                            Repeater {
                                model: 16
                                delegate: Rectangle {
                                    required property int index
                                    width: 4.8
                                    height: 4.8
                                    radius: 2.4
                                    color: root.charge >= 0 && index < Math.round(root.charge / 100 * 16)
                                           ? (root.charge <= 20 ? "#E3242B" : "#F2F2F2") : Qt.rgba(1, 1, 1, 0.15)
                                }
                            }
                        }
                    }
                }

                RowLayout {
                    spacing: 8
                    Layout.fillWidth: true

                    // Point d'accès
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 40
                        radius: 20
                        color: root.hotspot ? "#F2F2F2" : Qt.rgba(1, 1, 1, 0.08)
                        border.width: root.hotspot ? 0 : 1
                        border.color: Qt.rgba(1, 1, 1, 0.14)
                        Row {
                            anchors.centerIn: parent
                            spacing: 8
                            Glyph {
                                anchors.verticalCenter: parent.verticalCenter
                                tint: root.hotspot ? "#0C0C0C" : "#F2F2F2"
                                d: "M10 14a4 4 0 0 0 5.7 0l3-3a4 4 0 0 0-5.7-5.7l-1 1M14 10a4 4 0 0 0-5.7 0l-3 3a4 4 0 0 0 5.7 5.7l1-1"
                            }
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: "Point d’accès"
                                color: root.hotspot ? "#0C0C0C" : "#F2F2F2"
                                font.family: "Space Grotesk"
                                font.pixelSize: 13
                                font.weight: Font.DemiBold
                            }
                        }
                        MouseArea {
                            anchors.fill: parent
                            // TODO étape 4 : déclencher le point d'accès sur le téléphone (KDE Connect + automatisation)
                            onClicked: root.hotspot = !root.hotspot
                        }
                    }

                    // Notifications du téléphone
                    Rectangle {
                        Layout.preferredWidth: 40
                        Layout.preferredHeight: 40
                        radius: 20
                        color: Qt.rgba(1, 1, 1, 0.08)
                        border.width: 1
                        border.color: Qt.rgba(1, 1, 1, 0.14)
                        Glyph {
                            anchors.centerIn: parent
                            d: "M6 8a6 6 0 0 1 12 0c0 7 3 8 3 8H3s3-1 3-8M10 20a2 2 0 0 0 4 0"
                        }
                        Rectangle { x: 25; y: 7; width: 7; height: 7; radius: 3.5; color: "#E3242B"; visible: root.connected }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: root.run("kdeconnect-app")
                        }
                    }

                    // Mode de sonnerie
                    Rectangle {
                        id: soundBtn
                        Layout.preferredWidth: 40
                        Layout.preferredHeight: 40
                        radius: 20
                        color: root.soundOpen ? "#F2F2F2" : (root.sound === "silent" ? "#E3242B" : Qt.rgba(1, 1, 1, 0.08))
                        border.width: root.soundOpen || root.sound === "silent" ? 0 : 1
                        border.color: Qt.rgba(1, 1, 1, 0.14)
                        Glyph {
                            anchors.centerIn: parent
                            tint: root.soundOpen ? "#0C0C0C" : "#F2F2F2"
                            d: root.soundDef.d
                        }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: root.soundOpen = !root.soundOpen
                        }

                        // Menu Son / Vibreur / Silencieux
                        Rectangle {
                            visible: root.soundOpen
                            anchors.bottom: parent.top
                            anchors.bottomMargin: 10
                            anchors.right: parent.right
                            width: 200
                            height: menuCol.implicitHeight + 12
                            radius: 18
                            color: Qt.rgba(36 / 255, 36 / 255, 36 / 255, 0.95)
                            border.width: 1
                            border.color: Qt.rgba(1, 1, 1, 0.12)
                            z: 10
                            Column {
                                id: menuCol
                                anchors.fill: parent
                                anchors.margins: 6
                                spacing: 2
                                Text {
                                    leftPadding: 10
                                    topPadding: 6
                                    bottomPadding: 4
                                    text: "SONNERIE DU TÉLÉPHONE"
                                    color: "#A8A8A8"
                                    font.family: "Space Grotesk"
                                    font.pixelSize: 11
                                    font.letterSpacing: 1.3
                                }
                                Repeater {
                                    model: root.soundModes
                                    delegate: Rectangle {
                                        id: opt
                                        required property var modelData
                                        readonly property bool on: modelData.id === root.sound
                                        width: menuCol.width
                                        height: 40
                                        radius: 12
                                        color: on ? Qt.rgba(1, 1, 1, 0.1) : "transparent"
                                        Row {
                                            anchors.left: parent.left
                                            anchors.leftMargin: 10
                                            anchors.verticalCenter: parent.verticalCenter
                                            spacing: 10
                                            Glyph { anchors.verticalCenter: parent.verticalCenter; d: opt.modelData.d }
                                            Text {
                                                anchors.verticalCenter: parent.verticalCenter
                                                text: opt.modelData.label
                                                color: "#F2F2F2"
                                                font.family: "Space Grotesk"
                                                font.pixelSize: 13
                                                font.weight: Font.DemiBold
                                            }
                                        }
                                        Rectangle {
                                            anchors.right: parent.right
                                            anchors.rightMargin: 12
                                            anchors.verticalCenter: parent.verticalCenter
                                            width: 6; height: 6; radius: 3
                                            visible: opt.on
                                            color: opt.modelData.id === "silent" ? "#E3242B" : "#F2F2F2"
                                        }
                                        MouseArea {
                                            anchors.fill: parent
                                            // TODO étape 4 : appliquer le mode sur le téléphone
                                            onClicked: {
                                                root.sound = opt.modelData.id;
                                                root.soundOpen = false;
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
