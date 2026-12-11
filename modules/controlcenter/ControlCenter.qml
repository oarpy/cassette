import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.theme
import qs.components
import qs.services

// Quick settings, sliders, media and notification history.
// Placement comes from the style: side sheet, centred modal or bottom sheet.
Scope {
    PanelWindow {
        id: win

        readonly property string placement: Theme.style.controlCenter
        readonly property real barTop: Theme.barPosition === "top" ? Theme.barSize + 14 : 0
        readonly property real barBottom: Theme.barPosition === "bottom" ? Theme.barSize + 14 : 0

        screen: Quickshell.screens[0]
        visible: reveal.active
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        anchors { top: true; bottom: true; left: true; right: true }
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "cassette-controlcenter"
        WlrLayershell.keyboardFocus: Panels.controlCenter ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

        Rectangle {
            anchors.fill: parent
            color: Theme.alpha("#000000", (win.placement === "center" ? 0.4 : 0.15) * reveal.progress)
            MouseArea {
                anchors.fill: parent
                onClicked: Panels.controlCenter = false
            }
        }

        Reveal {
            id: reveal

            shown: Panels.controlCenter
            edge: win.placement === "right" ? "right" : win.placement === "bottom" ? "bottom" : "center"

            x: win.placement === "right" ? parent.width - width - 14 : win.placement === "bottom" ? 24 : (parent.width - width) / 2
            y: win.placement === "right" ? win.barTop + 8 : win.placement === "bottom" ? parent.height - win.barBottom - height - 14 : Math.max(win.barTop + 20, (parent.height - height) / 2)
            width: win.placement === "right" ? 440 : win.placement === "bottom" ? parent.width - 48 : Math.min(940, parent.width - 80)
            height: loader.item ? loader.item.implicitHeight : 0

            Loader {
                id: loader

                width: parent.width
                sourceComponent: win.placement === "right" ? side : win.placement === "bottom" ? bottom : center
                focus: true
                Keys.onEscapePressed: Panels.controlCenter = false
            }
        }

        Component {
            id: side

            Surface {
                implicitHeight: col.implicitHeight + 40
                Column {
                    id: col
                    x: 20; y: 20
                    width: parent.width - 40
                    spacing: 16
                    CcHeader { width: parent.width }
                    CcSliders { width: parent.width }
                    CcTiles { width: parent.width; columns: 2; limit: 6 }
                    MediaCardSlot { width: parent.width; compact: true }
                    CcNotifications { width: parent.width; maxHeight: 200 }
                }
            }
        }

        Component {
            id: center

            Surface {
                implicitHeight: col.implicitHeight + 48
                Column {
                    id: col
                    x: 24; y: 24
                    width: parent.width - 48
                    spacing: 18
                    CcHeader { width: parent.width }
                    CcSliders { width: parent.width; horizontal: true }
                    CcTiles { width: parent.width; columns: 3 }
                    Row {
                        width: parent.width
                        spacing: 16
                        MediaCardSlot { width: (parent.width - 16) / 2 }
                        CcNotifications { width: (parent.width - 16) / 2; maxHeight: 168 }
                    }
                }
            }
        }

        Component {
            id: bottom

            Surface {
                implicitHeight: 420
                Row {
                    x: 24; y: 24
                    width: parent.width - 48
                    height: parent.height - 48
                    spacing: 24
                    Column {
                        width: 340
                        spacing: 18
                        CcHeader { width: parent.width }
                        CcSliders { width: parent.width }
                    }
                    CcTiles { width: parent.width - 340 - 420 - 48; columns: 3 }
                    Column {
                        width: 420
                        spacing: 14
                        MediaCardSlot { width: parent.width }
                        CcNotifications { width: parent.width; maxHeight: 180 }
                    }
                }
            }
        }
    }
}
