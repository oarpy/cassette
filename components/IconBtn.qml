import QtQuick
import qs.theme

// Square/round icon button. In Material 3 Expressive the shape morphs from a
// circle to a rounded square when toggled.
Item {
    id: root

    property string icon: "info"
    property string variant: "tonal"   // filled | tonal | outline | ghost
    property bool checked: false
    property real size: 44
    property real iconSize: 20
    property string tooltip: ""
    property alias hovered: mouse.containsMouse
    readonly property bool down: mouse.pressed

    signal clicked()

    implicitWidth: size
    implicitHeight: size

    Accessible.role: Accessible.Button
    Accessible.name: tooltip || icon

    readonly property string level: checked ? "accent" : variant === "filled" ? "accent" : variant === "tonal" ? "high" : variant
    readonly property color fg: level === "accent" ? Theme.accentFg : Theme.text

    scale: down && Theme.style.shadow !== "hard" ? 0.92 : hovered ? 1.04 : 1
    Behavior on scale { NumberAnimation { duration: Theme.fast; easing.type: Easing.OutBack; easing.overshoot: Theme.overshoot * 2 } }

    Surface {
        anchors.fill: parent
        level: root.level
        elevated: false
        pressed: root.down
        hovered: root.hovered
        radius: Theme.style.morph ? (root.checked || root.down ? root.size * 0.32 : root.size / 2) : Math.min(Theme.radiusControl, root.size / 2)

        Icon {
            anchors.centerIn: parent
            name: root.icon
            size: root.iconSize
            color: root.fg
        }
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
