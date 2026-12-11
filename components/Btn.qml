import QtQuick
import qs.theme

// Text (+ optional icon) button.
// variant: filled | tonal | outline | ghost
Item {
    id: root

    property string text: ""
    property string icon: ""
    property string variant: "filled"
    property bool checked: false
    property real padding: 18
    property alias hovered: mouse.containsMouse
    readonly property bool down: mouse.pressed

    signal clicked()

    implicitHeight: 40
    implicitWidth: row.implicitWidth + padding * 2

    Accessible.role: Accessible.Button
    Accessible.name: text

    readonly property string level: checked ? "accent" : variant === "filled" ? "accent" : variant === "tonal" ? "soft" : variant
    readonly property color fg: level === "accent" ? Theme.accentFg : level === "soft" ? Theme.accentSoftFg : Theme.text

    scale: down && Theme.style.shadow !== "hard" ? 0.96 : 1
    Behavior on scale { NumberAnimation { duration: Theme.fast; easing.type: Easing.OutBack; easing.overshoot: Theme.overshoot * 2 } }

    Surface {
        anchors.fill: parent
        level: root.level
        elevated: false
        pressed: root.down
        hovered: root.hovered
        // Expressive: corners tighten while pressed or checked.
        radius: Theme.style.morph && (root.down || root.checked) ? Theme.radiusControl * 0.45 : Theme.radiusControl

        Row {
            id: row

            anchors.centerIn: parent
            spacing: 8

            Icon {
                visible: root.icon !== ""
                name: root.icon
                size: 18
                color: root.fg
                anchors.verticalCenter: parent.verticalCenter
            }

            Txt {
                visible: root.text !== ""
                text: root.text
                role: "title"
                font.pixelSize: Theme.fontSize("body")
                color: root.fg
                anchors.verticalCenter: parent.verticalCenter
            }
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
