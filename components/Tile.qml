import QtQuick
import qs.theme

// Quick-settings tile. Each style reads "on" differently: M3 Expressive morphs
// from capsule to rounded square, Pill paints half of the capsule, Bloque and
// Arcilla physically press in, Terminal inverts.
Item {
    id: root

    property string icon: "info"
    property string label: ""
    property string sub: ""
    property bool checked: false
    readonly property bool down: mouse.pressed
    readonly property bool pill: Theme.style.key === "pill"

    signal clicked()

    implicitWidth: 180
    implicitHeight: 72

    Accessible.role: Accessible.CheckBox
    Accessible.name: label
    Accessible.checked: checked

    scale: down && Theme.style.shadow !== "hard" ? 0.95 : 1
    Behavior on scale { NumberAnimation { duration: Theme.fast; easing.type: Easing.OutBack; easing.overshoot: Theme.overshoot * 2 } }

    Surface {
        anchors.fill: parent
        level: root.checked && !root.pill ? "accent" : "high"
        elevated: false
        pressed: root.down || (root.checked && (Theme.style.shadow === "neumorph" || Theme.style.shadow === "hard"))
        radius: Theme.style.morph ? (root.checked ? Theme.radiusControl * 0.9 : root.height / 2) : root.pill ? root.height / 2 : Theme.radiusControl
        color: root.pill ? Theme.surfaceHigh : root.checked ? Theme.accent : Theme.surfaceHigh

        // Pill: the leading half of the capsule fills with colour when on.
        Rectangle {
            visible: root.pill
            width: root.height
            height: parent.height
            radius: height / 2
            color: root.checked ? Theme.accent : Theme.surfaceLow
            Behavior on color { ColorAnimation { duration: Theme.normal } }
        }

        Row {
            anchors.verticalCenter: parent.verticalCenter
            x: root.pill ? (root.height - 22) / 2 : 16
            spacing: root.pill ? root.height / 2 - 2 : 12

            Icon {
                anchors.verticalCenter: parent.verticalCenter
                name: root.icon
                size: 22
                color: root.checked && !root.pill ? Theme.accentFg : root.checked && Theme.style.shadow === "neumorph" ? Theme.accent : Theme.text
            }

            Column {
                anchors.verticalCenter: parent.verticalCenter
                width: root.width - (root.pill ? root.height + 20 : 66)

                Txt {
                    width: parent.width
                    role: "title"
                    font.pixelSize: Theme.fontSize("body")
                    text: root.label
                    color: root.checked && !root.pill ? Theme.accentFg : Theme.text
                }
                Txt {
                    visible: text !== ""
                    width: parent.width
                    role: "caption"
                    text: root.sub
                    color: root.checked && !root.pill ? Theme.accentFg : Theme.textMuted
                    opacity: 0.9
                }
            }
        }
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
