import QtQuick
import qs.config
import qs.theme
import qs.components

// Preview card for one style, drawn with that style's own first palette,
// fonts and geometry so it reads correctly whatever theme is active.
// Clicking it applies the style. Used by Settings and the welcome wizard.
Item {
    id: root

    required property var style
    property bool compact: false
    readonly property var pal: style.palettes[0]
    readonly property bool current: style.key === Theme.style.key

    implicitHeight: compact ? 136 : 170
    scale: mouse.pressed ? 0.97 : mouse.containsMouse ? 1.015 : 1
    Behavior on scale { NumberAnimation { duration: Theme.fast; easing.type: Easing.OutBack } }

    Rectangle {
        anchors.fill: parent
        radius: Math.min(root.style.radius, 28)
        color: root.pal.bg
        border.width: root.current ? 3 : Math.max(1, root.style.borderWidth)
        border.color: root.current ? Theme.accent : root.pal.outline
        clip: true
        Behavior on border.color { ColorAnimation { duration: Theme.fast } }

        // Mini surface in the style's own geometry.
        Rectangle {
            id: mini

            x: 16; y: 16
            width: parent.width * (root.compact ? 0.4 : 0.5)
            height: root.compact ? 52 : 70
            radius: Math.min(root.style.radius, height / 2)
            color: root.pal.surface
            border.width: root.style.borderWidth
            border.color: root.pal.outline

            Row {
                anchors.centerIn: parent
                spacing: root.compact ? 6 : 8
                readonly property real d: root.compact ? 18 : 24
                Rectangle { width: parent.d * 1.6; height: parent.d; radius: Math.min(root.style.radiusControl, parent.d / 2); color: root.pal.accent }
                Rectangle { width: parent.d; height: parent.d; radius: Math.min(root.style.radiusChip, parent.d / 2); color: root.pal.accent2 }
                Rectangle { width: parent.d; height: parent.d; radius: Math.min(root.style.radiusChip, parent.d / 2); color: root.pal.accentSoft }
            }
        }

        // Wide display faces (Y2K, Píxel) shrink to the room left by the mini surface.
        Text {
            anchors.right: parent.right
            anchors.rightMargin: 14
            y: 12
            width: parent.width - mini.x - mini.width - 24
            height: mini.height
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            fontSizeMode: Text.HorizontalFit
            minimumPixelSize: 12
            text: "14:32"
            font.family: root.style.fontDisplay
            font.pixelSize: Math.round((root.compact ? 34 : 48) * Math.min(1, root.style.displayScale * 1.12))
            font.weight: root.style.displayWeight
            color: root.pal.onBg
        }

        Column {
            x: 16
            anchors.bottom: parent.bottom
            anchors.bottomMargin: root.compact ? 12 : 16
            // Leave room for the check badge on the selected card.
            width: parent.width - 32 - (root.current ? 34 : 0)
            spacing: 2

            Text {
                text: root.style.name
                font.family: root.style.fontDisplay
                font.pixelSize: Math.round((root.compact ? 18 : 22) * Math.min(1, root.style.displayScale + 0.3))
                font.weight: root.style.displayWeight
                color: root.pal.onBg
            }
            Text {
                width: parent.width
                text: root.style.tagline
                elide: Text.ElideRight
                font.family: root.style.fontBody
                font.pixelSize: root.compact ? 12 : 13
                color: root.pal.onBgMuted
            }
        }

        Rectangle {
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: 12
            width: 28; height: 28; radius: 14
            color: Theme.accent
            scale: root.current ? 1 : 0
            Behavior on scale { NumberAnimation { duration: Theme.normal; easing.type: Easing.OutBack; easing.overshoot: Theme.overshoot * 1.5 } }
            Icon { anchors.centerIn: parent; name: "check"; size: 15; strokeWidth: 3; color: Theme.accentFg }
        }
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: Config.style = root.style.key
    }
}
