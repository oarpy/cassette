import QtQuick
import qs.config
import qs.theme
import qs.components

// One palette choice of the active style: four color chips and its name.
// `entry` is one of Theme.paletteChoices ({ id, pal, name }); pal is null
// until the dynamic palette is generated, which renders it disabled.
Item {
    id: root

    required property var entry
    readonly property bool current: Config.palette === entry.id
    readonly property bool usable: entry.pal !== null

    implicitHeight: 150
    opacity: usable ? 1 : 0.55
    scale: mouse.pressed ? 0.95 : 1
    Behavior on scale { NumberAnimation { duration: Theme.fast; easing.type: Easing.OutBack } }

    Surface {
        anchors.fill: parent
        level: root.current ? "accent" : "high"
        elevated: false
        radius: Math.min(Theme.radiusControl, 24)

        Column {
            anchors.fill: parent
            anchors.margins: 12
            spacing: 10

            Grid {
                columns: 2
                spacing: 4

                Repeater {
                    model: root.entry.pal ? [root.entry.pal.bg, root.entry.pal.surface, root.entry.pal.accent, root.entry.pal.accent2] : ["#808080", "#a0a0a0", "#c0c0c0", "#e0e0e0"]

                    Rectangle {
                        required property string modelData
                        width: (root.width - 24 - 4) / 2
                        height: (root.height - 70) / 2
                        radius: Math.min(Theme.radiusControl, 10)
                        color: modelData
                        border.width: 1
                        border.color: Theme.alpha(Theme.text, 0.12)
                    }
                }
            }

            Txt {
                width: parent.width
                role: "title"
                font.pixelSize: Theme.fontSize("body")
                text: root.entry.name
                color: root.current ? Theme.accentFg : Theme.text
            }
        }
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        cursorShape: root.usable ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: if (root.usable) Config.palette = root.entry.id
    }
}
