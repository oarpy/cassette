import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.theme

// One bar per screen. Each edge gets its own statically-anchored window so a
// style that moves the bar (top → bottom) cleanly re-creates the layer surface.
Variants {
    model: Quickshell.screens

    Scope {
        id: scope

        required property var modelData

        LazyLoader {
            active: Theme.barPosition === "top"
            PanelWindow {
                screen: scope.modelData
                anchors { top: true; left: true; right: true }
                implicitHeight: Theme.barSize + (Theme.style.barMode === "islands" ? 14 : 0)
                exclusiveZone: implicitHeight
                color: "transparent"
                WlrLayershell.namespace: "cassette-bar"
                BarContent { anchors.fill: parent; edge: "top" }
            }
        }

        LazyLoader {
            active: Theme.barPosition === "bottom"
            PanelWindow {
                screen: scope.modelData
                anchors { bottom: true; left: true; right: true }
                implicitHeight: Theme.barSize + (Theme.style.barMode === "islands" ? 14 : 0)
                exclusiveZone: implicitHeight
                color: "transparent"
                WlrLayershell.namespace: "cassette-bar"
                BarContent { anchors.fill: parent; edge: "bottom" }
            }
        }

        LazyLoader {
            active: Theme.barPosition === "left"
            PanelWindow {
                screen: scope.modelData
                anchors { top: true; bottom: true; left: true }
                implicitWidth: Theme.barSize + (Theme.style.barMode === "islands" ? 14 : 0)
                exclusiveZone: implicitWidth
                color: "transparent"
                WlrLayershell.namespace: "cassette-bar"
                BarContent { anchors.fill: parent; edge: "left" }
            }
        }
    }
}
