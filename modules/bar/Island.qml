import QtQuick
import qs.theme
import qs.components

// A group of bar widgets. Framed islands draw their own surface; unframed ones
// sit on the full-width bar.
Item {
    id: root

    property bool framed: true
    property bool vertical: false
    default property alias widgets: layout.data

    readonly property real pad: framed ? (vertical ? 6 : 8) : 10

    implicitWidth: vertical ? Theme.barSize : layout.implicitWidth + pad * 2
    implicitHeight: vertical ? layout.implicitHeight + pad * 2 : Theme.barSize

    Behavior on implicitWidth { NumberAnimation { duration: Theme.normal; easing.type: Easing.OutCubic } }

    Surface {
        visible: root.framed
        anchors.fill: parent
        elevated: true
        radius: Math.min(Theme.radius, height / 2, width / 2)
    }

    Grid {
        id: layout

        anchors.centerIn: parent
        columns: root.vertical ? 1 : -1
        rows: root.vertical ? -1 : 1
        spacing: 10
        horizontalItemAlignment: Grid.AlignHCenter
        verticalItemAlignment: Grid.AlignVCenter
    }
}
