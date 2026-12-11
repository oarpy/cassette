import QtQuick
import qs.theme
import qs.components
import qs.services

// Workspace indicator. The active marker stretches into a pill (M3, Pill),
// becomes a numbered block (Bloque, Píxel), or a bracketed tag (Terminal).
Item {
    id: root

    property bool vertical: false
    readonly property string key: Theme.style.key
    readonly property bool numbered: key === "block" || key === "pixel" || key === "terminal" || key === "y2k"
    readonly property real dot: numbered ? 24 : 10

    implicitWidth: vertical ? Theme.barSize - 16 : row.implicitWidth + 8
    implicitHeight: vertical ? row.implicitHeight + 8 : Theme.barSize - 16

    Grid {
        id: row

        anchors.centerIn: parent
        columns: root.vertical ? 1 : -1
        rows: root.vertical ? -1 : 1
        spacing: root.numbered ? 4 : 7

        Repeater {
            model: Compositor.workspaces

            Item {
                id: ws

                required property var modelData
                readonly property bool current: modelData.focused || modelData.active
                readonly property real len: root.numbered ? root.dot : current ? 30 : modelData.occupied ? 14 : 10

                width: root.vertical ? root.dot : len
                height: root.vertical ? len : root.dot

                Behavior on width { NumberAnimation { duration: Theme.normal; easing.type: Theme.easing; easing.overshoot: Theme.overshoot * 1.3 } }
                Behavior on height { NumberAnimation { duration: Theme.normal; easing.type: Theme.easing; easing.overshoot: Theme.overshoot * 1.3 } }

                Rectangle {
                    anchors.fill: parent
                    visible: root.key !== "terminal"
                    radius: root.numbered ? Math.min(Theme.radiusControl * 0.5, 6) : Math.min(width, height) / 2
                    color: ws.current ? Theme.accent : ws.modelData.urgent ? Theme.danger : ws.modelData.occupied ? Theme.textMuted : "transparent"
                    border.width: root.numbered ? Math.min(2, Theme.borderWidth) : (ws.modelData.occupied || ws.current ? 0 : 2)
                    border.color: root.numbered ? Theme.outline : Theme.textMuted
                    opacity: ws.current ? 1 : ws.modelData.occupied ? 0.75 : 0.5
                    Behavior on color { ColorAnimation { duration: Theme.fast } }
                }

                Txt {
                    visible: root.numbered
                    anchors.centerIn: parent
                    role: "mono"
                    font.pixelSize: 12
                    font.bold: true
                    text: root.key === "terminal" ? (ws.current ? "[" + ws.modelData.index + "]" : " " + ws.modelData.index + " ") : ws.modelData.index
                    color: root.key === "terminal" ? (ws.current ? Theme.accent : Theme.textMuted) : ws.current ? Theme.accentFg : Theme.text
                }

                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -3
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Compositor.switchTo(ws.modelData.index)
                }
            }
        }
    }

    WheelHandler {
        onWheel: e => e.angleDelta.y > 0 ? Compositor.previous() : Compositor.next()
    }
}
