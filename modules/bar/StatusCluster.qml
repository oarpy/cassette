import QtQuick
import qs.config
import qs.theme
import qs.components
import qs.services

// Wi-Fi, Bluetooth, volume, notifications and battery. Opens the control center.
Item {
    id: root

    property bool vertical: false
    readonly property bool active: Panels.controlCenter

    implicitWidth: vertical ? Theme.barSize - 16 : grid.implicitWidth + 24
    implicitHeight: vertical ? grid.implicitHeight + 20 : Theme.barSize - 16

    Surface {
        anchors.fill: parent
        level: root.active ? "accent" : mouse.containsMouse ? "high" : "ghost"
        elevated: false
        radius: Math.min(Theme.radiusControl, height / 2)
    }

    Grid {
        id: grid

        anchors.centerIn: parent
        columns: root.vertical ? 1 : -1
        rows: root.vertical ? -1 : 1
        spacing: 10
        verticalItemAlignment: Grid.AlignVCenter
        horizontalItemAlignment: Grid.AlignHCenter

        readonly property color fg: root.active ? Theme.accentFg : Theme.text

        Icon { name: Network.wifiEnabled ? "wifi" : "wifiOff"; size: 18; color: grid.fg }
        Icon { visible: Bluetooth.enabled; name: "bluetooth"; size: 18; color: grid.fg }
        Icon { name: Audio.muted ? "volumeMute" : "volume"; size: 18; color: grid.fg }
        Item {
            visible: Notifs.count > 0
            width: 18
            height: 18
            Icon { name: Config.dnd ? "dnd" : "bell"; size: 18; color: grid.fg }
            Rectangle {
                visible: !Config.dnd
                x: 11; y: -2; width: 8; height: 8; radius: 4
                color: Theme.danger
                border.width: 1.5
                border.color: Theme.surface
            }
        }

        Row {
            visible: Battery.available
            spacing: 5
            // Battery glyph drawn from rectangles so the fill is live.
            Item {
                anchors.verticalCenter: parent.verticalCenter
                width: 24
                height: 12
                Rectangle {
                    width: 21; height: 12; radius: 3
                    color: "transparent"
                    border.width: 1.6
                    border.color: grid.fg
                    Rectangle {
                        x: 2.5; y: 2.5
                        width: Math.max(1, (parent.width - 5) * Battery.level)
                        height: parent.height - 5
                        radius: 1
                        color: Battery.level < 0.2 && !Battery.charging ? Theme.danger : grid.fg
                    }
                }
                Rectangle { x: 22; y: 4; width: 2; height: 4; radius: 1; color: grid.fg }
            }
            Txt {
                visible: !root.vertical
                anchors.verticalCenter: parent.verticalCenter
                role: "label"
                font.bold: true
                text: Battery.percent + "%"
                color: grid.fg
            }
        }
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: Panels.toggleControlCenter()
    }

}
