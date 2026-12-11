import QtQuick
import Quickshell
import Quickshell.Wayland

// One full-screen layer per output. The first output carries the login card
// and takes the keyboard; the others only show the backdrop.
Scope {
    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: win

            required property var modelData
            readonly property bool primary: modelData === Quickshell.screens[0]

            screen: modelData
            color: "black"
            exclusionMode: ExclusionMode.Ignore
            anchors { top: true; bottom: true; left: true; right: true }
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "cassette-greeter"
            WlrLayershell.keyboardFocus: primary ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

            GreeterContent {
                anchors.fill: parent
                primary: win.primary
            }
        }
    }
}
