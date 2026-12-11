import QtQuick
import qs.theme
import qs.components

// A keyboard key, drawn as a small raised surface in the active style.
Item {
    id: root

    property string key: ""

    implicitWidth: Math.max(implicitHeight, label.implicitWidth + 22)
    implicitHeight: 34

    Surface {
        anchors.fill: parent
        level: "high"
        elevated: false
        radius: Math.min(Theme.radiusChip, 9)
        borderColor: Theme.outline
        borderWidth: Math.max(1, Theme.borderWidth)

        // Key lip: a darker band along the bottom edge.
        Rectangle {
            anchors.bottom: parent.bottom
            anchors.horizontalCenter: parent.horizontalCenter
            width: parent.width - 8
            height: 3
            radius: 1.5
            color: Theme.alpha(Theme.text, 0.14)
        }

        Txt {
            id: label

            anchors.centerIn: parent
            anchors.verticalCenterOffset: -1
            role: "mono"
            font.pixelSize: Theme.fontSize("label") + 1
            text: root.key
        }
    }
}
