import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.theme
import qs.components
import qs.services

// Application launcher + clipboard history overlay.
// Keyboard: type to search · arrows move · Enter opens · Tab switches tab · Esc closes.
Scope {
    PanelWindow {
        id: win

        screen: Quickshell.screens[0]
        visible: reveal.active
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        anchors { top: true; bottom: true; left: true; right: true }
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "cassette-launcher"
        WlrLayershell.keyboardFocus: Panels.launcher ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        Rectangle {
            anchors.fill: parent
            color: Theme.alpha("#000000", (Theme.dark ? 0.45 : 0.25) * reveal.progress)

            MouseArea {
                anchors.fill: parent
                onClicked: Panels.launcher = false
            }
        }

        Reveal {
            id: reveal

            shown: Panels.launcher
            edge: "top"
            width: Math.min(920, parent.width - 80)
            height: body.implicitHeight
            anchors.horizontalCenter: parent.horizontalCenter
            y: Math.max(60, (parent.height - 640) / 2 - 40)

            LauncherBody {
                id: body

                width: parent.width
                open: Panels.launcher
            }
        }
    }
}
