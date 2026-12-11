import QtQuick
import qs.theme

// Small selectable chip (filters, tabs, categories).
Item {
    id: root

    property string text: ""
    property string icon: ""
    property bool checked: false

    signal clicked()

    implicitHeight: 34
    implicitWidth: row.implicitWidth + 28

    Accessible.role: Accessible.Button
    Accessible.name: text

    Surface {
        anchors.fill: parent
        level: root.checked ? "accent" : "outline"
        elevated: false
        pressed: mouse.pressed
        radius: Theme.style.morph && root.checked ? 10 : Math.min(Theme.radiusChip, height / 2)

        Row {
            id: row

            anchors.centerIn: parent
            spacing: 6

            Icon {
                visible: root.icon !== "" || (Theme.style.morph && root.checked)
                name: root.icon !== "" ? root.icon : "check"
                size: 16
                color: root.checked ? Theme.accentFg : Theme.text
                anchors.verticalCenter: parent.verticalCenter
            }
            Txt {
                text: root.text
                role: "label"
                font.pixelSize: Theme.fontSize("body") - 1
                color: root.checked ? Theme.accentFg : Theme.text
                anchors.verticalCenter: parent.verticalCenter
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
