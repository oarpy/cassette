import QtQuick
import qs.theme
import qs.components

// A titled group of settings rows.
Column {
    id: root

    property string title: ""
    default property alias rows: box.data

    spacing: 10

    Txt {
        visible: root.title !== ""
        role: "label"
        color: Theme.accentText
        text: root.title
        leftPadding: 4
    }

    Surface {
        width: root.width
        height: box.implicitHeight + 8
        level: "high"
        elevated: false
        // Tall groups: cap the radius so Pill does not turn them into stadiums.
        radius: Math.min(Theme.radius, 28)

        Column {
            id: box
            x: 4; y: 4
            width: parent.width - 8
        }
    }
}
