import QtQuick
import qs.theme
import qs.components
import qs.services

// Opens the launcher. In M3 Expressive it is a morphing cookie that turns into
// a flower while the launcher is open.
Item {
    id: root

    readonly property real size: Theme.barSize - 14

    implicitWidth: size
    implicitHeight: size

    Accessible.role: Accessible.Button
    Accessible.name: "Abrir launcher"

    MorphShape {
        anchors.fill: parent
        visible: Theme.style.morph
        shape: Panels.launcher ? "flower" : mouse.containsMouse ? "cookie12" : "cookie9"
        color: Theme.accentSoft
        scale: mouse.pressed ? 0.9 : 1
        Behavior on scale { NumberAnimation { duration: Theme.fast; easing.type: Easing.OutBack } }
    }

    IconBtn {
        anchors.fill: parent
        visible: !Theme.style.morph
        icon: "apps"
        size: root.size
        variant: "filled"
        checked: Panels.launcher
        onClicked: Panels.toggleLauncher("apps")
    }

    Icon {
        visible: Theme.style.morph
        anchors.centerIn: parent
        name: "apps"
        size: 18
        color: Theme.accentSoftFg
        rotation: Panels.launcher ? 45 : 0
        Behavior on rotation { NumberAnimation { duration: Theme.normal; easing.type: Easing.OutBack } }
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        enabled: Theme.style.morph
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: Panels.toggleLauncher("apps")
    }
}
