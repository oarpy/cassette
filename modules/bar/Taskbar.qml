import QtQuick
import qs.theme
import qs.services
import qs.modules.common

// Pinned apps inside bottom bars (styles without a dock).
Row {
    spacing: 8

    Repeater {
        model: Apps.pinned

        Item {
            id: cell

            required property var modelData
            required property int index
            readonly property bool running: Apps.isRunning(modelData)

            width: Theme.barSize - 18
            height: Theme.barSize - 14

            AppIcon {
                anchors.horizontalCenter: parent.horizontalCenter
                y: mouse.containsMouse ? -3 : 0
                size: parent.width
                app: cell.modelData
                highlighted: cell.index === 2
                Behavior on y { NumberAnimation { duration: Theme.fast; easing.type: Easing.OutBack } }
            }

            Rectangle {
                visible: cell.running || cell.index === 2
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: -3
                width: cell.index === 2 ? 14 : 5
                height: 4
                radius: 2
                color: Theme.accent
            }

            MouseArea {
                id: mouse

                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Apps.launch(cell.modelData)
            }
        }
    }
}
