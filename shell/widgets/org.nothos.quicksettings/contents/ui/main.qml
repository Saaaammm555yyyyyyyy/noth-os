pragma ComponentBehavior: Bound

/*
 * Noth OS — Réglages rapides
 *  - Wi-Fi (nmcli), Bluetooth (bluetoothctl), Sombre (jeu de couleurs Noth OS / Breeze clair) : réels
 *  - Concentré : mode « ne pas déranger » de Plasma
 *  - Luminosité : brightnessctl (écran de portable ; absent en machine virtuelle)
 */
import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as P5Support

PlasmoidItem {
    id: root

    readonly property string script: Qt.resolvedUrl("../code/state.sh").toString().replace("file://", "")
    property bool wifi: false
    property bool bluetooth: false
    property bool dark: true
    property bool focusMode: false
    property int brightness: -1

    function run(cmd) {
        executable.connectSource(cmd);
    }
    function refresh() {
        run("sh '" + script + "'");
    }

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation

    P5Support.DataSource {
        id: executable
        engine: "executable"
        connectedSources: []
        onNewData: (source, data) => {
            if (source.indexOf("state.sh") !== -1) {
                const p = (data["stdout"] || "").trim().split("|");
                if (p.length >= 4) {
                    root.wifi = p[0] === "on";
                    root.bluetooth = p[1] === "on";
                    root.dark = p[2] === "on";
                    root.brightness = p[3] !== "" ? parseInt(p[3]) : -1;
                }
            } else {
                refreshLater.restart();
            }
            disconnectSource(source);
        }
    }

    Timer { id: refreshLater; interval: 800; onTriggered: root.refresh() }
    Timer { interval: 10000; running: true; repeat: true; triggeredOnStart: true; onTriggered: root.refresh() }

    component Glyph: Shape {
        id: glyph
        property string d
        property color tint: "#F2F2F2"
        property real size: 18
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

    // Pastille : blanche quand activée, rouge pour « Sombre » activé, verre sinon (comme la maquette)
    component Tile: Rectangle {
        id: tile
        property string label
        property string d
        property bool on: false
        property bool accentWhenOn: false
        signal toggled()
        Layout.fillWidth: true
        Layout.preferredHeight: 64
        radius: 32
        color: !on ? Qt.rgba(1, 1, 1, 0.08) : (accentWhenOn ? "#E3242B" : "#F2F2F2")
        border.width: on ? 0 : 1
        border.color: Qt.rgba(1, 1, 1, 0.12)
        readonly property color fg: on && !accentWhenOn ? "#0C0C0C" : "#F2F2F2"
        Behavior on color { ColorAnimation { duration: 180 } }
        Row {
            anchors.left: parent.left
            anchors.leftMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8
            Glyph { anchors.verticalCenter: parent.verticalCenter; tint: tile.fg; d: tile.d }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: tile.label
                color: tile.fg
                font.family: "Space Grotesk"
                font.pixelSize: 14
                font.weight: Font.DemiBold
            }
        }
        MouseArea { anchors.fill: parent; onClicked: tile.toggled() }
    }

    fullRepresentation: Item {
        Layout.minimumWidth: 280
        Layout.minimumHeight: 230
        Layout.preferredWidth: 300
        Layout.preferredHeight: 251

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

                GridLayout {
                    Layout.fillWidth: true
                    columns: 2
                    columnSpacing: 10
                    rowSpacing: 10

                    Tile {
                        label: "Wi-Fi"
                        on: root.wifi
                        d: "M2 9a15 15 0 0 1 20 0M5.5 12.5a10 10 0 0 1 13 0M9 16a5 5 0 0 1 6 0"
                        onToggled: { root.wifi = !root.wifi; root.run("nmcli radio wifi " + (root.wifi ? "on" : "off")); }
                    }
                    Tile {
                        label: "Bluetooth"
                        on: root.bluetooth
                        d: "m7 7 10 10-5 5V2l5 5L7 17"
                        onToggled: { root.bluetooth = !root.bluetooth; root.run("bluetoothctl power " + (root.bluetooth ? "on" : "off")); }
                    }
                    Tile {
                        label: "Concentré"
                        on: root.focusMode
                        d: "M21 12.8A9 9 0 1 1 11.2 3a7 7 0 0 0 9.8 9.8z"
                        onToggled: {
                            root.focusMode = !root.focusMode;
                            // Ne pas déranger de Plasma (jusqu'à demain si activé)
                            root.run(root.focusMode
                                ? "kwriteconfig6 --file plasmanotifyrc --group DoNotDisturb --key Until \"$(date -d tomorrow +%Y,%-m,%-d,0,0,0)\""
                                : "kwriteconfig6 --file plasmanotifyrc --group DoNotDisturb --delete Until");
                        }
                    }
                    Tile {
                        label: "Sombre"
                        on: root.dark
                        accentWhenOn: true
                        d: "M12 8a4 4 0 1 0 0 8a4 4 0 1 0 0-8M12 2v2M12 20v2M4.9 4.9l1.4 1.4M17.7 17.7l1.4 1.4M2 12h2M20 12h2M4.9 19.1l1.4-1.4M17.7 6.3l1.4-1.4"
                        onToggled: { root.dark = !root.dark; root.run("plasma-apply-colorscheme " + (root.dark ? "NothOS" : "BreezeLight")); }
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    Text {
                        text: root.brightness >= 0 ? "LUMINOSITÉ" : "LUMINOSITÉ · INDISPONIBLE"
                        color: "#A8A8A8"
                        font.family: "Space Grotesk"
                        font.pixelSize: 11
                        font.letterSpacing: 1.3
                    }
                    Rectangle {
                        id: track
                        Layout.fillWidth: true
                        Layout.preferredHeight: 40
                        radius: 20
                        color: "#262626"
                        clip: true
                        readonly property int value: root.brightness >= 0 ? root.brightness : 64
                        Rectangle {
                            width: Math.max(parent.height, parent.width * track.value / 100)
                            height: parent.height
                            radius: 20
                            color: root.brightness >= 0 ? "#F2F2F2" : "#5A5A5A"
                        }
                        MouseArea {
                            anchors.fill: parent
                            enabled: root.brightness >= 0
                            function setFrom(x) {
                                const v = Math.max(5, Math.min(100, Math.round(x / width * 100)));
                                root.brightness = v;
                                root.run("brightnessctl set " + v + "%");
                            }
                            onPressed: mouse => setFrom(mouse.x)
                            onPositionChanged: mouse => { if (pressed) setFrom(mouse.x); }
                        }
                    }
                }
            }
        }
    }
}
