import QtQuick
import qs.theme

// Connected button group with a sliding selection indicator.
Item {
    id: root

    property var options: []        // [{ value, label }]
    property var current: options.length ? options[0].value : null

    signal selected(var value)

    readonly property int index: Math.max(0, options.findIndex(o => o.value === current))

    implicitHeight: 44
    implicitWidth: 320

    Surface {
        anchors.fill: parent
        level: "high"
        elevated: false
        inset: true
        radius: Math.min(Theme.radiusControl, height / 2)

        Rectangle {
            id: indicator

            readonly property real w: (root.width - 8) / Math.max(1, root.options.length)
            x: Theme.px(4 + root.index * w)
            y: 4
            width: w
            height: root.height - 8
            radius: Math.min(Theme.radiusControl, height / 2)
            color: Theme.accent
            Behavior on x { NumberAnimation { duration: Theme.normal; easing.type: Theme.easing; easing.overshoot: Theme.overshoot } }
        }

        Row {
            anchors.fill: parent
            anchors.margins: 4

            Repeater {
                model: root.options

                Item {
                    required property var modelData
                    required property int index
                    width: indicator.w
                    height: parent.height

                    Txt {
                        anchors.centerIn: parent
                        width: parent.width - 8
                        horizontalAlignment: Text.AlignHCenter
                        text: modelData.label
                        role: "label"
                        font.pixelSize: Theme.fontSize("body") - 1
                        color: index === root.index ? Theme.accentFg : Theme.text
                        Behavior on color { ColorAnimation { duration: Theme.fast } }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.selected(modelData.value)
                    }
                }
            }
        }
    }
}
