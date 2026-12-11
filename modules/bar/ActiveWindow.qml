import QtQuick
import qs.theme
import qs.components
import qs.services

// Title of the focused window; cross-fades when focus changes.
Item {
    id: root

    property real maxWidth: 300

    implicitWidth: Math.min(maxWidth, label.implicitWidth)
    implicitHeight: label.implicitHeight

    TypeText {
        id: label

        width: root.width
        role: "label"
        color: Theme.textMuted
        fullText: Compositor.activeTitle
        cursor: false
    }
}
