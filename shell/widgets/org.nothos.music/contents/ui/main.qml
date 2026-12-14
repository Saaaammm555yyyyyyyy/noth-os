/*
 * Noth OS — Lecteur de musique
 * Contrôle le lecteur actif (Spotify, navigateur, Elisa…) via MPRIS, comme le widget multimédia de Plasma.
 */
import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.private.mpris as Mpris

PlasmoidItem {
    id: root

    readonly property var player: mpris2Model.currentPlayer
    readonly property bool hasPlayer: player !== null && player !== undefined
    readonly property string track: hasPlayer && player.track ? player.track : "Aucune lecture"
    readonly property string artist: hasPlayer && player.artist ? player.artist : "Lance de la musique pour la contrôler ici"
    readonly property string artUrl: hasPlayer && player.artUrl ? player.artUrl.toString() : ""
    readonly property bool playing: hasPlayer && player.playbackStatus === Mpris.PlaybackStatus.Playing
    readonly property real progress: hasPlayer && player.length > 0 ? Math.min(1, player.position / player.length) : 0

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation

    Mpris.Mpris2Model {
        id: mpris2Model
    }

    // Met à jour la position de lecture
    Timer {
        interval: 1000
        repeat: true
        running: root.playing
        onTriggered: {
            if (root.hasPlayer && root.player.updatePosition)
                root.player.updatePosition();
        }
    }

    component Glyph: Shape {
        id: glyph
        property string d
        property color tint: "#F2F2F2"
        property real size: 20
        property bool filled: true
        width: size
        height: size
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            scale: Qt.size(glyph.size / 24, glyph.size / 24)
            fillColor: glyph.filled ? glyph.tint : "transparent"
            strokeColor: glyph.filled ? "transparent" : glyph.tint
            strokeWidth: glyph.filled ? 0 : 1.8
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg { path: glyph.d }
        }
    }

    component RoundButton: Rectangle {
        id: btn
        property string d
        property bool primary: false
        signal activated()
        width: primary ? 48 : 44
        height: width
        radius: width / 2
        color: primary ? "#F2F2F2" : (area.containsMouse ? Qt.rgba(1, 1, 1, 0.08) : "transparent")
        Glyph {
            anchors.centerIn: parent
            size: btn.primary ? 18 : 20
            tint: btn.primary ? "#0C0C0C" : "#F2F2F2"
            d: btn.d
        }
        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            enabled: root.hasPlayer
            onClicked: btn.activated()
        }
    }

    fullRepresentation: Item {
        Layout.minimumWidth: 260
        Layout.minimumHeight: 150
        Layout.preferredWidth: 300
        Layout.preferredHeight: 164

        Rectangle {
            anchors.fill: parent
            radius: 28
            color: Qt.rgba(40 / 255, 40 / 255, 40 / 255, 0.40)
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.14)

            ColumnLayout {
                anchors.fill: parent
                anchors.leftMargin: 20
                anchors.rightMargin: 20
                anchors.topMargin: 18
                anchors.bottomMargin: 18
                spacing: 12

                RowLayout {
                    spacing: 14
                    Layout.fillWidth: true

                    Rectangle {
                        Layout.preferredWidth: 52
                        Layout.preferredHeight: 52
                        radius: 14
                        color: "#262626"
                        clip: true
                        Glyph {
                            anchors.centerIn: parent
                            size: 24
                            filled: false
                            visible: root.artUrl === ""
                            d: "M9 18V5l11-2v13M3 18a3 3 0 1 0 6 0a3 3 0 1 0-6 0M14 16a3 3 0 1 0 6 0a3 3 0 1 0-6 0"
                        }
                        Image {
                            anchors.fill: parent
                            source: root.artUrl
                            fillMode: Image.PreserveAspectCrop
                            visible: root.artUrl !== ""
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 1
                        Text {
                            text: root.playing ? "EN LECTURE" : "EN PAUSE"
                            color: "#A8A8A8"
                            font.family: "Space Grotesk"
                            font.pixelSize: 11
                            font.letterSpacing: 1.3
                        }
                        Text {
                            Layout.fillWidth: true
                            text: root.track
                            color: "#F2F2F2"
                            font.family: "Space Grotesk"
                            font.pixelSize: 15
                            font.weight: Font.DemiBold
                            elide: Text.ElideRight
                        }
                        Text {
                            Layout.fillWidth: true
                            text: root.artist
                            color: "#A8A8A8"
                            font.family: "Space Grotesk"
                            font.pixelSize: 13
                            elide: Text.ElideRight
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 4
                    radius: 2
                    color: "#2E2E2E"
                    Rectangle {
                        width: parent.width * root.progress
                        height: parent.height
                        radius: 2
                        color: "#E3242B"
                    }
                }

                RowLayout {
                    Layout.alignment: Qt.AlignHCenter
                    spacing: 22
                    RoundButton {
                        d: "M6 5h2v14H6zM20 5v14L9 12z"
                        onActivated: root.player.Previous()
                    }
                    RoundButton {
                        primary: true
                        d: root.playing ? "M6 4h4v16H6zM14 4h4v16h-4z" : "M7 4v16l13-8z"
                        onActivated: root.playing ? root.player.Pause() : root.player.Play()
                    }
                    RoundButton {
                        d: "M16 5h2v14h-2zM4 5v14l11-7z"
                        onActivated: root.player.Next()
                    }
                }
            }
        }
    }
}
