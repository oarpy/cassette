import QtQuick
import qs.theme
import qs.components
import qs.services

// Brightness and volume.
Grid {
    id: root

    property bool horizontal: false

    columns: horizontal ? 2 : 1
    columnSpacing: 24
    rowSpacing: 14

    Repeater {
        model: [
            { label: "Brillo", icon: "sun", value: () => Brightness.value, set: v => Brightness.set(v) },
            { label: "Volumen", icon: Audio.muted ? "volumeMute" : "volume", value: () => Audio.volume, set: v => Audio.setVolume(v) }
        ]

        Column {
            id: entry

            required property var modelData

            width: root.horizontal ? (root.width - root.columnSpacing) / 2 : root.width
            spacing: 6

            Row {
                visible: Theme.style.slider !== "thick" && Theme.style.slider !== "capsule"
                width: parent.width
                Txt { role: "label"; color: Theme.textMuted; text: entry.modelData.label; width: parent.width - pct.width }
                Txt { id: pct; role: "mono"; text: Math.round(entry.modelData.value() * 100) + "%" }
            }

            Slider {
                width: parent.width
                icon: entry.modelData.icon
                label: entry.modelData.label
                value: entry.modelData.value()
                onMoved: v => entry.modelData.set(v)
            }
        }
    }
}
