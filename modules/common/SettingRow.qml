import QtQuick
import qs.theme
import qs.components

// Label + description on the left, a control on the right (or below when wide).
Item {
    id: root

    property string label: ""
    property string sub: ""
    property bool stacked: false
    default property alias control: slot.data

    width: parent ? parent.width : 400
    implicitHeight: stacked ? texts.implicitHeight + slot.childrenRect.height + 40 : Math.max(64, texts.implicitHeight + 28)

    Column {
        id: texts
        x: 16
        y: root.stacked ? 16 : (root.height - height) / 2
        width: root.stacked ? root.width - 32 : root.width - slot.childrenRect.width - 56
        spacing: 2
        Txt { width: parent.width; role: "title"; font.pixelSize: Theme.fontSize("body") + 1; text: root.label }
        Txt { width: parent.width; visible: text !== ""; role: "label"; color: Theme.textMuted; wrapMode: Text.Wrap; text: root.sub }
    }

    Item {
        id: slot
        x: root.stacked ? 16 : root.width - childrenRect.width - 16
        y: root.stacked ? texts.y + texts.height + 12 : (root.height - childrenRect.height) / 2
        width: root.stacked ? root.width - 32 : childrenRect.width
        height: childrenRect.height
    }
}
