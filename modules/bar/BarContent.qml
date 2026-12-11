import QtQuick
import qs.config
import qs.theme
import qs.components
import qs.services

// Bar layout. "islands" floats separate groups, "full" spans edge to edge.
// Bars on the bottom edge act as a taskbar (pinned apps in the centre).
Item {
    id: root

    property string edge: "top"
    readonly property bool vertical: edge === "left"
    readonly property bool islands: Theme.style.barMode === "islands"
    readonly property real gap: islands ? 7 : 0

    // Slide in from the edge whenever the style (and so the bar) changes.
    property real enter: 0
    Component.onCompleted: enterAnim.start()
    NumberAnimation { id: enterAnim; target: root; property: "enter"; from: 0; to: 1; duration: Theme.slow; easing.type: Easing.OutCubic }

    transform: Translate {
        x: root.vertical ? -Theme.barSize * (1 - root.enter) : 0
        y: root.vertical ? 0 : (root.edge === "top" ? -1 : 1) * Theme.px(Theme.barSize * (1 - root.enter))
    }
    opacity: root.enter

    // ----- full bar: one surface edge to edge -------------------------------------
    Surface {
        visible: !root.islands
        anchors.fill: parent
        radius: 0
        elevated: true
    }

    // ----- horizontal layout --------------------------------------------------------
    Item {
        visible: !root.vertical
        anchors.fill: parent
        anchors.margins: root.gap
        anchors.topMargin: root.edge === "top" ? root.gap : 0
        anchors.bottomMargin: root.edge === "bottom" ? root.gap : 0

        Island {
            id: leftIsland

            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            framed: root.islands

            LauncherButton {}
            Workspaces {}
            ActiveWindow { visible: Compositor.activeTitle !== ""; maxWidth: 280 }
        }

        Island {
            anchors.centerIn: parent
            framed: root.islands

            ClockWidget { visible: root.edge !== "bottom" }
            Taskbar { visible: root.edge === "bottom" }
        }

        Island {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            framed: root.islands

            NetSpeed {}
            TrayArea {}
            StatusCluster {}
            ClockWidget { visible: root.edge === "bottom"; compact: true }
        }
    }

    // ----- vertical layout (left edge) ------------------------------------------------
    Item {
        visible: root.vertical
        anchors.fill: parent
        anchors.margins: root.gap
        anchors.leftMargin: root.gap

        Island {
            anchors.top: parent.top
            anchors.horizontalCenter: parent.horizontalCenter
            framed: root.islands
            vertical: true

            LauncherButton {}
            Workspaces { vertical: true }
        }

        Island {
            anchors.bottom: parent.bottom
            anchors.horizontalCenter: parent.horizontalCenter
            framed: root.islands
            vertical: true

            StatusCluster { vertical: true }
            ClockWidget { compact: true; vertical: true }
        }
    }
}
