import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import qs.theme

// StatusNotifierItem tray. Left click activates, right click opens the menu.
Row {
    id: root

    spacing: 6
    visible: SystemTray.items.values.length > 0

    Repeater {
        model: SystemTray.items

        Item {
            id: item

            required property SystemTrayItem modelData

            width: 20
            height: 20
            anchors.verticalCenter: parent ? parent.verticalCenter : undefined

            IconImage {
                anchors.fill: parent
                source: item.modelData.icon
                asynchronous: true
            }

            QsMenuAnchor {
                id: menu

                menu: item.modelData.menu
                anchor.item: item
                anchor.edges: Edges.Bottom
            }

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                cursorShape: Qt.PointingHandCursor
                onClicked: m => {
                    if (m.button === Qt.RightButton || item.modelData.onlyMenu)
                        menu.open();
                    else
                        item.modelData.activate();
                }
            }
        }
    }
}
