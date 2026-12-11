import QtQuick
import qs.theme
import qs.components
import qs.services

// Power actions that unfold with a staggered cascade.
Item {
    id: root

    property bool open: false
    readonly property var items: [
        { icon: "lock", label: "Bloquear", run: () => Power.lock() },
        { icon: "sleep", label: "Suspender", run: () => Power.suspend() },
        { icon: "logout", label: "Cerrar sesión", run: () => Power.logout() },
        { icon: "restart", label: "Reiniciar", run: () => Power.reboot() },
        { icon: "power", label: "Apagar", run: () => Power.poweroff(), danger: true }
    ]

    width: 220
    height: open ? col.implicitHeight + 16 : 0
    visible: height > 0
    clip: true
    Behavior on height { NumberAnimation { duration: Theme.normal; easing.type: Easing.OutCubic } }

    Surface {
        anchors.fill: parent
        level: "high"
        elevated: true

        Column {
            id: col

            x: 8; y: 8
            width: parent.width - 16
            spacing: 2

            Repeater {
                model: root.items

                Item {
                    id: entry

                    required property var modelData
                    required property int index

                    width: col.width
                    height: 40
                    opacity: root.open ? 1 : 0
                    Behavior on opacity { SequentialAnimation { PauseAnimation { duration: root.open ? entry.index * 35 : 0 } NumberAnimation { duration: Theme.fast } } }

                    Rectangle {
                        anchors.fill: parent
                        radius: Math.min(Theme.radiusControl, height / 2)
                        color: !mouse.containsMouse ? "transparent" : entry.modelData.danger ? Theme.alpha(Theme.danger, 0.18) : Theme.surfaceLow
                    }
                    Row {
                        anchors.verticalCenter: parent.verticalCenter
                        x: 12
                        spacing: 12
                        Icon { name: entry.modelData.icon; size: 18; color: entry.modelData.danger ? Theme.danger : Theme.text }
                        Txt { text: entry.modelData.label; role: "body" }
                    }
                    MouseArea {
                        id: mouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.open = false;
                            entry.modelData.run();
                        }
                    }
                }
            }
        }
    }
}
