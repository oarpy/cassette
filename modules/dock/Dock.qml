import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.theme
import qs.components
import qs.services
import qs.modules.common

// Floating dock with neighbour-aware hover magnification.
Variants {
    model: Quickshell.screens

    Scope {
        id: scope

        required property var modelData

        LazyLoader {
            active: Theme.dockVisible

            PanelWindow {
                id: win

                screen: scope.modelData
                anchors { bottom: true; left: true; right: true }
                implicitHeight: Config.dockIconSize + 64
                exclusiveZone: Config.dockIconSize + 30
                color: "transparent"
                WlrLayershell.namespace: "cassette-dock"
                mask: Region { item: body }

                Surface {
                    id: body

                    readonly property real cell: Config.dockIconSize
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 14
                    width: row.implicitWidth + 24
                    height: cell + 24
                    radius: Math.min(Theme.radius, height / 2)

                    // Rise in when the style changes.
                    property real enter: 0
                    Component.onCompleted: enterAnim.start()
                    NumberAnimation { id: enterAnim; target: body; property: "enter"; from: 0; to: 1; duration: Theme.slow; easing.type: Theme.easing === Easing.Linear ? Easing.OutCubic : Theme.easing; easing.overshoot: Theme.overshoot }
                    opacity: enter
                    transform: Translate { y: Theme.px(40 * (1 - body.enter)) }

                    property real hoverX: -1000

                    Behavior on width { NumberAnimation { duration: Theme.fast; easing.type: Easing.OutCubic } }

                    Row {
                        id: row

                        anchors.centerIn: parent
                        anchors.verticalCenterOffset: 0
                        spacing: 10

                        Item {
                            width: body.cell
                            height: body.cell

                            IconBtn {
                                anchors.fill: parent
                                icon: "apps"
                                size: body.cell
                                iconSize: body.cell * 0.42
                                variant: "filled"
                                checked: Panels.launcher
                                tooltip: "Aplicaciones"
                                onClicked: Panels.toggleLauncher("apps")
                            }
                        }

                        Rectangle {
                            width: Math.max(2, Theme.borderWidth)
                            height: body.cell * 0.6
                            anchors.verticalCenter: parent.verticalCenter
                            color: Theme.outline
                            opacity: 0.6
                        }

                        Repeater {
                            model: Apps.pinned

                            Item {
                                id: cell

                                required property var modelData
                                required property int index
                                readonly property bool running: Apps.isRunning(modelData)
                                readonly property bool focused: Config.demo ? index === 2 : Compositor.activeAppId !== "" && modelData.id.toLowerCase().includes(Compositor.activeAppId.toLowerCase())
                                // Gaussian falloff around the pointer.
                                readonly property real centerX: x + width / 2 + row.x
                                readonly property real dist: Math.abs(body.hoverX - centerX) / body.cell
                                readonly property real magnify: Theme.style.key === "terminal" ? 1 : 1 + 0.42 * Math.exp(-dist * dist * 0.9)

                                width: body.cell
                                height: body.cell

                                AppIcon {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    anchors.bottom: parent.bottom
                                    size: body.cell
                                    app: cell.modelData
                                    highlighted: cell.focused
                                    scale: cell.magnify
                                    transformOrigin: Item.Bottom
                                    Behavior on scale { NumberAnimation { duration: Theme.fast; easing.type: Easing.OutCubic } }
                                }

                                Rectangle {
                                    visible: cell.running
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    anchors.top: parent.bottom
                                    anchors.topMargin: 5
                                    width: cell.focused ? 16 : 6
                                    height: 4
                                    radius: Theme.style.radius > 0 ? 2 : 0
                                    color: cell.focused ? Theme.accent : Theme.textMuted
                                    Behavior on width { NumberAnimation { duration: Theme.normal; easing.type: Easing.OutBack } }
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: Apps.launch(cell.modelData)
                                }
                            }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        acceptedButtons: Qt.NoButton
                        onPositionChanged: m => body.hoverX = m.x
                        onExited: body.hoverX = -1000
                    }
                }
            }
        }
    }
}
