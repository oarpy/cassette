import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.theme
import qs.components

// Application icon: the real themed icon when the entry has one, otherwise a
// style tile with a vector glyph.
Item {
    id: root

    property var app: null
    property real size: 48
    property bool highlighted: false

    implicitWidth: size
    implicitHeight: size

    readonly property string iconSource: app?.iconName ? Quickshell.iconPath(app.iconName, true) : ""

    Surface {
        anchors.fill: parent
        visible: root.iconSource === ""
        level: root.highlighted ? "accent" : "high"
        elevated: false
        radius: Theme.style.morph ? (root.highlighted ? root.size * 0.3 : root.size / 2) : Math.min(Theme.radiusControl, root.size / 2)

        Icon {
            anchors.centerIn: parent
            name: root.app?.icon || "apps"
            size: root.size * 0.46
            color: root.highlighted ? Theme.accentFg : Theme.text
        }
    }

    IconImage {
        anchors.fill: parent
        anchors.margins: root.size * 0.06
        visible: root.iconSource !== ""
        source: root.iconSource
        asynchronous: true
    }
}
