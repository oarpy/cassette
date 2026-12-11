import QtQuick
import qs.theme
import qs.components

// Wizard progress. Dots where the current one stretches into a pill and
// visited ones stay filled; Terminal prints an ASCII progress bar instead.
Item {
    id: root

    property int count: 1
    property int current: 0

    signal picked(int index)

    readonly property bool ascii: Theme.style.toggle === "text"

    implicitWidth: ascii ? bar.implicitWidth : dots.implicitWidth
    implicitHeight: 24

    Row {
        id: dots

        visible: !root.ascii
        anchors.verticalCenter: parent.verticalCenter
        spacing: 8

        Repeater {
            model: root.count

            Item {
                required property int index
                readonly property bool isCurrent: index === root.current

                width: isCurrent ? 32 : 10
                height: 24
                Behavior on width { NumberAnimation { duration: Theme.normal; easing.type: Theme.easing; easing.overshoot: Theme.overshoot } }

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width
                    height: 10
                    radius: Theme.snap > 0 ? 0 : Math.min(Theme.radiusChip, 5)
                    color: index <= root.current ? Theme.accent : Theme.alpha(Theme.text, 0.18)
                    Behavior on color { ColorAnimation { duration: Theme.normal } }
                }

                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -4
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.picked(index)
                }
            }
        }
    }

    Txt {
        id: bar

        visible: root.ascii
        anchors.verticalCenter: parent.verticalCenter
        role: "mono"
        font.pixelSize: Theme.fontSize("body")
        color: Theme.accent
        text: "[" + "#".repeat(root.current + 1) + ".".repeat(root.count - root.current - 1) + "] " + (root.current + 1) + "/" + root.count
    }
}
