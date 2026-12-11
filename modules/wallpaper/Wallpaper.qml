import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.theme
import qs.modules.desktop

// Background layer on every screen: the style's generative decor (or the
// user's image) plus the desktop widgets.
Variants {
    model: Quickshell.screens

    PanelWindow {
        id: win

        required property var modelData

        screen: modelData
        color: Theme.bg
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Background
        WlrLayershell.namespace: "cassette-wallpaper"
        anchors { top: true; bottom: true; left: true; right: true }

        WallpaperContent {
            anchors.fill: parent
        }

        DesktopWidgets {
            anchors.fill: parent
            visible: Config.desktopWidgets
        }
    }
}
