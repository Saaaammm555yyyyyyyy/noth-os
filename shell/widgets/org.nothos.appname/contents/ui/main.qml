/*
 * Noth OS — Nom de l'application active (barre du haut, comme sur macOS)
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
        Layout.minimumWidth: label.implicitWidth + 22
        Layout.preferredWidth: Layout.minimumWidth
        Layout.fillHeight: true

        Text {
            id: label
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.leftMargin: 8
            text: root.appName !== "" ? root.appName : "Bureau"
            color: "#F2F2F2"
            font.family: "Space Grotesk"
            font.pixelSize: 13
            font.weight: Font.Bold
            renderType: Text.QtRendering
        }
    }
}
