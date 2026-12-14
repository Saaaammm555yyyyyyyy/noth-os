pragma ComponentBehavior: Bound

/*
 * Noth OS — Nom de l'application active (barre du haut, comme sur macOS)
 *  - une application est au premier plan : son nom en gras (ses vrais menus suivent, affichés par Plasma)
 *  - aucune application (bureau) : « Bureau » + les menus Fichier, Édition, Affichage, Aller, Fenêtre, Aide
 *    comme dans la maquette (survol translucide ; actions à venir)
 */
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.taskmanager as TaskManager

PlasmoidItem {
    id: root

    readonly property string appName: {
        const idx = tasksModel.activeTask;
        if (!idx || !idx.valid)
            return "";
        return tasksModel.data(idx, TaskManager.AbstractTasksModel.AppName) || "";
    }
    readonly property bool onDesktop: appName === ""
    readonly property var desktopMenus: ["Fichier", "Édition", "Affichage", "Aller", "Fenêtre", "Aide"]

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation

    TaskManager.VirtualDesktopInfo { id: virtualDesktopInfo }
    TaskManager.ActivityInfo { id: activityInfo }

    TaskManager.TasksModel {
        id: tasksModel
        virtualDesktop: virtualDesktopInfo.currentDesktop
        activity: activityInfo.currentActivity
        filterByVirtualDesktop: true
        filterByActivity: true
        groupMode: TaskManager.TasksModel.GroupDisabled
    }

    fullRepresentation: Item {
        Layout.minimumWidth: row.implicitWidth + 14
        Layout.preferredWidth: Layout.minimumWidth
        Layout.fillHeight: true

        Row {
            id: row
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.leftMargin: 8
            spacing: 6

            Text {
                id: label
                anchors.verticalCenter: parent.verticalCenter
                rightPadding: 10
                text: root.onDesktop ? "Bureau" : root.appName
                color: "#F2F2F2"
                font.family: "Space Grotesk"
                font.pixelSize: 13
                font.weight: Font.Bold
                renderType: Text.QtRendering
            }

            // Menus du bureau (comme le Finder) : présents même sans action pour l'instant
            Repeater {
                model: root.onDesktop ? root.desktopMenus : []
                delegate: Rectangle {
                    id: menuItem
                    required property string modelData
                    anchors.verticalCenter: parent.verticalCenter
                    width: menuLabel.implicitWidth + 16
                    height: 24
                    radius: 6
                    color: hover.hovered ? Qt.rgba(1, 1, 1, 0.08) : "transparent"
                    Behavior on color { ColorAnimation { duration: 120 } }

                    Text {
                        id: menuLabel
                        anchors.centerIn: parent
                        text: menuItem.modelData
                        color: "#C8C8C8"
                        font.family: "Space Grotesk"
                        font.pixelSize: 13
                        renderType: Text.QtRendering
                    }
                    HoverHandler { id: hover }
                }
            }
        }
    }
}
