pragma ComponentBehavior: Bound

/*
 * Noth OS — Dock façon macOS
 *  - applications épinglées + applications ouvertes (TaskManager de Plasma)
 *  - grossissement en vague sous la souris
 *  - point sous les applications ouvertes, rebond pendant le lancement
 *  - clic : ouvrir / passer au premier plan / réduire ; clic milieu : nouvelle fenêtre
 *  - clic droit : épingler, désépingler, nouvelle fenêtre, fermer
 *  - corbeille au bout
 */
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.extras as PlasmaExtras
import org.kde.kirigami as Kirigami
import org.kde.taskmanager as TaskManager

PlasmoidItem {
    id: root

    // Charte Noth OS
    readonly property color ink: "#F2F2F2"
    readonly property color accent: "#E3242B"

    // Géométrie : les icônes grandissent vers le haut, dans l'épaisseur du panneau
    readonly property real maxScale: Plasmoid.configuration.magnification ? 1.45 : 1.0
    readonly property real dotZone: 12
    readonly property real baseSize: Math.max(24, Math.floor((height - dotZone - 4) / maxScale))
    readonly property real gap: Math.round(baseSize * 0.18)
    readonly property int count: repeaterRef ? repeaterRef.count : 0
    readonly property real trashWidth: 1 + gap + baseSize
    // largeur au repos de toutes les icônes + séparateur + corbeille
    readonly property real restWidth: count * (baseSize + gap) + trashWidth
    property real areaWidth: 0
    property real hoverX: -1
    property Repeater repeaterRef: null

    Plasmoid.backgroundHints: PlasmaCore.Types.DefaultBackground
    preferredRepresentation: fullRepresentation

    TaskManager.VirtualDesktopInfo { id: virtualDesktopInfo }
    TaskManager.ActivityInfo { id: activityInfo }

    TaskManager.TasksModel {
        id: tasksModel

        virtualDesktop: virtualDesktopInfo.currentDesktop
        activity: activityInfo.currentActivity
        screenGeometry: Plasmoid.containment.screenGeometry

        filterByVirtualDesktop: true
        filterByActivity: true
        filterByScreen: false
        filterNotMinimized: false

        groupMode: TaskManager.TasksModel.GroupApplications
        groupInline: false
        separateLaunchers: false
        launchInPlace: true
        hideActivatedLaunchers: true
        sortMode: TaskManager.TasksModel.SortManual

        launcherList: Plasmoid.configuration.launchers
        onLauncherListChanged: {
            if (Plasmoid.configuration.launchers.join("|") !== launcherList.join("|"))
                Plasmoid.configuration.launchers = launcherList;
        }
    }

    // Taille d'une icône selon la distance à la souris, calculée sur la position au repos
    // (centre = position horizontale du centre de l'icône quand rien n'est grossi)
    function sizeAt(center) {
        if (hoverX < 0 || maxScale <= 1.0)
            return baseSize;
        const d = (hoverX - center) / (baseSize * 1.25);
        return baseSize * (1 + (maxScale - 1) * Math.exp(-d * d));
    }
    function restStart() {
        return (areaWidth - restWidth) / 2;
    }
    function sizeFor(i) {
        return sizeAt(restStart() + i * (baseSize + gap) + baseSize / 2);
    }
    function trashSize() {
        return sizeAt(restStart() + count * (baseSize + gap) + 1 + gap + baseSize / 2);
    }

    fullRepresentation: Item {
        id: dockArea

        readonly property real headroom: root.baseSize * (root.maxScale - 1) * 2
        Layout.minimumWidth: root.restWidth + headroom + 24
        Layout.preferredWidth: Layout.minimumWidth
        Layout.maximumWidth: Layout.minimumWidth
        Layout.fillHeight: true
        onWidthChanged: root.areaWidth = width
        Component.onCompleted: {
            root.areaWidth = width;
            root.repeaterRef = tasksRepeater;
        }

        // Suit la souris sans bloquer les clics
        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.NoButton
            onPositionChanged: mouse => root.hoverX = mouse.x
            onExited: root.hoverX = -1
        }

        Row {
            id: row
            anchors.bottom: parent.bottom
            anchors.bottomMargin: root.dotZone
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: root.gap

            Repeater {
                id: tasksRepeater
                model: tasksModel

                delegate: Item {
                    id: task

                    required property int index
                    required property var model

                    readonly property real size: root.sizeFor(index)
                    readonly property bool isLauncher: model.IsLauncher === true
                    readonly property bool isStartup: model.IsStartup === true
                    property real bounce: 0

                    width: size
                    height: size
                    anchors.bottom: parent.bottom

                    Behavior on width {
                        enabled: root.hoverX < 0
                        NumberAnimation { duration: 140; easing.type: Easing.OutCubic }
                    }

                    function modelIndex() {
                        return tasksModel.makeModelIndex(index);
                    }

                    Kirigami.Icon {
                        id: icon
                        anchors.fill: parent
                        anchors.bottomMargin: task.bounce
                        anchors.topMargin: -task.bounce
                        source: task.model.decoration
                        active: mouse.containsMouse
                    }

                    // Point sous les applications ouvertes
                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.top: parent.bottom
                        anchors.topMargin: 4
                        width: 5
                        height: 5
                        radius: 2.5
                        color: task.model.IsActive === true ? root.ink : Qt.rgba(1, 1, 1, 0.7)
                        visible: !task.isLauncher
                    }

                    // Rebond pendant le lancement
                    SequentialAnimation {
                        running: task.isStartup
                        loops: Animation.Infinite
                        alwaysRunToEnd: true
                        NumberAnimation { target: task; property: "bounce"; to: root.baseSize * 0.45; duration: 260; easing.type: Easing.OutQuad }
                        NumberAnimation { target: task; property: "bounce"; to: 0; duration: 260; easing.type: Easing.InQuad }
                    }

                    PlasmaCore.ToolTipArea {
                        anchors.fill: parent
                        mainText: task.model.AppName || task.model.display || ""
                        location: Plasmoid.location
                    }

                    MouseArea {
                        id: mouse
                        anchors.fill: parent
                        hoverEnabled: true
                        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
                        onPositionChanged: m => root.hoverX = task.mapToItem(row.parent, m.x, m.y).x
                        onClicked: m => {
                            const idx = task.modelIndex();
                            if (m.button === Qt.MiddleButton) {
                                tasksModel.requestNewInstance(idx);
                            } else if (m.button === Qt.RightButton) {
                                contextMenu.openRelative();
                            } else if (task.isLauncher) {
                                tasksModel.requestActivate(idx);
                            } else if (task.model.IsActive === true) {
                                tasksModel.requestToggleMinimized(idx);
                            } else {
                                tasksModel.requestActivate(idx);
                            }
                        }
                    }

                    PlasmaExtras.Menu {
                        id: contextMenu
                        visualParent: task
                        placement: PlasmaExtras.Menu.TopPosedLeftAlignedPopup

                        PlasmaExtras.MenuItem {
                            text: task.isLauncher || tasksModel.launcherPosition(task.model.LauncherUrlWithoutIcon) !== -1
                                  ? "Retirer du dock" : "Garder dans le dock"
                            icon: "window-pin"
                            onClicked: {
                                const url = task.model.LauncherUrlWithoutIcon;
                                if (tasksModel.launcherPosition(url) !== -1)
                                    tasksModel.requestRemoveLauncher(url);
                                else
                                    tasksModel.requestAddLauncher(url);
                            }
                        }
                        PlasmaExtras.MenuItem {
                            text: "Nouvelle fenêtre"
                            icon: "window-new"
                            onClicked: tasksModel.requestNewInstance(task.modelIndex())
                        }
                        PlasmaExtras.MenuItem {
                            visible: !task.isLauncher
                            text: "Quitter"
                            icon: "window-close"
                            onClicked: tasksModel.requestClose(task.modelIndex())
                        }
                    }
                }
            }

            // Séparateur + corbeille
            Rectangle {
                width: 1
                height: root.baseSize * 0.75
                anchors.bottom: parent.bottom
                anchors.bottomMargin: root.baseSize * 0.125
                color: Qt.rgba(1, 1, 1, 0.2)
            }

            Item {
                id: trash
                readonly property real size: root.trashSize()
                width: size
                height: size
                anchors.bottom: parent.bottom

                Kirigami.Icon {
                    anchors.fill: parent
                    source: "user-trash"
                    active: trashMouse.containsMouse
                }

                PlasmaCore.ToolTipArea {
                    anchors.fill: parent
                    mainText: "Corbeille"
                    location: Plasmoid.location
                }

                MouseArea {
                    id: trashMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    onPositionChanged: m => root.hoverX = trash.mapToItem(row.parent, m.x, m.y).x
                    onClicked: Qt.openUrlExternally("trash:/")
                }
            }
        }

    }
}
